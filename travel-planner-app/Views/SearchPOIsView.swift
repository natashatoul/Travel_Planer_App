//
//  SearchPOIsView.swift
//  travel-nomads-app
//
//  Created by Natalia Kiriachek on 10/04/2026.
//
import SwiftUI
import MapKit
import SwiftData

struct SearchPOIsView: View {

    @StateObject private var viewModel: GeoLocationViewModel
    @State private var searchText = ""
    @State private var hasSearched = false
    @State private var showSaveToast = false
    @State private var savedCityName = ""
    @State private var mapPosition: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278),
        latitudinalMeters: 1000,
        longitudinalMeters: 1000
    ))

    init(controller: LocationController) {
        _viewModel = StateObject(wrappedValue: GeoLocationViewModel(controller: controller))
    }

    // Show London until the user searches for something
    private var locationsToDisplay: [GeoLocationModel] {
        if viewModel.geoLocation.isEmpty {
            return [GeoLocationModel(
                locationName: "London",
                latitude: 51.5074,
                longitude: -0.1278,
                locationType: .city
            )]
        }
        return viewModel.geoLocation
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                searchBar
                mapView
                resultsList
            }
            if showSaveToast {
                saveToast
            }
        }
    }

    // MARK: - Search bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)
            TextField("Search locations worldwide", text: $searchText)
                .textFieldStyle(.plain)
                .onSubmit {
                    Task {
                        await viewModel.searchLocations(query: searchText)
                        hasSearched = true
                    }
                }

            if viewModel.isSearching {
                ProgressView()
                    .scaleEffect(0.8)
            }

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                    hasSearched = false
                    viewModel.geoLocation = []
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                }
            }
        }
        .padding(10)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
        .padding()
    }

    // MARK: - Map
    private var mapView: some View {
        Map(position: $mapPosition) {
            ForEach(locationsToDisplay) { location in
                Annotation(location.locationName, coordinate: CLLocationCoordinate2D(
                    latitude: location.latitude,
                    longitude: location.longitude
                )) {
                    mapMarker(for: location)
                }
            }
        }
        .frame(height: 400)
        .clipped()
        .onChange(of: viewModel.geoLocation.count) {
            updateMapPosition(for: viewModel.geoLocation)
        }
    }

    private func mapMarker(for location: GeoLocationModel) -> some View {
        let saved = viewModel.isSaved(location)
        return VStack {
            Button {
                saveLocation(location)
            } label: {
                Image(systemName: saved ? "heart.fill" : "heart.circle.fill")
                    .foregroundStyle(saved ? .red : .blue)
                    .font(.title2)
                    .scaleEffect(saved ? 1.2 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: saved)
            }
            Text(location.locationName)
                .font(.caption2)
                .padding(4)
                .background(.white.opacity(0.8))
                .cornerRadius(4)
        }
    }

    // MARK: - Results
    @ViewBuilder
    private var resultsList: some View {
        if viewModel.geoLocation.isEmpty {
            emptyState
        } else {
            List(viewModel.geoLocation) { location in
                locationRow(for: location)
            }
            .listStyle(.plain)
        }
    }

    private func locationRow(for location: GeoLocationModel) -> some View {
        let saved = viewModel.isSaved(location)
        return HStack {
            VStack(alignment: .leading) {
                Text(location.locationName)
                    .font(.headline)
                Text("Lat: \(location.latitude, specifier: "%.4f"), Lon: \(location.longitude, specifier: "%.4f")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                saveLocation(location)
            } label: {
                Image(systemName: saved ? "heart.fill" : "heart")
                    .foregroundStyle(saved ? .red : .gray)
                    .scaleEffect(saved ? 1.2 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: saved)
            }
            .buttonStyle(.plain)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            zoomToLocation(location)
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.isSearching {
            EmptyView()
        } else if hasSearched {
            VStack {
                Image(systemName: "mappin.slash")
                    .font(.system(size: 50))
                    .foregroundStyle(.gray)
                Text("No results found")
                    .foregroundStyle(.secondary)
                    .padding()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Text("Search and tap ❤️ to save locations")
                .foregroundStyle(.secondary)
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Toast
    private var saveToast: some View {
        VStack {
            Spacer()
            HStack {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
                Text(savedCityName).bold()
                Text("has been saved to your travel bucket list")
            }
            .foregroundStyle(.white)
            .padding(.vertical, 12)
            .padding(.horizontal, 20)
            .background(Color.black.opacity(0.85))
            .cornerRadius(16)
            .shadow(radius: 8)
            .padding(.bottom, 40)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: - Actions
    private func saveLocation(_ location: GeoLocationModel) {
        let wasSaved = viewModel.isSaved(location)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            viewModel.toggleSave(location)
        }
        guard !wasSaved else { return }

        savedCityName = location.locationName
        withAnimation { showSaveToast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation { showSaveToast = false }
        }
    }

    private func updateMapPosition(for locations: [GeoLocationModel]) {
        guard let first = locations.first else { return }
        zoomToLocation(first)
    }

    private func zoomToLocation(_ location: GeoLocationModel) {
        withAnimation {
            mapPosition = .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: location.latitude, longitude: location.longitude),
                latitudinalMeters: 1000,
                longitudinalMeters: 1000
            ))
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: GeoLocationModel.self, configurations: config)
    let controller = LocationController(modelContext: container.mainContext)

    NavigationStack {
        SearchPOIsView(controller: controller)
    }
    .modelContainer(container)
}
