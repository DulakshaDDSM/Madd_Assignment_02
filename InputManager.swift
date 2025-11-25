import Foundation
import GameController

final class InputManager {
    private weak var logic: GameLogic?
    private var connectObserver: NSObjectProtocol?
    private var disconnectObserver: NSObjectProtocol?

    init(logic: GameLogic) {
        self.logic = logic
        start()
    }

    deinit {
        stop()
    }

    func start() {
        // Controller connect/disconnect
        connectObserver = NotificationCenter.default.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { [weak self] _ in
            self?.setupControllers()
        }
        disconnectObserver = NotificationCenter.default.addObserver(forName: .GCControllerDidDisconnect, object: nil, queue: .main) { [weak self] _ in
            self?.setupControllers()
        }
        setupControllers()
    }

    func stop() {
        if let connectObserver { NotificationCenter.default.removeObserver(connectObserver) }
        if let disconnectObserver { NotificationCenter.default.removeObserver(disconnectObserver) }

        for controller in GCController.controllers() {
            controller.microGamepad?.valueChangedHandler = nil
            controller.extendedGamepad?.valueChangedHandler = nil
            controller.motion?.valueChangedHandler = nil
        }
    }

    private func setupControllers() {
        for controller in GCController.controllers() {
            // Micro gamepad (Siri Remote touch surface & swipes)
            if let micro = controller.microGamepad {
                micro.reportsAbsoluteDpadValues = true
                micro.dpad.valueChangedHandler = { [weak self] _, x, y in
                    self?.handleDpad(x: x, y: y)
                }
                micro.buttonA.pressedChangedHandler = { _, _, _ in } // keep active
                micro.buttonMenu.pressedChangedHandler = { _, _, _ in }
            }

            // Extended gamepad (if using a game controller)
            if let extended = controller.extendedGamepad {
                extended.dpad.valueChangedHandler = { [weak self] _, x, y in
                    self?.handleDpad(x: x, y: y)
                }
            }

            // Motion (tilt) if available
            if let motion = controller.motion {
                motion.valueChangedHandler = { [weak self] motion in
                    guard let self else { return }
                    let x = motion.gravity.x
                    let y = motion.gravity.y
                    self.handleTilt(x: x, y: y)
                }
            }
        }
    }

    private func handleDpad(x: Float, y: Float) {
        guard let logic else { return }
        let threshold: Float = 0.6
        var direction: Direction?

        if abs(x) > abs(y) {
            if x > threshold { direction = .right }
            else if x < -threshold { direction = .left }
        } else {
            if y > threshold { direction = .down }
            else if y < -threshold { direction = .up }
        }

        if let dir = direction {
            let moved = logic.move(direction: dir)
            if moved { logic.spawnTile() }
        }
    }

    private var tiltCooldown = false
    private let tiltThreshold: Double = 0.55
    private let tiltCooldownInterval: TimeInterval = 0.35

    private func handleTilt(x: Double, y: Double) {
        guard let logic, !tiltCooldown else { return }
        let ax = abs(x), ay = abs(y)
        guard ax > tiltThreshold || ay > tiltThreshold else { return }

        let direction: Direction
        if ax >= ay {
            direction = x > 0 ? .right : .left
        } else {
            direction = y > 0 ? .down : .up
        }

        tiltCooldown = true
        let moved = logic.move(direction: direction)
        if moved { logic.spawnTile() }
        DispatchQueue.main.asyncAfter(deadline: .now() + tiltCooldownInterval) { [weak self] in
            self?.tiltCooldown = false
        }
    }

}
