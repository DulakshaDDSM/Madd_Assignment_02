import SwiftUI
import CoreData

struct SpotRowView: View {
    let spot: StudySpot
    var onDelete: (() -> Void)? = nil
    
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 12) {
            // WiFi indicator
            Image(systemName: spot.isWifiAvailable ? "wifi" : "wifi.slash")
                .foregroundColor(spot.isWifiAvailable ? .green : .gray)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(spot.wrappedName)
                    .font(.headline)
                
                HStack {
                    // Noise level indicator
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundColor(.blue)
                    Text(spot.wrappedNoiseLevel)
                        .font(.subheadline)
                    
                    Spacer()
                    
                    // Display relative time since the spot was added
                    Text(spot.timestamp.formatted(.relative(presentation: .named)))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 8)
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .scaleEffect(isAnimating ? 1.0 : 0.8)
        .opacity(isAnimating ? 1.0 : 0.5)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                isAnimating = true
            }
        }
        .contextMenu {
            Button(role: .destructive) {
                withAnimation {
                    onDelete?()
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
            
            Button {
                // Add to favorites action
            } label: {
                Label("Add to Favorites", systemImage: "star")
            }
            
            Button {
                // Share action
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
            }
        }
    }
}

struct SpotRowView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let spot = StudySpot(context: context)
        spot.id = UUID()
        spot.name = "Library"
        spot.latitude = 37.7749
        spot.longitude = -122.4194
        spot.isWifiAvailable = true
        spot.noiseLevel = "Quiet"
        spot.timestamp = Date()
        
        return SpotRowView(spot: spot)
            .padding()
            .previewLayout(.sizeThatFits)
    }
}
