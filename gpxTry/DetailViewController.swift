import UIKit

class DetailViewController: UIViewController {
    var relayCurrentPlace: Int?
    var RelayPlaces = [[String: String]]()

    
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var buildingLabel: UILabel!
    
    @IBOutlet var description_venueText: UITextView!
    
    @IBOutlet var openingTimesText: UITextView!
    
    @IBOutlet var amenitiesText: UITextView!
    
    @IBOutlet weak var photosLabel: UILabel!
    
    
    @IBOutlet var urltext: UITextView!
    
    @IBAction func goBack(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        nameLabel.text = RelayPlaces[relayCurrentPlace!]["name"]
        buildingLabel.text = RelayPlaces[relayCurrentPlace!]["building"]
        
        
        description_venueText.isEditable = false
        if let string =  RelayPlaces[relayCurrentPlace!]["description_venue"]{
            description_venueText.text = string

        }
        
        openingTimesText.isEditable = false
        if let string =  RelayPlaces[relayCurrentPlace!]["openingTimes"]{
            openingTimesText.text = string

        }
        
        amenitiesText.isEditable = false
        if let string =  RelayPlaces[relayCurrentPlace!]["amenities"]{
            amenitiesText.text = string

        }
        
        photosLabel.text = RelayPlaces[relayCurrentPlace!]["photos"]
        let urlString = RelayPlaces[relayCurrentPlace!]["url"]
        
        if let url = URL(string: urlString!) {

            let attributedString = NSMutableAttributedString(string: urlString!)
            attributedString.setAttributes([.link: url], range: NSMakeRange(0, urlString!.count))

            self.urltext.attributedText = attributedString
            self.urltext.isUserInteractionEnabled = true
            self.urltext.isEditable = false

            self.urltext.linkTextAttributes = [
                .foregroundColor: UIColor.blue,
                .underlineStyle: NSUnderlineStyle.single.rawValue
            ]
        } else {
            self.urltext.text = "No URL available"
            self.urltext.isUserInteractionEnabled = false
            self.urltext.isEditable = false
        }


    }
    

}
