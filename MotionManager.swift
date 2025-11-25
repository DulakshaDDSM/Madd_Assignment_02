import Foundation
#if os(tvOS)
import GameController
#else
import CoreMotion
#endif

final class MotionManager {
    private let gameLogic: GameLogic
    private let threshold: Double = 0.5
    private let cooldownInterval: TimeInterval = 0.5
    private var isCoolingDown = false

    #if os(tvOS)
    private var connectObserver: NSObjectProtocol?
    private var disconnectObserver: NSObjectProtocol?
    #else
    private let motionManager = CMMotionManager()
    #endif

    init(gameLogic: GameLogic) {
        self.gameLogic = gameLogic
        start()
    }

    deinit {
        stop()
    }

    func start() {
        #if os(tvOS)
        connectObserver = NotificationCenter.default.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { [weak self] _ in
            self?.setupControllers()
        }
        disconnectObserver = NotificationCenter.default.addObserver(forName: .GCControllerDidDisconnect, object: nil, queue: .main) { [weak self] _ in
            self?.setupControllers()
        }
        setupControllers()
        #else
        guard motionManager.isAccelerometerAvailable else { return }
        motionManager.accelerometerUpdateInterval = 1.0 / 60.0
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let accel = data?.acceleration else { return }
            self.handleTilt(x: accel.x, y: accel.y)
        }
        #endif
    }

    func stop() {
        #if os(tvOS)
        if let connectObserver { NotificationCenter.default.removeObserver(connectObserver) }
        if let disconnectObserver { NotificationCenter.default.removeObserver(disconnectObserver) }
        for controller in GCController.controllers() {
            controller.motion?.valueChangedHandler = nil
        }
        #else
        motionManager.stopAccelerometerUpdates()
        #endif
    }

    #if os(tvOS)
    private func setupControllers() {
        for controller in GCController.controllers() {
            guard let motion = controller.motion else { continue }
            motion.valueChangedHandler = { [weak self] motion in
                guard let self else { return }
                let x = motion.gravity.x
                let y = motion.gravity.y
                self.handleTilt(x: x, y: y)
            }
        }
    }
    #endif

    private func handleTilt(x: Double, y: Double) {
        if isCoolingDown { return }
        let absX = abs(x)
        let absY = abs(y)
        guard absX > threshold || absY > threshold else { return }

        let direction: Direction
        if absX >= absY {
            direction = x > 0 ? .right : .left
        } else {
            direction = y > 0 ? .down : .up
        }

        isCoolingDown = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let moved = self.gameLogic.move(direction: direction)
            if moved { self.gameLogic.spawnTile() }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + cooldownInterval) { [weak self] in
            self?.isCoolingDown = false
        }
    }
}
