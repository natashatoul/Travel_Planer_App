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
        // Schemas to enforce data contracts
        let schema = Schema([
            GeoLocationModel.self,
            TravelNoteModel.self,
        // MARK: add models here
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    // Controllers for data persistence across app
    @StateObject private var locationController: LocationController
    @StateObject private var notesController: NotesController
    // MARK: ADD DATA CONTROLLERS HERE
    
    // Initialiser for model context and the data container
    // wraps the state object with the model context for data access
    init() {
        let context = sharedModelContainer.mainContext
        _locationController = StateObject(wrappedValue: LocationController(modelContext: context))
        _notesController = StateObject(wrappedValue: NotesController(modelContext: context))
    }
    
    // Pass data to views with @EnvironmentObject
    var body: some Scene {
        WindowGroup {
            // Environments passes controller functions to views and take dependencies in params
            // ModelContainer provides access to data across views and view models
            ContentView()
                .environmentObject(locationController)
                .environmentObject(notesController)
        }
        .modelContainer(sharedModelContainer)
    }
}
