//
//  travel_nomads_appApp.swift
//  travel-nomads-app
//
//  Created by Natalia Kiriachek on 10/04/2026.
//

import SwiftUI
import SwiftData

@main
struct travel_nomads_appApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            GeoLocationModel.self,
            TravelNoteModel.self, ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
  
    @StateObject private var locationController: LocationController
    @StateObject private var notesController: NotesController

    init() {
        let context = sharedModelContainer.mainContext
        _locationController = StateObject(wrappedValue: LocationController(modelContext: context))
        _notesController = StateObject(wrappedValue: NotesController(modelContext: context))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(locationController)
                .environmentObject(notesController)
        }
        .modelContainer(sharedModelContainer)
    }
}
