//
//  GeoLocationViewModel.swift
//  travel-nomads-app
//
//  Created by Natalia Kiriachek on 10/04/2026.
//

import Foundation
import SwiftData
import MapKit
import CoreLocation
import Combine

@MainActor
class GeoLocationViewModel: ObservableObject {
    @Published var geoLocation: [GeoLocationModel] = []
    @Published var mapRegion: MKCoordinateRegion
    @Published var searchResults: [GeoLocationModel] = []
    @Published var markedPOIs: [GeoLocationModel] = []
    @Published private(set) var presetPOIs: [GeoLocationModel] = []
    @Published var discoveredPOIs: [GeoLocationModel] = []
    @Published var currentCitySavedPOIs: [GeoLocationModel] = []
    @Published var isSearching = false
    @Published var errorMessage: String?
    private var controller: LocationController
    init(controller: LocationController) {
        self.controller = controller
        let londonCoordinate = CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)
        self.mapRegion = MKCoordinateRegion(
            center: londonCoordinate,
            latitudinalMeters: 1000,
            longitudinalMeters: 1000
        )
    }
    func searchLocations(query: String) async {
        guard !query.isEmpty else {
            geoLocation = []
            return
        }
        isSearching = true
        geoLocation = [] // clean old search
        errorMessage = nil
        
        let searchRequest = MKLocalSearch.Request()
        searchRequest.naturalLanguageQuery = query
        searchRequest.region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 180, longitudeDelta: 360)
            )
        
        let search = MKLocalSearch(request: searchRequest)
        do {
            let response = try await search.start()
            geoLocation = response.mapItems.compactMap { item in
                let coordinate = item.location.coordinate
                guard CLLocationCoordinate2DIsValid(coordinate) else { return nil }
                return GeoLocationModel(
                    locationName: item.name ?? "Unknown Location",
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    locationType: .city
                )
            }
            if let firstResult = geoLocation.first {
                centerMap(on: firstResult)
            }
            
        } catch {
            print("Search error: \(error.localizedDescription)")
            geoLocation = []
            errorMessage = "Search failed: \(error.localizedDescription)"
        }
        isSearching = false
    }
    func centerMap(on location: GeoLocationModel) {
        mapRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: location.latitude, longitude: location.longitude),
            latitudinalMeters: 1000,
            longitudinalMeters: 1000
        )
    }
    func saveLocation(_ location: GeoLocationModel) {
        controller.saveLocation(location)
    }
    
    func isSaved(_ location: GeoLocationModel) -> Bool {
        return controller.isSaved(location)
    }
    
    func toggleSave(_ location: GeoLocationModel) {
        controller.toggleSave(location)
    }
    
    func deleteLocation(_ location: GeoLocationModel) {
        controller.deleteLocation(location)
    }
    
    func reloadCurrentCityPOIs(for city: GeoLocationModel) {
        currentCitySavedPOIs = controller.savedLocations.filter {
            $0.parentCity?.id == city.id && $0.locationType == .poi
        }
    }

    func isPOISaved(_ poi: GeoLocationModel) -> Bool {
        controller.isSaved(poi)
    }

    func savePOI(_ poi: GeoLocationModel, underCity city: GeoLocationModel) {
        controller.savePOI(poi, underCity: city)
        reloadCurrentCityPOIs(for: city)
    }

    func deletePOI(_ poi: GeoLocationModel) {
        controller.deleteLocation(poi)
        if let city = poi.parentCity {
            reloadCurrentCityPOIs(for: city)
        }
    }

    func discoverPOIs(for city: GeoLocationModel) async {
        mapRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: city.latitude, longitude: city.longitude),
            latitudinalMeters: 2000,
            longitudinalMeters: 2000
        )
        let request = MKLocalSearch.Request()
        //         Note - this returned shops and restaurants - filter had to be set
        request.naturalLanguageQuery = "tourist places"
        request.region = mapRegion
        let search = MKLocalSearch(request: request)
        do {
            let response = try await search.start()
            let uniquePOIs = response.mapItems.compactMap { item -> GeoLocationModel? in
                let coordinate = item.location.coordinate
                guard CLLocationCoordinate2DIsValid(coordinate) else { return nil }
                return GeoLocationModel(
                    locationName: item.name ?? "Unknown Place",
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    locationType: .poi,
                    parentCity: nil
                )
            }
            var seen = Set<String>()
            let filtered = uniquePOIs.filter { poi in
                let key = "\(poi.locationName)-\(poi.latitude)-\(poi.longitude)"
                if seen.contains(key) { return false }
                seen.insert(key)
                return true
            }
            presetPOIs = Array(filtered.prefix(15))
            print("🔍 Discovered preset POIs: \(presetPOIs.map { $0.locationName })")
        } catch {
            print("❌ Error discovering POIs: \(error.localizedDescription)")
            presetPOIs = []
            errorMessage = "Failed to discover places: \(error.localizedDescription)"
        }
    }

    func searchPOIs(query: String, in city: GeoLocationModel) async {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        isSearching = true
        let searchRequest = MKLocalSearch.Request()
        searchRequest.naturalLanguageQuery = query
        searchRequest.pointOfInterestFilter = MKPointOfInterestFilter(including: [
            .museum,
            .nationalPark,
            .park,
            .theater,
            .movieTheater,
            .aquarium,
            .zoo,
            .stadium,
            .castle,
            .fortress,
            .landmark
        ])
        
        searchRequest.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: city.latitude, longitude: city.longitude),
            latitudinalMeters: 1000,
            longitudinalMeters: 1000
        )
        
        let search = MKLocalSearch(request: searchRequest)
        do {
            let response = try await search.start()
            let savedPOIKeys = Set(controller.savedLocations
                .filter { $0.locationType == .poi && $0.parentCity?.id == city.id }
                .map { "\($0.locationName)-\($0.latitude)-\($0.longitude)" })
            
            let queryLowercased = query.lowercased()
            
            let results = response.mapItems.compactMap { item -> GeoLocationModel? in
                let coordinate = item.location.coordinate
                guard CLLocationCoordinate2DIsValid(coordinate) else { return nil }
                
                let itemName = item.name ?? "Unknown Location"
                // Only include exact or very close matches (Claude)
                guard itemName.lowercased().contains(queryLowercased) ||
                        queryLowercased.contains(itemName.lowercased()) else {
                    return nil
                }
                
                let poi = GeoLocationModel(
                    locationName: itemName,
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    locationType: .poi,
                    parentCity: nil
                )
                let key = "\(poi.locationName)-\(poi.latitude)-\(poi.longitude)"
                // Exclude if already saved in database
                return savedPOIKeys.contains(key) ? nil : poi
            }
            
            // MARK: Only return exact matches (top 3 most relevant)
            searchResults = Array(results.prefix(3))
            print("🔍 Found \(searchResults.count) exact matches for '\(query)'")
            
            // MARK: Zoom map to first search result for better visibility
            if let firstResult = searchResults.first {
                centerMap(on: firstResult)
            }
        } catch {
            print("❌ Search error: \(error.localizedDescription)")
            searchResults = []
            errorMessage = "Search failed: \(error.localizedDescription)"
        }
        isSearching = false
    }
 
    func markPOI(_ poi: GeoLocationModel) {
        // If in preset, only mark if not already marked
        if presetPOIs.contains(where: { $0.id == poi.id }) {
            if !markedPOIs.contains(where: { $0.id == poi.id }) {
                markedPOIs.append(poi)
            }
        } else {
            // User can add more than 10, but not duplicate
            if !markedPOIs.contains(where: { $0.id == poi.id }) {
                markedPOIs.append(poi)
            }
        }
    }
    
    func unmarkPOI(_ poi: GeoLocationModel) {
        // Remove from markedPOIs, but do not remove from presetPOIs
        markedPOIs.removeAll(where: { $0.id == poi.id })
    }

    func isPOIMarked(_ poi: GeoLocationModel) -> Bool {
        return markedPOIs.contains(where: { $0.id == poi.id })
    }
    
    func isPresetPOI(_ poi: GeoLocationModel) -> Bool {
        return presetPOIs.contains(where: { $0.id == poi.id })
    }
    
    func clearSearch() {
        searchResults = []
    }
}
