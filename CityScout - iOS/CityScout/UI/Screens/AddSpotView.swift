import SwiftUI
import CoreLocation
import CoreData

struct AddSpotView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    @StateObject private var locationManager = LocationManager()
    
    @State private var name: String = ""
    @State private var isWifiAvailable: Bool = true
    @State private var noiseLevel: String = "Moderate"
    @State private var isSaving = false
    @State private var showLocationError = false
    
    private let noiseLevels = ["Quiet", "Moderate", "Loud"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Spot Details")) {
                    TextField("Name", text: $name)
                    
                    Toggle("WiFi Available", isOn: $isWifiAvailable)
                    
                    Picker("Noise Level", selection: $noiseLevel) {
                        ForEach(noiseLevels, id: \.self) { level in
                            Text(level).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Location")) {
                    if let location = locationManager.userLocation {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "mappin.and.ellipse")
                                Text("Current Location")
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                            Text("Lat: \(location.coordinate.latitude, specifier: "%.6f")")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("Lng: \(location.coordinate.longitude, specifier: "%.6f")")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    } else {
                        HStack {
                            ProgressView()
                            Text("Getting your location...")
                        }
                    }
                }
                
                if showLocationError {
                    Section {
                        Text("Unable to get your current location. Please check your location settings and try again.")
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Add Study Spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSpot()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || locationManager.userLocation == nil)
                }
            }
            .onAppear {
                locationManager.requestLocationPermission()
                locationManager.startUpdatingLocation()
                
                // Show error if we can't get location after a delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    if locationManager.authorizationStatus != .authorizedWhenInUse && locationManager.authorizationStatus != .authorizedAlways {
                        showLocationError = true
                    }
                }
            }
        }
    }
    
    private func saveSpot() {
        guard let location = locationManager.userLocation else {
            showLocationError = true
            return
        }
        
        isSaving = true
        
        let newSpot = StudySpot(context: viewContext)
        newSpot.id = UUID()
        newSpot.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        newSpot.latitude = location.coordinate.latitude
        newSpot.longitude = location.coordinate.longitude
        newSpot.isWifiAvailable = isWifiAvailable
        newSpot.noiseLevel = noiseLevel
        newSpot.timestamp = Date()
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving spot: \(error.localizedDescription)")
            // Handle error (you might want to show an alert here)
            isSaving = false
        }
    }
}

struct AddSpotView_Previews: PreviewProvider {
    static var previews: some View {
        AddSpotView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
