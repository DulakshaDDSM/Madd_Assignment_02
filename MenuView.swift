import SwiftUI

struct MenuView: View {
    @State private var bgRotate = false
    @State private var titleGlow = false
    @State private var subtitleShimmer = false
    @State private var contentAppear = false
    // If you specifically target macOS/tvOS and want focus effects, re-enable this.
    // @FocusState private var isPlayFocused: Bool

    var body: some View {
        ZStack {
            RadialGradient(colors: [Color.black, Color.blue.opacity(0.3), Color.black], center: .center, startRadius: 10, endRadius: 1000)
                .ignoresSafeArea()
                .overlay(rotatingNeonAura)

            VStack(spacing: 32) {
                Text("Neon Slide")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                    .shadow(color: .cyan.opacity(titleGlow ? 0.9 : 0.4), radius: titleGlow ? 28 : 8, x: 0, y: 0)
                    .shadow(color: .blue.opacity(titleGlow ? 0.6 : 0.2), radius: titleGlow ? 22 : 6, x: 0, y: 0)
                    .scaleEffect(titleGlow ? 1.02 : 1.0)

                Text("Slide the tiles. Chase the score.")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white.opacity(0.8))
                    .overlay(alignment: .leading) { shimmerOverlay.mask(
                        Text("Slide the tiles. Chase the score.")
                            .font(.title3.weight(.semibold))
                    )}

                NavigationLink {
                    BinaryGameView()
                        .navigationBarBackButtonHidden(false)
                } label: {
                    Text("Play")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 36)
                        .padding(.vertical, 14)
                        .background(Color.cyan.opacity(0.25))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .shadow(color: .cyan.opacity(0.6), radius: 10, x: 0, y: 0)
                        // If you re-enable focus, uncomment these:
                        // .scaleEffect(isPlayFocused ? 1.08 : 1.0)
                        // .rotation3DEffect(.degrees(isPlayFocused ? 8 : 0), axis: (x: 1, y: 0, z: 0))
                        // .shadow(color: .cyan.opacity(isPlayFocused ? 0.9 : 0.4), radius: isPlayFocused ? 18 : 8)
                }
                .buttonStyle(.plain)
                // .focusable(true)
                // .focused($isPlayFocused)

                VStack(spacing: 8) {
                    Text("Controls")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.9))
                    Text("Use arrow keys / swipe (trackpad) to move tiles.")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 8)

                Spacer()
            }
            .padding(.top, 80)
            .padding(.horizontal, 24)
            .opacity(contentAppear ? 1 : 0)
            .offset(y: contentAppear ? 0 : 24)
            .animation(.spring(response: 0.7, dampingFraction: 0.8, blendDuration: 0.2), value: contentAppear)
        }
        .onAppear {
            contentAppear = true
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                titleGlow = true
            }
            withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) {
                bgRotate = true
            }
            // Kick off shimmer cycle
            subtitleShimmer.toggle()
        }
    }
}

#Preview {
    NavigationStack {
        MenuView()
    }
    .preferredColorScheme(.dark)
}

// MARK: - Animated Background & Shimmer
private extension MenuView {
    var rotatingNeonAura: some View {
        GeometryReader { geo in
            let size = max(geo.size.width, geo.size.height) * 1.2
            Circle()
                .fill(
                    AngularGradient(
                        colors: [
                            Color.cyan.opacity(0.20),
                            Color.blue.opacity(0.18),
                            Color.purple.opacity(0.16),
                            Color.cyan.opacity(0.20)
                        ],
                        center: .center
                    )
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(bgRotate ? 360 : 0))
                .blur(radius: 90)
                .blendMode(.screen)
                .opacity(0.35)
                .position(x: geo.size.width/2, y: geo.size.height/2)
        }
        .allowsHitTesting(false)
    }

    var shimmerOverlay: some View {
        LinearGradient(
            colors: [
                .clear,
                .white.opacity(0.9),
                .clear
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: 220, height: 30)
        .rotationEffect(.degrees(20))
        .offset(x: subtitleShimmer ? 700 : -700)
        .animation(.linear(duration: 2.6).repeatForever(autoreverses: false), value: subtitleShimmer)
        .allowsHitTesting(false)
    }
}
