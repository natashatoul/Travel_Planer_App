//
//  travel_planner_appTests.swift
//  travel-planner-appTests
//
//  Created by Natalia Kiriachek on 04/12/2026.
//

import Testing
import SwiftData
@testable import travel_planner_app

@MainActor
struct LocationControllerTests {
    let container: ModelContainer
    let controller: LocationController

    // Swift Testing creates a fresh instance for every test,
    // so each test starts with an empty in-memory database
    init() throws {
        container = try ModelContainer(
            for: GeoLocationModel.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        controller = LocationController(modelContext: container.mainContext)
    }

    private func makeCity(_ name: String = "Paris") -> GeoLocationModel {
        GeoLocationModel(locationName: name, latitude: 48.85, longitude: 2.35, locationType: .city)
    }

    private func makePOI(_ name: String) -> GeoLocationModel {
        GeoLocationModel(locationName: name, latitude: 48.86, longitude: 2.34, locationType: .poi)
    }

    private func storedCount() throws -> Int {
        try container.mainContext.fetch(FetchDescriptor<GeoLocationModel>()).count
    }

    @Test func savingTheSameCityTwiceKeepsOne() {
        controller.saveLocation(makeCity())
        controller.saveLocation(makeCity())
        #expect(controller.savedCities.count == 1)
    }

    @Test func unsavedPlaceCandidateDoesNotReachTheDatabase() throws {
        controller.saveLocation(makeCity())
        _ = makePOI("Louvre") // a suggestion that the user never saved
        #expect(try storedCount() == 1) // only the city
    }

    @Test func savedPlaceBelongsToItsCityAndIsMarkedUserSaved() {
        let city = makeCity()
        controller.saveLocation(city)
        controller.savePOI(makePOI("Louvre"), underCity: city)

        let places = controller.savedLocations.filter { $0.locationType == .poi }
        #expect(places.count == 1)
        #expect(places.first?.parentCity?.id == city.id)
        #expect(places.first?.isUserSaved == true)
    }

    @Test func savingTheSamePlaceTwiceDoesNotCreateADuplicate() throws {
        let city = makeCity()
        controller.saveLocation(city)
        controller.savePOI(makePOI("Louvre"), underCity: city)
        controller.savePOI(makePOI("Louvre"), underCity: city)

        let places = controller.savedLocations.filter { $0.locationType == .poi }
        #expect(places.count == 1)
        #expect(try storedCount() == 2) // the city and one place
    }

    @Test func placeIsNotSavedWhenItsCityIsNotSaved() {
        controller.savePOI(makePOI("Louvre"), underCity: makeCity())
        #expect(controller.savedLocations.isEmpty)
    }

    @Test func deletingACityDeletesItsPlaces() {
        let city = makeCity()
        controller.saveLocation(city)
        controller.savePOI(makePOI("Louvre"), underCity: city)
        controller.deleteLocation(city)
        #expect(controller.savedLocations.isEmpty)
    }
}
