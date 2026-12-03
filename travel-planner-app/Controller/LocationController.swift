//
//  LocationController .swift
//  travel-nomads-app
//
//  Created by Natalia Kiriachek on 10/04/2026.
//

import Foundation
import SwiftData
import SwiftUI
import Combine
import MapKit
import CoreLocation


@MainActor
class LocationController: ObservableObject {
    @Published var savedLocations: [GeoLocationModel] = []

    var savedCities: [GeoLocationModel] {
        savedLocations.filter { $0.locationType == .city }
    }
  
    private var modelContext: ModelContext?
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadSavedLocations()
    }
    
    init() {
        self.modelContext = nil
    }

    func loadSavedLocations() {
        guard let modelContext = modelContext else {
            return
        }
        
        let descriptor = FetchDescriptor<GeoLocationModel>(
            sortBy: [SortDescriptor(\.locationName)]
        )
        
        do {
            let all = try modelContext.fetch(descriptor)
            sanitizeStore(all, in: modelContext)
            savedLocations = try modelContext.fetch(descriptor)
        } catch {
            savedLocations = []
        }
    }

    private func sanitizeStore(_ all: [GeoLocationModel], in modelContext: ModelContext) {
        let cityNames = Set(
            all.filter { $0.locationType == .city }
                .map { normalizedCityName($0.locationName) }
        )

        var seenKeys: Set<String> = []
        var removed = 0

        for location in all {
            if location.locationType == .poi {
                let parentKey = parentIdentity(for: location)
                let isOrphan = parentKey == "nil" || !cityNames.contains(parentKey)
                let isLegacy = location.isUserSaved != true
                if isOrphan || isLegacy {
                    if let parent = location.parentCity {
                        parent.pointsOfInterest.removeAll { $0.id == location.id }
                    }
                    location.parentCity = nil
                    modelContext.delete(location)
                    removed += 1
                    continue
                }
            }

            let key = semanticKey(for: location)
            if seenKeys.contains(key) {
                modelContext.delete(location)
                removed += 1
            } else {
                seenKeys.insert(key)
            }
        }

        if removed > 0 {
            try? modelContext.save()
        }
    }

    func saveLocation(_ location: GeoLocationModel) {
        guard location.locationType == .city else {
            print("[DEBUG] Ignored non-city in saveLocation: '\(location.locationName)'")
            return
        }

        guard !isDuplicate(location) else {
            return
        }
        modelContext?.insert(location)
        savedLocations.append(location)
        saveContext()
    }

    // Save a POI only when explicitly requested (heart tap)
    func savePOI(_ poi: GeoLocationModel, underCity city: GeoLocationModel) {
        guard poi.locationType == .poi, let modelContext else { return }

        let parentCity = savedCities.first(where: { $0.id == city.id })
            ?? savedCities.first(where: { normalizedCityName($0.locationName) == normalizedCityName(city.locationName) })
        guard let parentCity else { return }

        // Check for a duplicate BEFORE creating the object:
        // creating it with a parent would already put it into the database
        let alreadySaved = savedLocations.contains {
            $0.locationType == .poi &&
            $0.parentCity?.id == parentCity.id &&
            $0.locationName.lowercased() == poi.locationName.lowercased()
        }
        guard !alreadySaved else { return }

        let poiToSave = GeoLocationModel(
            locationName: poi.locationName,
            latitude: poi.latitude,
            longitude: poi.longitude,
            locationType: .poi,
            parentCity: parentCity,
            isUserSaved: true
        )
        modelContext.insert(poiToSave)
        savedLocations.append(poiToSave)
        saveContext()
    }
    
    func savePOIWithFeedback(_ poi: GeoLocationModel, underCity city: GeoLocationModel) -> Bool {
        guard poi.locationType == .poi else {
            print("[DEBUG] savePOIWithFeedback: Invalid POI type")
            return false
        }

        guard let modelContext = modelContext else {
            print("[DEBUG] savePOIWithFeedback: No model context available")
            return false
        }

        let persistedCity = savedCities.first(where: { $0.id == city.id })
            ?? savedCities.first(where: { normalizedCityName($0.locationName) == normalizedCityName(city.locationName) })

        guard let parentCity = persistedCity else {
            print("[DEBUG] savePOIWithFeedback: City '\(city.locationName)' not found in saved cities")
            return false
        }

        let poiToSave = GeoLocationModel(
            locationName: poi.locationName,
            latitude: poi.latitude,
            longitude: poi.longitude,
            locationType: .poi,
            parentCity: parentCity,
            isUserSaved: true
        )

        if isDuplicate(poiToSave) {
            print("[DEBUG] savePOIWithFeedback: POI '\(poi.locationName)' already saved")
            return false
        }

        modelContext.insert(poiToSave)
        savedLocations.append(poiToSave)
        saveContext()
        
        print(" POI '\(poi.locationName)' saved successfully")
        return true
    }
    

    func isSaved(_ location: GeoLocationModel) -> Bool {
        return isDuplicate(location)
    }
    
    private func isDuplicate(_ location: GeoLocationModel) -> Bool {
        savedLocations.contains { saved in
            saved.locationName.lowercased() == location.locationName.lowercased() &&
            saved.locationType == location.locationType &&
            parentIdentity(for: saved) == parentIdentity(for: location)
        }
    }

    func getLocation(by id: UUID) -> GeoLocationModel? {
        return savedLocations.first(where: { $0.id == id })
    }

    func deleteLocation(_ location: GeoLocationModel) {
        guard let modelContext = modelContext else {
            return
        }

        let allInStore = (try? modelContext.fetch(FetchDescriptor<GeoLocationModel>())) ?? []
        let deletionSemanticKey = semanticKey(for: location)
        let deletedCityIdentity = normalizedCityName(location.locationName)

        let matches = allInStore.filter { item in
            if location.locationType == .city {
                return (item.locationType == .city && normalizedCityName(item.locationName) == deletedCityIdentity)
                    || parentIdentity(for: item) == deletedCityIdentity
            }

            return semanticKey(for: item) == deletionSemanticKey
        }

        let itemsToDelete = matches.isEmpty ? [location] : matches
        for item in itemsToDelete {
            // Break relationship first so SwiftData does not keep the object alive through parent references.
            if let parent = item.parentCity {
                parent.pointsOfInterest.removeAll {
                    semanticKey(for: $0) == semanticKey(for: item)
                }
            }
            item.parentCity = nil
            modelContext.delete(item)
        }

        savedLocations.removeAll { item in
            if location.locationType == .city {
                return (item.locationType == .city && normalizedCityName(item.locationName) == deletedCityIdentity)
                    || parentIdentity(for: item) == deletedCityIdentity
            }
            return semanticKey(for: item) == deletionSemanticKey
        }

        saveContext()
        loadSavedLocations()
    }

    private func semanticKey(for location: GeoLocationModel) -> String {
        let normalizedName = normalizedCityName(location.locationName)
        let parentKey = parentIdentity(for: location)
        return "\(normalizedName)|\(location.locationType.rawValue)|\(parentKey)"
    }

    private func parentIdentity(for location: GeoLocationModel) -> String {
        guard let parentCity = location.parentCity else { return "nil" }
        return normalizedCityName(parentCity.locationName)
    }

    private func normalizedCityName(_ name: String) -> String {
        name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
    }

    func clearAll() {
        if let modelContext = modelContext {
            for location in savedLocations {
                modelContext.delete(location)
            }
        }
        
        savedLocations.removeAll()
        saveContext()
    }

    func toggleSave(_ location: GeoLocationModel) {
        guard location.locationType == .city else {
            return
        }

        if isSaved(location) {
            deleteLocation(location)
        } else {
            saveLocation(location)
        }
    }

    func resolveTimeZone(for latitude: Double, longitude: Double) async -> TimeZone? {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        guard let request = MKReverseGeocodingRequest(location: location) else {
            return nil
        }

        do {
            let mapItems = try await request.mapItems
            return mapItems.first?.timeZone
        } catch {
            return nil
        }
    }

    private func saveContext() {
        guard let modelContext = modelContext else {
            return
        }
        do {
            try modelContext.save()
        } catch {

        }
    }
}
