//
//  SavedPlacesView.swift
//  travel-nomads-app
//
//  Created by Natalia Kiriachek on 10/04/2026.
//

import SwiftUI
import SwiftData

struct SavedPlacesView: View {
    @EnvironmentObject var controller: LocationController
    let city: GeoLocationModel

    private var savedPOIs: [GeoLocationModel] {
        controller.savedLocations.filter {
            $0.parentCity?.id == city.id && $0.locationType == .poi
        }
    }

    var body: some View {
        Group {
            if savedPOIs.isEmpty {
                ContentUnavailableView(
                    "No saved places yet",
                    systemImage: "heart.slash",
                    description: Text("Go back and mark places on the map")
                )
            } else {
                List {
                    ForEach(savedPOIs) { poi in
                        Text(poi.locationName).font(.headline)
                    }
                    .onDelete { indexSet in
                        let toDelete = indexSet.map { savedPOIs[$0] }
                        toDelete.forEach { controller.deleteLocation($0) }
                    }
                }
                .listStyle(.plain)
                .safeAreaInset(edge: .bottom) {
                    Text("\(savedPOIs.count) saved place(s)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Places in \(city.locationName)")
    }
}
