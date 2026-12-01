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

@MainActor
class LocationController: ObservableObject {
    @Published var savedLocations: [GeoLocationModel] = []
    var savedCities: [GeoLocationModel] {
        savedLocations.filter { $0.locationType == .city }
    }

    private var modelContext: ModelContext?
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        print("[DEBUG] LocationController initialized with SwiftData")
        loadSavedLocations()
    }
    
    init() {
        self.modelContext = nil
        print("[DEBUG] LocationController initialized (preview mode - no persistence)")
    }
    func loadSavedLocations() {
        guard let modelContext = modelContext else {
            print("[DEBUG]No modelContext - running in preview mode")
            return
        }
        
        let descriptor = FetchDescriptor<GeoLocationModel>(
            sortBy: [SortDescriptor(\.locationName)]
        )
        
        do {
            savedLocations = try modelContext.fetch(descriptor)
            print("[DEBUG]Loaded \(savedLocations.count) saved locations")
        } catch {
            print("[DEBUG]Failed to fetch locations: \(error)")
            savedLocations = []
        }
    }
    func saveLocation(_ location: GeoLocationModel) {
        guard !savedLocations.contains(where: { $0.id == location.id }) else {
            print("[DEBUG]Location already saved")
            return
        }
        modelContext?.insert(location)
        savedLocations.append(location)
        saveContext()
        print("[DEBUG] SAVED: '\(location.locationName)' - Total: \(savedLocations.count)")
    }
    
    func isSaved(_ location: GeoLocationModel) -> Bool {
        return savedLocations.contains(where: { $0.id == location.id })
    }

    func getLocation(by id: UUID) -> GeoLocationModel? {
        return savedLocations.first(where: { $0.id == id })
    }

    func deleteLocation(_ location: GeoLocationModel) {
        if let modelContext = modelContext {
            modelContext.delete(location)
        }
        savedLocations.removeAll(where: { $0.id == location.id })
        saveContext()
        print("[DEBUG] WARNING! DELETED: '\(location.locationName)' - Total: \(savedLocations.count)")
    }

    func clearAll() {
        let count = savedLocations.count
        
        if let modelContext = modelContext {
            for location in savedLocations {
                modelContext.delete(location)
            }
        }
        
        savedLocations.removeAll()
        saveContext()
        print("[DEBUG] WARNING! CLEARED ALL: \(count) locations removed")
    }

    func toggleSave(_ location: GeoLocationModel) {
        if isSaved(location) {
            deleteLocation(location)
        } else {
            saveLocation(location)
        }
    }
    private func saveContext() {
        guard let modelContext = modelContext else {
            print("[ERROR] saveContext: No modelContext - changes not persisted")
            return
        }
        do {
            try modelContext.save()
            print("[DEBUG] saveContext: Context saved successfully")
        } catch {
            print("[ERROR] Failed to save context: \(error.localizedDescription)")
        }
    }
}
