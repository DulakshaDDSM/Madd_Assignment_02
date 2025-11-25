import SwiftUI
import CoreData
import CoreLocation

struct SpotsListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \StudySpot.timestamp, ascending: false)],
        animation: .default
    ) private var spots: FetchedResults<StudySpot>

    @StateObject private var locationManager = LocationManager()
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var wifiOnly = false
    @State private var selectedNoise = "All"
    private let noiseLevels = ["All", "Quiet", "Moderate", "Loud"]
    @State private var selectedDistance = "Any"
    private let distanceOptions = ["Any", "1 km", "5 km", "10 km"]

    var body: some View {
        NavigationView {
            List {
                Section {
                    Toggle("Wi-Fi only", isOn: $wifiOnly)
                    Picker("Noise", selection: $selectedNoise) {
                        ForEach(noiseLevels, id: \.self) { Text($0) }
                    }
                    Picker("Distance", selection: $selectedDistance) {
                        ForEach(distanceOptions, id: \.self) { Text($0) }
                    }
                }

                ForEach(filteredSpots, id: \.objectID) { spot in
                    NavigationLink(destination: EditSpotView(spot: spot)) {
                        SpotRowView(spot: spot) {
                            withAnimation { delete(spot) }
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) { delete(spot) } label: { Label("Delete", systemImage: "trash") }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $searchText)
            .navigationTitle("Study Spots")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                locationManager.requestLocationPermission()
                locationManager.startUpdatingLocation()
            }
        }
    }

    private var filteredSpots: [StudySpot] {
        spots.filter { spot in
            if wifiOnly && !spot.isWifiAvailable { return false }
            if selectedNoise != "All" && spot.wrappedNoiseLevel != selectedNoise { return false }
            if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                if !spot.wrappedName.localizedCaseInsensitiveContains(searchText) { return false }
            }
            if let maxKm = maxDistanceKm(selectedDistance) {
                guard let userLoc = locationManager.userLocation else { return true }
                let d = distanceKm(from: userLoc.coordinate, to: CLLocationCoordinate2D(latitude: spot.latitude, longitude: spot.longitude))
                if d > maxKm { return false }
            }
            return true
        }
    }

    private func maxDistanceKm(_ label: String) -> Double? {
        switch label {
        case "1 km": return 1
        case "5 km": return 5
        case "10 km": return 10
        default: return nil
        }
    }

    private func distanceKm(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let a = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let b = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return a.distance(from: b) / 1000.0
    }

    private func delete(_ spot: StudySpot) {
        viewContext.delete(spot)
        do { try viewContext.save() } catch { print("Delete error:", error) }
    }
}
