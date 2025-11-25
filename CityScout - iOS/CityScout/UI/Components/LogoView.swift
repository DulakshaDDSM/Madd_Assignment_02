import SwiftUI

struct LogoView: View {
    var body: some View {
        ZStack {
            // Soft glow background
            Circle()
                .fill(LinearGradient(colors: [Color.blue.opacity(0.35), Color.purple.opacity(0.35)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
                .blur(radius: 8)
                .frame(width: 160, height: 160)

            // Gradient map pin symbol masked
            LinearGradient(colors: [Color.blue, Color.purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                .mask(
                    Image(systemName: "mappin.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                )
                .frame(width: 120, height: 120)
                .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 6)

            // Initials overlay for unique branding
            Text("CS")
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .kerning(1.5)
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
        }
        .accessibilityLabel("CityScout Logo")
    }
}
