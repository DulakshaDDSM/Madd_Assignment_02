import SwiftUI

struct GameBoardView: View {
    @ObservedObject var logic: GameLogic

    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(0..<4, id: \.self) { r in
                    ForEach(0..<4, id: \.self) { c in
                        TileView(value: logic.board[r][c])
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.gray.opacity(0.15))
            )
        }
        .padding()
    }
}

#Preview {
    let logic = GameLogic()
    logic.spawnTile()
    logic.spawnTile()
    return GameBoardView(logic: logic)
}
