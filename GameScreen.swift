import SwiftUI

struct GameScreen: View {
    @ObservedObject var logic: GameLogic
    @State private var motionManager: MotionManager?

    var body: some View {
        ZStack {
            RadialGradient(colors: [Color.black, Color.blue.opacity(0.25), Color.black], center: .center, startRadius: 10, endRadius: 900)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                HStack {
                    Text("Score")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("\(currentScore)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .foregroundColor(.white)
                }
                .padding(.horizontal)

                GameBoardView(logic: logic)
            }
            .padding()
        }
        .onAppear {
            if motionManager == nil {
                motionManager = MotionManager(gameLogic: logic)
            }
        }
        .onDisappear {
            motionManager?.stop()
            motionManager = nil
        }
    }

    private var currentScore: Int {
        // Score heuristic: sum of all tile values (simple). You can replace with real scoring later.
        logic.board.flatMap { $0 }.reduce(0, +)
    }
}
