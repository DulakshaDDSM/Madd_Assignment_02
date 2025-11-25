import Foundation
import Combine

enum Direction {
    case up, down, left, right
}

final class GameLogic: ObservableObject {
    @Published var grid: [[Int]] = Array(repeating: Array(repeating: 0, count: 4), count: 4)
    @Published var score: Int = 0
    @Published var gameOver: Bool = false
    @Published var hasWon: Bool = false

    // Persisted best tile (high score style)
    @Published var bestTile: Int {
        didSet {
            UserDefaults.standard.set(bestTile, forKey: "best_tile_highscore")
        }
    }

    // Convenience alias to satisfy views that reference `board`
    var board: [[Int]] { grid }

    private let size = 4

    init() {
        self.bestTile = UserDefaults.standard.integer(forKey: "best_tile_highscore")
    }

    func resetBestTile() {
        bestTile = 0
    }

    func newGame() {
        score = 0
        gameOver = false
        hasWon = false
        grid = Array(repeating: Array(repeating: 0, count: size), count: size)
        spawnTile()
        spawnTile()
        updateBestTileIfNeeded()
    }

    func spawnTile() {
        var empty: [(Int, Int)] = []
        for r in 0..<size {
            for c in 0..<size {
                if grid[r][c] == 0 { empty.append((r, c)) }
            }
        }
        guard let pos = empty.randomElement() else {
            checkGameOver()
            return
        }
        // Kid-friendly: always spawn 1
        let value = 1
        grid[pos.0][pos.1] = value
        updateBestTileIfNeeded()
        checkGameOver()
    }

    @discardableResult
    func move(direction: Direction) -> Bool {
        let original = grid
        var newGrid = grid

        switch direction {
        case .left:
            for r in 0..<size {
                let (merged, gained) = mergeLineLeft(newGrid[r])
                newGrid[r] = merged
                score += gained
            }
        case .right:
            for r in 0..<size {
                let reversed = Array(newGrid[r].reversed())
                let (merged, gained) = mergeLineLeft(reversed)
                newGrid[r] = Array(merged.reversed())
                score += gained
            }
        case .up:
            for c in 0..<size {
                var col: [Int] = (0..<size).map { newGrid[$0][c] }
                let (merged, gained) = mergeLineLeft(col)
                for r in 0..<size { newGrid[r][c] = merged[r] }
                score += gained
            }
        case .down:
            for c in 0..<size {
                var col: [Int] = (0..<size).map { newGrid[$0][c] }
                let reversed = Array(col.reversed())
                let (merged, gained) = mergeLineLeft(reversed)
                let back = Array(merged.reversed())
                for r in 0..<size { newGrid[r][c] = back[r] }
                score += gained
            }
        }

        if newGrid != original {
            grid = newGrid
            updateBestTileIfNeeded()
            return true
        }
        return false
    }

    private func mergeLineLeft(_ line: [Int]) -> ([Int], Int) {
        var nonZero = line.filter { $0 != 0 }
        var merged: [Int] = []
        var gained = 0
        var i = 0
        while i < nonZero.count {
            if i + 1 < nonZero.count && nonZero[i] == nonZero[i + 1] {
                // Kid-friendly merge: equal tiles increment by 1 (1+1->2, 2+2->3, ...)
                let val = nonZero[i] + 1
                merged.append(val)
                gained += val
                i += 2
            } else {
                merged.append(nonZero[i])
                i += 1
            }
        }
        while merged.count < size { merged.append(0) }
        return (merged, gained)
    }

    private func updateBestTileIfNeeded() {
        let currentMax = grid.flatMap { $0 }.max() ?? 0
        if currentMax > bestTile {
            bestTile = currentMax
        }
        // Check for win condition (reaching tile value 11)
        if currentMax >= 11 && !hasWon {
            hasWon = true
        }
    }

    func checkGameOver() {
        // If any empty cell exists, not over
        for r in 0..<size {
            for c in 0..<size {
                if grid[r][c] == 0 {
                    gameOver = false
                    return
                }
            }
        }
        // If any merge is possible horizontally or vertically, not over
        for r in 0..<size {
            for c in 0..<size {
                let v = grid[r][c]
                if r + 1 < size && grid[r + 1][c] == v { gameOver = false; return }
                if c + 1 < size && grid[r][c + 1] == v { gameOver = false; return }
            }
        }
        gameOver = true
    }
}
