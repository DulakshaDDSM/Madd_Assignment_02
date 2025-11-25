import SwiftUI
private enum ControlFocus: Hashable { case retry, new }

struct BinaryGameView: View {
    @StateObject private var logic = BinaryGameLogic(bitCount: 6)
    @FocusState private var focusedIndex: Int?
    @FocusState private var focusedControl: ControlFocus?
    @FocusState private var playAgainFocused: Bool
    @State private var contentAppear = false
    @State private var bgRotate = false
    @State private var valuePulse = false
    @State private var targetPulse = false
    @State private var retryPressed = false
    @State private var newNumberPressed = false
    @State private var playAgainPressed = false

    var body: some View {
        ZStack {
            RadialGradient(colors: [Color.black, Color.blue.opacity(0.35), Color.black], center: .center, startRadius: 10, endRadius: 1000)
                .ignoresSafeArea()
                .overlay(rotatingNeonAura)

            VStack(spacing: 24) {
                header
                valuesPanel
                bitRow
                    .focusSection()
                controls
                    .focusSection()
                Spacer()
            }
            .disabled(logic.isWin)
            .padding(.top, 40)
            .padding(.horizontal, 32)
            .opacity(contentAppear ? 1 : 0)
            .offset(y: contentAppear ? 0 : 24)
            .animation(.spring(response: 0.7, dampingFraction: 0.85), value: contentAppear)
            
            // Dimmed background overlay when win screen appears
            if logic.isWin {
                Color.black.opacity(0.75)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.3), value: logic.isWin)
            }
            
