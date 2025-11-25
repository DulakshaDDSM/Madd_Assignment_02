import SwiftUI
import MapKit
import CoreData

struct HomeMapView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var locationManager = LocationManager()
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \StudySpot.timestamp, ascending: true)],
        animation: .default)
    private var spots: FetchedResults<StudySpot>
    
    @State private var showingAddSpot = false
    @State private var selectedSpot: StudySpot?
    @State private var showSpotDetail = false
    @State private var showingList = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Map View
            Map(
                coordinateRegion: $locationManager.region,
                showsUserLocation: true,
                annotationItems: spots.map { $0 },
                annotationContent: { spot in
                    MapAnnotation(coordinate: CLLocationCoordinate2D(latitude: spot.latitude, longitude: spot.longitude)) {
                        VStack(spacing: 0) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title)
                                .foregroundColor(spot.isWifiAvailable ? .blue : .gray)
                                .onTapGesture {
                                    selectedSpot = spot
                                    showSpotDetail = true
                                }
                            
                            Text(spot.wrappedName)
                                .font(.caption)
                                .padding(4)
                                .background(Color.white.opacity(0.8))
                                .cornerRadius(4)
                                .offset(y: -5)
                        }
                    }
                }
            )
            .ignoresSafeArea()
            .onAppear {
                locationManager.requestLocationPermission()
                locationManager.startUpdatingLocation()
            }
            
            // Floating controls
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        // List button
                        Button(action: {
                            showingList = true
                        }) {
                            Image(systemName: "list.bullet")
                                .font(.title2)
                                .padding(12)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        }
                        // User location button
                        Button(action: {
                            if let location = locationManager.userLocation?.coordinate {
                                withAnimation {
                                    locationManager.region = MKCoordinateRegion(
                                        center: location,
                                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                                    )
                                }
                            }
                        }) {
                            Image(systemName: "location.fill")
                                .font(.title2)
                                .padding(12)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        }
                        
                        // Add new spot button
                        Button(action: {
                            showingAddSpot = true
                        }) {
                            Image(systemName: "plus")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showingAddSpot) {
            NavigationView {
                AddSpotView()
                    .environment(\.managedObjectContext, viewContext)
            }
        }
        .sheet(isPresented: $showingList) {
            SpotsListView()
                .environment(\.managedObjectContext, viewContext)
        }
        .sheet(item: $selectedSpot) { spot in
            SpotDetailView(spot: spot)
        }
    }
}

struct SpotDetailView: View {
    let spot: StudySpot
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var favorites = FavoritesManager.shared
    @State private var showingEdit = false
    
    private var shareText: String {
        "Study Spot: \(spot.wrappedName)\nWiFi: \(spot.isWifiAvailable ? "Yes" : "No")\nNoise: \(spot.wrappedNoiseLevel)\nCoordinates: \(spot.latitude), \(spot.longitude)"
    }
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Map(coordinateRegion: .constant(
                    MKCoordinateRegion(
                        center: CLLocationCoordinate2D(
                            latitude: spot.latitude,
                            longitude: spot.longitude
                        ),
                        span: MKCoordinateSpan(
                            latitudeDelta: 0.01,
                            longitudeDelta: 0.01
                        )
                    )
                ), interactionModes: [])
                .frame(height: 200)
                .cornerRadius(10)
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(spot.wrappedName)
                            .font(.title2.bold())
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: spot.isWifiAvailable ? "wifi" : "wifi.slash")
                                .foregroundColor(spot.isWifiAvailable ? .green : .gray)
                            
                            Text(spot.wrappedNoiseLevel)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Location")
                            .font(.headline)
                        
                        HStack {
                            Image(systemName: "mappin.and.ellipse")
                                .foregroundColor(.red)
                            
                            VStack(alignment: .leading) {
                                Text("\(spot.latitude, specifier: "%.6f"), \(spot.longitude, specifier: "%.6f")")
                                
                                Text("Added \(spot.timestamp.formatted(.relative(presentation: .named)))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Spot Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Delete", role: .destructive) {
                        deleteSpot()
                    }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button(action: { favorites.toggle(id: spot.id) }) {
                        Image(systemName: favorites.isFavorite(id: spot.id) ? "star.fill" : "star")
                    }
                    if #available(iOS 16.0, *) {
                        ShareLink(item: shareText) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                    Button("Edit") { showingEdit = true }
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingEdit) {
                EditSpotView(spot: spot)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    private func deleteSpot() {
        viewContext.delete(spot)
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Delete error:", error)
        }
    }
}

struct HomeMapView_Previews: PreviewProvider {
    static var previews: some View {
        HomeMapView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
