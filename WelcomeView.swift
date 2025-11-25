import SwiftUI

struct WelcomeView: View {
    @ObservedObject var logic: GameLogic
    @State private var goGame = false
    @State private var goHowTo = false
    @State private var goSettings = false
    @FocusState private var focused: FocusTarget?

    private enum FocusTarget: Hashable { case start, howto, settings }

    var body: some View {
        ZStack {
            background
            VStack(spacing: 48) {
                logo
                Text("Best Tile: \(logic.bestTile)")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.85))

                VStack(spacing: 24) {
                    Button(action: { startNewGame() }) {
                        Text("Start New Game")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .padding(.horizontal, 32)
                            .padding(.vertical, 16)
                            .frame(maxWidth: 640)
                            .background(Color.cyan.opacity(0.25))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: .cyan.opacity(0.7), radius: 12, x: 0, y: 0)
                    }
                    .focusable(true)
                    .focused($focused, equals: .start)
                    .scaleEffect(focused == .start ? 1.08 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.7), value: focused == .start)

                    Button(action: { goHowTo = true }) {
                        Text("How to Play")
                            .font(.system(size: 32, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 28)
                            .padding(.vertical, 14)
                            .frame(maxWidth: 560)
                            .background(Color.purple.opacity(0.25))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: .purple.opacity(0.6), radius: 10, x: 0, y: 0)
                    }
                    .focusable(true)
                    .focused($focused, equals: .howto)
                    .scaleEffect(focused == .howto ? 1.06 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.75), value: focused == .howto)

                    Button(action: { goSettings = true }) {
                        Text("Settings")
                            .font(.system(size: 28, weight: .medium, design: .rounded))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .frame(maxWidth: 480)
                            .background(Color.green.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .shadow(color: .green.opacity(0.5), radius: 8, x: 0, y: 0)
                    }
                    .focusable(true)
                    .focused($focused, equals: .settings)
                    .scaleEffect(focused == .settings ? 1.05 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: focused == .settings)
                }
            }
            .padding()
        }
        .navigationBarHidden(true)
        .onAppear { focused = .start }
        .defaultFocus($focused, .start)
        .background(
            NavigationLink(destination: GameScreen(logic: logic), isActive: $goGame) { EmptyView() }
                .hidden()
        )
        .background(
            NavigationLink(destination: HowToPlayView(), isActive: $goHowTo) { EmptyView() }
                .hidden()
        )
        .background(
            NavigationLink(destination: SettingsView(logic: logic), isActive: $goSettings) { EmptyView() }
                .hidden()
        )
    }

    private var background: some View {
        RadialGradient(colors: [Color.black, Color.blue.opacity(0.3), Color.black], center: .center, startRadius: 10, endRadius: 900)
            .ignoresSafeArea()
    }

    private var logo: some View {
        Text("NEON SLIDE")
            .font(.system(size: 88, weight: .heavy, design: .rounded))
            .foregroundStyle(
                LinearGradient(colors: [.cyan, .blue, .purple], startPoint: .leading, endPoint: .trailing)
            )
            .shadow(color: .cyan.opacity(0.8), radius: 18, x: 0, y: 0)
            .shadow(color: .purple.opacity(0.6), radius: 24, x: 0, y: 0)
    }

    private func startNewGame() {
        logic.newGame()
        goGame = true
    }
}
