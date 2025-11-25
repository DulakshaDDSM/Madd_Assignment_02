import SwiftUI

struct TileView: View {
    let value: Int
    @State private var pop = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(backgroundColor)
                .shadow(color: glowColor.opacity(value == 0 ? 0 : 0.7), radius: value == 0 ? 0 : 16, x: 0, y: 0)
            if value > 0 {
                Text("\(value)")
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                    .foregroundColor(foregroundColor)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .padding(4)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .scaleEffect(pop ? 1.08 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: pop)
        .onChange(of: value) { newValue in
            guard newValue > 0 else { return }
            pop = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                pop = false
            }
        }
        .onAppear {
            if value > 0 {
                pop = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    pop = false
                }
            }
        }
    }

    private var backgroundColor: Color {
        guard value != 0 else { return Color.white.opacity(0.05) }
        switch value {
        case 1: return Color.blue.opacity(0.6)
        case 2: return Color.cyan.opacity(0.7)
        case 3: return Color.green.opacity(0.75)
        case 4: return Color.yellow.opacity(0.75)
        case 5: return Color.orange.opacity(0.8)
        case 6: return Color.pink.opacity(0.8)
        case 7: return Color.purple.opacity(0.8)
        case 8: return Color.indigo.opacity(0.9)
        case 9: return Color.mint.opacity(0.9)
        case 10: return Color.white.opacity(0.95)
        default: return Color.white.opacity(0.9)
        }
    }

    private var foregroundColor: Color {
        value <= 7 ? .white : .black
    }

    private var glowColor: Color {
        switch value {
        case 0: return .gray
        case 1: return .blue
        case 2: return .cyan
        case 3: return .green
        case 4: return .yellow
        case 5: return .orange
        case 6: return .pink
        case 7: return .purple
        case 8: return .indigo
        case 9: return .mint
        default: return .white
        }
    }
}
