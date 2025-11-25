import SwiftUI

struct SettingsView: View {
    @ObservedObject var logic: GameLogic
    @AppStorage("haptics_enabled") private var hapticsEnabled: Bool = true
    @FocusState private var focused: FocusTarget?

    private enum FocusTarget: Hashable { case haptics, reset }

    var body: some View {
        ZStack {
            RadialGradient(colors: [Color.black, Color.green.opacity(0.25), Color.black], center: .center, startRadius: 10, endRadius: 900)
                .ignoresSafeArea()
            VStack(spacing: 36) {
                Text("Settings")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing))
                    .shadow(color: .green.opacity(0.5), radius: 18, x: 0, y: 0)

                HStack {
                    Text("Haptic Feedback")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                    Spacer()
                    Toggle(isOn: $hapticsEnabled) {
                        EmptyView()
                    }
                    .labelsHidden()
                    .focusable(true)
                    .focused($focused, equals: .haptics)
                    .scaleEffect(focused == .haptics ? 1.08 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: focused == .haptics)
                }
                .padding(.horizontal, 40)

                VStack(spacing: 12) {
                    Text("Best Tile: \(logic.bestTile)")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.85))
                    Button(action: { logic.resetBestTile() }) {
                        Text("Reset High Score")
                            .font(.system(size: 28, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.red.opacity(0.25))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .shadow(color: .red.opacity(0.6), radius: 10, x: 0, y: 0)
                    }
                    .focusable(true)
                    .focused($focused, equals: .reset)
                    .scaleEffect(focused == .reset ? 1.06 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.75), value: focused == .reset)
                }

                Spacer()
            }
            .padding(40)
        }
        .onAppear { focused = .haptics }
    }
}
