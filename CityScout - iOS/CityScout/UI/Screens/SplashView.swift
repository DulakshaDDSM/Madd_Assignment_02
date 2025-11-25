import SwiftUI
import UIKit

struct SplashView: View {
    @State private var scale: CGFloat = 0.85
    @State private var opacity: Double = 0.0

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(.systemBackground), Color(.secondarySystemBackground)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            Group {
                if UIImage(named: "CityScoutLogo") != nil {
                    Image("CityScoutLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 160, height: 160)
                } else {
                    LogoView()
                }
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}
