import SwiftUI

struct GameView: View {
    @StateObject var logic = GameLogic()
    @State private var inputManager: InputManager?
    @FocusState private var focused: Bool
    @State private var scorePulse = false
    @State private var contentAppear = false
    @State private var bgRotate = false

    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 14), count: 4)

    var body: some View {
        ZStack {
            backgroundBase

            dimOverlay

            GeometryReader { (geo: GeometryProxy) in
                content(in: geo)
            }
        }
        .focusable(true)
        .onAppear {
            if logic.grid.flatMap({ $0 }).allSatisfy({ $0 == 0 }) {
                logic.newGame()
            }
            if inputManager == nil {
                inputManager = InputManager(logic: logic)
            }
            focused = true
            contentAppear = true
            withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) {
                bgRotate = true
            }
        }
        .onDisappear {
            inputManager = nil
        }
        .onMoveCommand { direction in
            switch direction {
            case .up:
                if logic.move(direction: .up) { logic.spawnTile() }
            case .down:
                if logic.move(direction: .down) { logic.spawnTile() }
            case .left:
                if logic.move(direction: .left) { logic.spawnTile() }
            case .right:
                if logic.move(direction: .right) { logic.spawnTile() }
            default:
                break
            }
        }
        .onChange(of: logic.score) { _ in
            scorePulse = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { scorePulse = false }
        }
    }
}

// MARK: - Animated Background
private extension GameView {
    var backgroundBase: some View {
        ZStack {
            RadialGradient(colors: [Color.black, Color.blue.opacity(0.3), Color.black], center: .center, startRadius: 10, endRadius: 1000)
                .ignoresSafeArea()
            rotatingNeonAura
        }
    }

    var dimOverlay: some View {
        Color.black
            .opacity(logic.hasWon ? 0.7 : 0)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }

    func content(in geo: GeometryProxy) -> some View {
        let hPad: CGFloat = 24
        let verticalReserve: CGFloat = 240 // header + spacing + potential overlays
        let boardSide = max(280, min(geo.size.width - hPad*2, geo.size.height - verticalReserve))
        let tileSpacing = min(14, boardSide * 0.02)
        let cols: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: tileSpacing), count: 4)

        return VStack(spacing: 24) {
            scoreHeader
                .padding(.horizontal, hPad)

            boardView(boardSide: boardSide, hPad: hPad, cols: cols, tileSpacing: tileSpacing)

            Spacer()
        }
        .padding(.top, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .opacity(contentAppear ? 1 : 0)
        .offset(y: contentAppear ? 0 : 24)
        .animation(.spring(response: 0.7, dampingFraction: 0.8, blendDuration: 0.2), value: contentAppear)
    }

    var rotatingNeonAura: some View {
        GeometryReader { geo in
            let size = max(geo.size.width, geo.size.height) * 1.2
            Circle()
                .fill(
                    AngularGradient(
                        colors: [
                            Color.cyan.opacity(0.18),
                            Color.blue.opacity(0.16),
                            Color.purple.opacity(0.14),
                            Color.cyan.opacity(0.18)
                        ],
                        center: .center
                    )
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(bgRotate ? 360 : 0))
                .blur(radius: 90)
                .blendMode(.screen)
                .opacity(0.3)
                .position(x: geo.size.width/2, y: geo.size.height/2)
        }
        .allowsHitTesting(false)
    }

    var gameOverOverlay: some View {
        VStack(spacing: 16) {
            Text("Game Over")
                .font(.system(size: 56, weight: .heavy, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing))
            Button {
                logic.newGame()
            } label: {
                Text("Try Again")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.pink.opacity(0.25))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .pink.opacity(0.6), radius: 10, x: 0, y: 0)
                    .scaleEffect(focused ? 1.08 : 1.0)
                    .rotation3DEffect(.degrees(focused ? 6 : 0), axis: (x: 1, y: 0, z: 0))
            }
            .focusable(true)
        }
        .padding()
        .background(.ultraThinMaterial.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    var winOverlay: some View {
        VStack(spacing: 16) {
            Text("You Win!")
                .font(.system(size: 56, weight: .heavy, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing))
            Button {
                logic.newGame()
            } label: {
                Text("New Game")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.yellow.opacity(0.25))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .yellow.opacity(0.6), radius: 10, x: 0, y: 0)
                    .scaleEffect(focused ? 1.08 : 1.0)
                    .rotation3DEffect(.degrees(focused ? 6 : 0), axis: (x: 1, y: 0, z: 0))
            }
            .focusable(true)
        }
        .padding()
        .background(.ultraThinMaterial.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    var scoreHeader: some View {
        HStack {
            Text("Score")
                .font(.title2)
                .foregroundColor(.white.opacity(0.8))
            Spacer()
            Text("\(logic.score)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.white)
                .contentTransition(.numericText())
                .scaleEffect(scorePulse ? 1.08 : 1.0)
                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: scorePulse)
        }
    }

    func boardView(boardSide: CGFloat, hPad: CGFloat, cols: [GridItem], tileSpacing: CGFloat) -> some View {
        LazyVGrid(columns: cols, spacing: tileSpacing) {
            ForEach(0..<4, id: \.self) { r in
                ForEach(0..<4, id: \.self) { c in
                    TileView(value: logic.grid[r][c])
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                )
                .shadow(color: .cyan.opacity(0.6), radius: 16, x: 0, y: 0)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .frame(width: boardSide, height: boardSide)
        .padding(.horizontal, hPad)
        .overlay(alignment: .center) {
            if logic.gameOver {
                gameOverOverlay
            } else if logic.hasWon {
                winOverlay
            }
        }
    }
}

