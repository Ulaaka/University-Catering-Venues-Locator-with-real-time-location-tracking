//
//  PlaceList+CoreDataProperties.swift
//  gpxTry
//
//  Created by Nyamdorj Bat-Erdene on 2024.12.01.
//
//

import Foundation
import CoreData


extension PlaceList {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PlaceList> {
        return NSFetchRequest<PlaceList>(entityName: "PlaceList")
    }

    @NSManaged public var amenities: [String]?
    @NSManaged public var building: String?
    @NSManaged public var description_venue: String?
    @NSManaged public var disliked: Bool
    @NSManaged public var lastModified: String?
    @NSManaged public var lat: String?
    @NSManaged public var liked: Bool
    @NSManaged public var lon: String?
    @NSManaged public var name: String?
    @NSManaged public var openingTimes: [String]?
    @NSManaged public var photos: [String]?
    @NSManaged public var url: String?
    @NSManaged public var distance: Double

}

extension PlaceList : Identifiable {

}