            // Win overlay on top
            winOverlay
                .animation(.spring(response: 0.5, dampingFraction: 0.75), value: logic.isWin)
        }
        .onAppear {
            contentAppear = true
            withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) { bgRotate = true }
            focusedIndex = 0
            // Ensure target is set to a random number on first appear
            if logic.target == 0 && logic.selectedIndices.isEmpty {
                logic.newRound()
            }
        }
        .defaultFocus($focusedIndex, 0)
        .onMoveCommand { direction in
            switch direction {
            case .down:
                if focusedIndex != nil {
                    focusedIndex = nil
                    focusedControl = .retry
                }
            case .up:
                if focusedControl != nil {
                    focusedControl = nil
                    focusedIndex = 0
                }
            case .left:
                if focusedControl == .new {
                    focusedControl = .retry
                } else if let idx = focusedIndex, idx > 0 {
                    focusedIndex = idx - 1
                }
            case .right:
                if focusedControl == .retry {
                    focusedControl = .new
                } else if let idx = focusedIndex, idx < logic.bitCount - 1 {
                    focusedIndex = idx + 1
                }
            default:
                break
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("Match the Number")
                .font(.system(size: 48, weight: .heavy, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                .shadow(color: .cyan.opacity(0.8), radius: 18)
            Text("Toggle the tiles to make the decimal match.")
                .font(.title3.weight(.semibold))
                .foregroundColor(.white.opacity(0.85))
        }
    }

    private var valuesPanel: some View {
        HStack(spacing: 24) {
            valueCard(title: "Target", dec: logic.target, bin: logic.targetBinary, gradient: [.pink, .purple])
                .scaleEffect(targetPulse ? 1.05 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: targetPulse)
                .onChange(of: logic.target) { _ in
                    targetPulse = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { targetPulse = false }
                }
            valueCard(title: "Your Value", dec: logic.currentValue, bin: logic.currentBinary, gradient: [.cyan, .blue])
                .scaleEffect(valuePulse ? 1.05 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: valuePulse)
                .onChange(of: logic.currentValue) { _ in
                    valuePulse = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { valuePulse = false }
                }
        }
    }

    private func valueCard(title: String, dec: Int, bin: String?, gradient: [Color]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            Text("\(dec)")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .monospacedDigit()
                .contentTransition(.numericText(countsDown: false))
                .animation(.smooth(duration: 0.4), value: dec)
            if let bin = bin {
                Text(bin)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: gradient, startPoint: .leading, endPoint: .trailing))
                    .monospaced()
                    .contentTransition(.identity)
                    .animation(.easeInOut(duration: 0.3), value: bin)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.06))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: gradient.last?.opacity(0.5) ?? .blue.opacity(0.5), radius: 12)
    }

    private var bitRow: some View {
        GeometryReader { geo in
            let totalSpacing: CGFloat = CGFloat((logic.bitCount - 1)) * 12
            let tileWidth = max(90, (geo.size.width - totalSpacing) / CGFloat(logic.bitCount))
            HStack(spacing: 12) {
                ForEach(0..<logic.bitCount, id: \.self) { idx in
                    let value = logic.bitValue(for: idx)
                    bitTile(index: idx, value: value, width: tileWidth)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(height: 110)
    }

    private func bitTile(index: Int, value: Int, width: CGFloat) -> some View {
        let isOn = logic.selectedIndices.contains(index)
        let isFocused = focusedIndex == index
        return Button(action: { logic.toggle(index: index) }) {
            VStack(spacing: 6) {
                Text("\(value)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("2^\(logic.bitCount - 1 - index)")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.75))
            }
            .frame(width: width, height: 100)
            .background(isOn ? Color.cyan.opacity(0.28) : Color.white.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: isFocused ? [.yellow, .orange] : (isOn ? [.cyan, .blue] : [.gray.opacity(0.6), .gray.opacity(0.4)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isFocused ? 3 : 2
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: isFocused ? Color.yellow.opacity(0.8) : (isOn ? Color.cyan : Color.black).opacity(0.6), radius: isFocused ? 16 : (isOn ? 12 : 6))
            .scaleEffect(isOn ? 1.06 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isOn)
            .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isFocused)
        }
        .buttonStyle(.plain)
        .focusable(true)
        .focused($focusedIndex, equals: index)
        .focusEffectDisabled()
        .highPriorityGesture(TapGesture().onEnded { logic.toggle(index: index) })
        .onPlayPauseCommand { logic.toggle(index: index) }
        .onKeyPress(.return) {
            logic.toggle(index: index)
            return .handled
        }
        .onKeyPress(.space) {
            logic.toggle(index: index)
            return .handled
        }
    }

    private var controls: some View {
        HStack(spacing: 16) {
            controlLabel(title: "Retry", colors: [.orange, .pink], isFocused: focusedControl == .retry)
                .scaleEffect(retryPressed ? 0.92 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.6), value: retryPressed)
                .focusable(true)
                .focused($focusedControl, equals: .retry)
                .onTapGesture {
                    retryPressed = true
                    logic.retry()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { retryPressed = false }
                }
                .onKeyPress(.return) {
                    retryPressed = true
                    logic.retry()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { retryPressed = false }
                    return .handled
                }
                .onKeyPress(.space) {
                    retryPressed = true
                    logic.retry()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { retryPressed = false }
                    return .handled
                }

            controlLabel(title: "New Number", colors: [.green, .mint], isFocused: focusedControl == .new)
                .scaleEffect(newNumberPressed ? 0.92 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.6), value: newNumberPressed)
                .focusable(true)
                .focused($focusedControl, equals: .new)
                .onTapGesture {
                    newNumberPressed = true
                    logic.newRound()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { newNumberPressed = false }
                }
                .onKeyPress(.return) {
                    newNumberPressed = true
                    logic.newRound()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { newNumberPressed = false }
                    return .handled
                }
                .onKeyPress(.space) {
                    newNumberPressed = true
                    logic.newRound()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { newNumberPressed = false }
                    return .handled
                }
        }
        .padding(.top, 4)
    }

    private func controlLabel(title: String, colors: [Color], isFocused: Bool = false) -> some View {
        Text(title)
            .font(.system(size: 24, weight: .semibold, design: .rounded))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: isFocused ? [.yellow, .orange] : colors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isFocused ? 3 : 2
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: isFocused ? Color.yellow.opacity(0.8) : (colors.last?.opacity(0.6) ?? .blue.opacity(0.6)), radius: isFocused ? 14 : 10)
            .scaleEffect(isFocused ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isFocused)
            .contentShape(Rectangle())
    }

    private var winOverlay: some View {
        Group {
            if logic.isWin {
                VStack(spacing: 24) {
                    Text("You Win!")
                        .font(.system(size: 56, weight: .heavy, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing))
                        .shadow(color: .pink.opacity(0.8), radius: 20)
                    Text("Target matched: \(logic.target)")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                    
                    controlLabel(title: "Play Again", colors: [.pink, .purple], isFocused: playAgainFocused)
                        .scaleEffect(playAgainPressed ? 0.92 : 1.0)
                        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: playAgainPressed)
                        .focusable(true)
                        .focused($playAgainFocused)
                        .onTapGesture {
                            playAgainPressed = true
                            logic.newRound()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { playAgainPressed = false }
                        }
                        .onKeyPress(.return) {
                            playAgainPressed = true
                            logic.newRound()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { playAgainPressed = false }
                            return .handled
                        }
                        .onKeyPress(.space) {
                            playAgainPressed = true
                            logic.newRound()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { playAgainPressed = false }
                            return .handled
                        }
                        .onAppear {
                            playAgainFocused = true
                        }
                }
                .padding(32)
                .background(.ultraThinMaterial.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: .purple.opacity(0.6), radius: 30)
                .transition(.scale(scale: 0.8).combined(with: .opacity))
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        playAgainFocused = true
                    }
                }
            }
        }
    }
}

private extension BinaryGameView {
    var rotatingNeonAura: some View {
        GeometryReader { geo in
            let size = max(geo.size.width, geo.size.height) * 1.2
            Circle()
                .fill(
                    AngularGradient(colors: [
                        Color.cyan.opacity(0.18),
                        Color.blue.opacity(0.16),
                        Color.purple.opacity(0.14),
                        Color.cyan.opacity(0.18)
                    ], center: .center)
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
}
