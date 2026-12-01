//
//  GeoLocationModel.swift
//  travel-nomads-app
//
//  Created by Natalia Kiriachek on 10/04/2026.
//

import Foundation
import SwiftData

enum LocationType: String, Codable, CaseIterable {
    case city
    case poi
}

@Model
class GeoLocationModel: Identifiable, Equatable {
    @Attribute(.unique) var id: UUID = UUID()  // ensures unique ID for SwiftUI
    var locationName: String
    var latitude: Double
    var longitude: Double
    var locationType: LocationType //enum removes ambiguity and ensures type safety
    
    // Wikipedia metadata
    var wikipediaPageID: Int?
    var wikipediaTitle: String?
    var thumbnailURLString: String?

    @Relationship(inverse: \GeoLocationModel.pointsOfInterest)
    var parentCity: GeoLocationModel?
    @Relationship(deleteRule: .cascade)
    var pointsOfInterest: [GeoLocationModel] = []
    
    init(id: UUID = UUID(), locationName: String, latitude: Double, longitude: Double, locationType: LocationType = .city, parentCity: GeoLocationModel? = nil, wikipediaPageID: Int? = nil, wikipediaTitle: String? = nil, thumbnailURLString: String? = nil) {
        self.id = id
        self.locationName = locationName
        self.latitude = latitude
        self.longitude = longitude
        self.locationType = locationType
        self.parentCity = parentCity
        self.pointsOfInterest = []
        self.wikipediaPageID = wikipediaPageID
        self.wikipediaTitle = wikipediaTitle
        self.thumbnailURLString = thumbnailURLString
    }
}

