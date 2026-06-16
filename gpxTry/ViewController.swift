//
//  ViewController.swift
//  gpxTry
//
//  Created by Nyamdorj Bat-Erdene on 2024.11.30.
//

import UIKit
import CoreLocation
import CoreData
import MapKit

// Codables here
struct FoodData: Codable {
    var food_venues: [Venue_Info]
    let last_modified: String
}

struct Venue_Info: Codable {
    let name: String
    let building: String
    let lat: String
    let lon: String
    let description: String
    let opening_times: [String]
    let amenities: [String]?
    let photos: [String]?
    let URL: URL?
    let last_modified: String
    let liked: Bool?
    let disliked: Bool?
    let distance: Double?
}

class LocationManagerSingleton {
    static let shared = LocationManagerSingleton()
    private init() {}

    var userLocation: CLLocationCoordinate2D?
}

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate,
                      MKMapViewDelegate, CLLocationManagerDelegate {
    var places = [[String: String]]()
    var currentPlace = -1
    var timer = Timer()


    @IBOutlet weak var myMap: MKMapView!
    
    private func helperFunc( _ currentPlace: Int){
        guard let name = self.places[currentPlace]["name"] else { return }
        guard let lat = self.places[currentPlace]["lat"] else { return }
        guard let lon = self.places[currentPlace]["lon"] else { return }
        guard let latitude = Double(lat) else { return }
        guard let longitude = Double(lon) else { return }
        
        let span = MKCoordinateSpan(latitudeDelta: 0.008, longitudeDelta: 0.008)
        let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        let region = MKCoordinateRegion(center: coordinate, span: span)
        self.myMap.setRegion(region, animated: true)
        let annotation = MKPointAnnotation()
        annotation.coordinate = coordinate
        annotation.title = name
        self.myMap.addAnnotation(annotation)
    }
    
    var locationManager = CLLocationManager()
    var firstRun = true
    var startTrackingTheUser = false
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let locationOfUser = locations[0] //this method returns an array of locations
        //generally we always want the first one (usually there's only 1 anyway)
        let latitude = locationOfUser.coordinate.latitude
        let longitude = locationOfUser.coordinate.longitude
        
        //get the users location (latitude & longitude)
        LocationManagerSingleton.shared.userLocation = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        if firstRun {
            firstRun = false
            let latDelta: CLLocationDegrees = 0.0025
            let lonDelta: CLLocationDegrees = 0.0025
            //a span defines how large an area is depicted on the map.
            let span = MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
            //a region defines a centre and a size of area covered.
            let region = MKCoordinateRegion(center: LocationManagerSingleton.shared.userLocation!, span: span)
            //make the map show that region we just defined.
            self.myMap.setRegion(region, animated: true)
    //the following code is to prevent a bug which affects the zooming of the map to the user's location.
    //We have to leave a little time after our initial setting of the map's location and span,
    //before we can start centering on the user's location, otherwise the map never zooms in because the
    //intial zoom level and span are applied to the setCenter( ) method call, rather than our "requested" ones,
    //once they have taken effect on the map.
    //we setup a timer to set our boolean to true in 3 seconds.
            _ = Timer.scheduledTimer(timeInterval: 3.0, target: self, selector:
    #selector(startUserTracking), userInfo: nil, repeats: false)
        }
        if startTrackingTheUser == true {
            myMap.setCenter(LocationManagerSingleton.shared.userLocation!, animated: true)
        }
        
        }
    //this method sets the startTrackingTheUser boolean class property to true. Once it's true,
    //subsequent calls to didUpdateLocations will cause the map to centre on the user's location.
        @objc func startUserTracking() {
            startTrackingTheUser = true
    }
    
    @IBOutlet var myTable: UITableView!
    var distanceDic: [String: Double] = [:]
    
    
    func saveVenuesToCoreData(venues: [Venue_Info]) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            return
        }
        let managedContext = appDelegate.persistentContainer.viewContext

        let fetchRequest: NSFetchRequest<PlaceList> = PlaceList.fetchRequest()
        
        do {
            let placesItem = try managedContext.fetch(fetchRequest)
            
            var pool = Set<String>()
            for loc in placesItem {
                if let name = loc.name {
                    pool.insert(name)
                }
            }
            
            for venue in venues {
                let unique = "\(venue.name)"
                if !pool.contains(unique) {
                    let place = PlaceList(context: managedContext)
                    place.name = venue.name
                    place.building = venue.building
                    place.lat = venue.lat
                    place.lon = venue.lon
                    place.description_venue = venue.description
                    place.openingTimes = venue.opening_times
                    place.amenities = venue.amenities
                    place.photos = venue.photos
                    place.url = venue.URL?.absoluteString
                    place.lastModified = venue.last_modified
                    place.liked = venue.liked ?? false
                    place.disliked = venue.disliked ?? false
                    
                    pool.insert(unique)
                }
            }
            try managedContext.save()
            fetchVenuesFromCoreData()
            
        } catch {
            print("Error saving venues: \(error)")
        }
    }
    
    func locationConverter( _ buddy: CLLocationCoordinate2D) -> CLLocation{
        let getLat: CLLocationDegrees = buddy.latitude
        let getLon: CLLocationDegrees = buddy.longitude
        let location: CLLocation =  CLLocation(latitude: getLat, longitude: getLon)
        return location
    }


    func fetchVenuesFromCoreData() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            return
        }
        let managedContext = appDelegate.persistentContainer.viewContext
        let fetchRequest: NSFetchRequest<PlaceList> = PlaceList.fetchRequest()

        do {
            let fetchedPlaces = try managedContext.fetch(fetchRequest)

            places.removeAll()
            
            for fetchedPlace in fetchedPlaces {
                
                if let location = LocationManagerSingleton.shared.userLocation{
                    let coordinate = CLLocationCoordinate2D(latitude: Double(fetchedPlace.lat!)!, longitude: Double(fetchedPlace.lon!)!)
                    let location_1d = locationConverter(location)
                    let coordinate_1d = locationConverter(coordinate)
                    let distance = location_1d.distance(from: coordinate_1d)
                    
                    let placeDict: [String: String] = [
                        "name": fetchedPlace.name ?? "Unknown Name",
                        "building": fetchedPlace.building ?? "Unknown Building",
                        "description_venue": fetchedPlace.description_venue ?? "Unknown description",
                        "url": fetchedPlace.url ?? "Unknown Url",
                        "lastModified": fetchedPlace.lastModified ?? "Unknown lastModified",
                        "lat": fetchedPlace.lat ?? "Unknown lat",
                        "lon": fetchedPlace.lon ?? "Unknown lon",
                        "openingTimes": (fetchedPlace.openingTimes ?? []).joined(separator: ", "),
                        "amenities": (fetchedPlace.amenities ?? []).joined(separator: ", "),
                        "photos": (fetchedPlace.photos ?? []).joined(separator: ", "),
                        "liked": fetchedPlace.liked ? "true" : "false",
                        "disliked": fetchedPlace.disliked ? "true" : "false",
                        "distance": String(distance)
                    ]
                    places.append(placeDict)
                }
            }
            places = sortStorage(places)
            DispatchQueue.main.async{
                self.myTable.reloadData()
            }
        } catch let error as NSError {
            print("Could not fetch venues. \(error), \(error.userInfo)")
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    currentPlace = indexPath.row
    performSegue(withIdentifier: "toDetail", sender: nil)
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toDetail" {
            if let destinationVC = segue.destination as? DetailViewController {
                destinationVC.relayCurrentPlace = currentPlace
                destinationVC.RelayPlaces = self.places
            }
        }
    }


    
    // MARK: - Table view data source
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return places.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "myCell", for: indexPath)
        var content = cell.defaultContentConfiguration()

        let place = places[indexPath.row]

        content.text = place["name"]
        
        if place["liked"] == "true" {
            content.secondaryText = "❤️ Liked"
        } else if place["disliked"] == "true" {
            content.secondaryText = "👎 Disliked"
        } else {
            content.secondaryText = "Not Rated"
        }
        
        
        cell.contentConfiguration = content
        return cell
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let likeAction = UIContextualAction(style: .normal, title: "Like") { (action, view, completion) in
            if (self.places[indexPath.row]["liked"] == "false" && self.places[indexPath.row]["disliked"] == "false"){
                self.updateLikeStatus(for: indexPath, liked: true, disliked: false)
            } else if (self.places[indexPath.row]["liked"] == "true" && self.places[indexPath.row]["disliked"] == "false"){
                self.updateLikeStatus(for: indexPath, liked: false, disliked: false)
            } else if (self.places[indexPath.row]["liked"] == "false" && self.places[indexPath.row]["disliked"] == "true"){
                self.updateLikeStatus(for: indexPath, liked: true, disliked: false)
            } else {
                self.updateLikeStatus(for: indexPath, liked: false, disliked: false)

            }
            completion(true)
        }
        likeAction.backgroundColor = .green
        
        let dislikeAction = UIContextualAction(style: .normal, title: "Dislike") { (action, view, completion) in
            if (self.places[indexPath.row]["liked"] == "false" && self.places[indexPath.row]["disliked"] == "false"){
                self.updateLikeStatus(for: indexPath, liked: false, disliked: true)
            } else if (self.places[indexPath.row]["liked"] == "false" && self.places[indexPath.row]["disliked"] == "true"){
                self.updateLikeStatus(for: indexPath, liked: false, disliked: false)
            } else if (self.places[indexPath.row]["liked"] == "true" && self.places[indexPath.row]["disliked"] == "false")  {
                self.updateLikeStatus(for: indexPath, liked: false, disliked: true)
            } else {
                self.updateLikeStatus(for: indexPath, liked: false, disliked: false)
            }
            completion(true)
        }
        dislikeAction.backgroundColor = .red
        
        let configuration = UISwipeActionsConfiguration(actions: [likeAction, dislikeAction])
        return configuration
    }

    func updateLikeStatus(for indexPath: IndexPath, liked: Bool, disliked: Bool) {
        places[indexPath.row]["liked"] = liked ? "true" : "false"
        places[indexPath.row]["disliked"] = disliked ? "true" : "false"
        saveLikeStatus(for: indexPath, liked: liked, disliked: disliked)
        myTable.reloadData()
    }

    func saveLikeStatus(for indexPath: IndexPath, liked: Bool, disliked: Bool) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            return
        }
        let managedContext = appDelegate.persistentContainer.viewContext
        let fetchRequest: NSFetchRequest<PlaceList> = PlaceList.fetchRequest()
        let placeName = places[indexPath.row]["name"] ?? ""
        
        fetchRequest.predicate = NSPredicate(format: "name == %@", placeName)

        do {
            let placesItem = try managedContext.fetch(fetchRequest)
                if let placeToUpdate = placesItem.first {
                placeToUpdate.liked = liked
                placeToUpdate.disliked = disliked
                
                try managedContext.save()
                print("Like status saved for: \(placeName)")
            }
        } catch let error as NSError {
            print("Could not save like/dislike status. \(error), \(error.userInfo)")
        }
    }
    
    
    
    func updateCounting(){
        for i in 0..<places.count {
            var place = places[i]
            if let location = LocationManagerSingleton.shared.userLocation {
                if let lat = place["lat"], let lon = place["lon"],
                   let latitude = Double(lat), let longitude = Double(lon) {
                    let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                    let location_1d = locationConverter(location)
                    let coordinate_1d = locationConverter(coordinate)
                    let distance = location_1d.distance(from: coordinate_1d)
                    place["distance"] = String(distance)
                    places[i] = place
                }
            }
        }
        places = sortStorage(places)
        DispatchQueue.main.async {
            self.myTable.reloadData()
        }

    }
    
    func updateCounting1(){
        for i in 0..<places.count {
            var place = places[i]
            if let location = LocationManagerSingleton.shared.userLocation {
            let coordinate = CLLocationCoordinate2D(latitude: Double(place["lat"]!)!, longitude: Double(place["lon"]!)!)
            let location_1d = locationConverter(location)
            let coordinate_1d = locationConverter(coordinate)
            let distance = location_1d.distance(from: coordinate_1d)
            place["distance"] = String(distance)
            places[i] = place
            }
        }
        places = sortStorage(places)
        DispatchQueue.main.async {
            self.myTable.reloadData()
        }

    }
    
    func sortStorage( _ places: [[String: String]]) -> [[String: String]]{
        let sortedPlaces = places.sorted {
            (location1, location2) -> Bool in
            if let number1 = Double(location1["distance"]!), let number2 = Double(location2["distance"]!) {
                return number1 < number2
            } else {
                return false
            }
        }
        return sortedPlaces
    }
    
    // MARK: View related Stuff
    override func viewDidLoad() {
        super.viewDidLoad()

    // Make this view controller a delegate of the Location Manager, so that it
    //is able to call functions provided in this view controller.
        locationManager.delegate = self as CLLocationManagerDelegate
    //set the level of accuracy for the user's location.
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
    //Ask the location manager to request authorisation from the user. Note that this
    //only happens once if the user selects the "when in use" option. If the user
    //denies access, then your app will not be provided with details of the user's
    //location.
        
        locationManager.requestWhenInUseAuthorization()
    //Once the user's location is being provided then ask for updates when the user
    //moves around.
        locationManager.startUpdatingLocation()
    //configure the map to show the user's location (with a blue dot).
        myMap.showsUserLocation = true
        
        if let url = URL(string: "https://cgi.csc.liv.ac.uk/~phil/Teaching/COMP228/eating_venues/data.json") {
            let session = URLSession.shared
            session.dataTask(with: url) { (data, response, err) in
                guard let jsonData = data else {
                    return
                }
                do {
                    let decoder = JSONDecoder()
                    let venuInfo = try decoder.decode(FoodData.self, from: jsonData)
                    var count = 0
                    for aVenue in venuInfo.food_venues {
                        count += 1
                        print("\(count) " + aVenue.name) }
                    DispatchQueue.main.async{
                        self.saveVenuesToCoreData(venues: venuInfo.food_venues)
                        self.fetchVenuesFromCoreData()
                        for i in 0..<self.places.count{
                            self.helperFunc(i)
                        }
                    }
                } catch let jsonErr {
                    print("Error decoding JSON", jsonErr)
                }
            }.resume()
            print("You are here!")
            }
        
        self.timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true, block: { _ in
            self.updateCounting()
        })
        
    }


}

