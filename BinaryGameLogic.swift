import Foundation
import Combine
import SwiftUI

final class BinaryGameLogic: ObservableObject {
    @Published var bitCount: Int
    @Published var target: Int = 0
    @Published var selectedIndices: Set<Int> = [] // indices 0..bitCount-1 (0 = MSB in UI)

    init(bitCount: Int = 6) {
        self.bitCount = bitCount
        newRound()
    }

    func newRound() {
        // Assign to trigger @Published and notify observers
        objectWillChange.send()
        selectedIndices = []
        let maxValue = (1 << bitCount) - 1
        target = Int.random(in: 0...maxValue)
    }

    func retry() {
        // Assign to trigger @Published and notify observers
        objectWillChange.send()
        selectedIndices = []
    }

    func toggle(index: Int) {
        // Explicitly notify and assign a new Set to ensure Combine publishes
        objectWillChange.send()
        var next = selectedIndices
        if next.contains(index) {
            next.remove(index)
        } else {
            next.insert(index)
        }
        selectedIndices = next
    }

    func bitValue(for index: Int) -> Int {
        // index 0 is MSB in UI, so power is (bitCount-1-index)
        return 1 << (bitCount - 1 - index)
    }

    var currentValue: Int {
        selectedIndices.reduce(0) { partial, idx in
            partial + bitValue(for: idx)
        }
    }

    var isWin: Bool { currentValue == target }

    var targetBinary: String {
        String(target, radix: 2).leftPadZeros(to: bitCount)
    }

    var currentBinary: String {
        String(currentValue, radix: 2).leftPadZeros(to: bitCount)
    }
}

private extension String {
    func leftPadZeros(to width: Int) -> String {
        if count >= width { return self }
        return String(repeating: "0", count: width - count) + self
    }
}
