import SwiftUI
import CoreData

struct EditSpotView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let spot: StudySpot

    @State private var name: String = ""
    @State private var isWifiAvailable: Bool = true
    @State private var noiseLevel: String = "Moderate"
    private let noiseLevels = ["Quiet", "Moderate", "Loud"]

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Spot Details")) {
                    TextField("Name", text: $name)
                    Toggle("WiFi Available", isOn: $isWifiAvailable)
                    Picker("Noise Level", selection: $noiseLevel) {
                        ForEach(noiseLevels, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Edit Spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        name = spot.wrappedName
        isWifiAvailable = spot.isWifiAvailable
        noiseLevel = spot.wrappedNoiseLevel
    }

    private func save() {
        spot.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        spot.isWifiAvailable = isWifiAvailable
        spot.noiseLevel = noiseLevel
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Save error:", error)
        }
    }
}
