import Foundation
import Combine
import CoreMotion

@MainActor
final class ShakeDetector: ObservableObject {
    nonisolated let objectWillChange = ObservableObjectPublisher()
    
    private let motionManager = CMMotionManager()
    private var onShake: (@MainActor () -> Void)?

    private let accelerationThreshold: Double = 2.0
    private let requiredJolts: Int = 2
    private let joltWindowSeconds: Double = 0.8

    private var recentJolts: [Date] = []
    private var lastShakeTime: Date = .distantPast
    private let cooldownSeconds: Double = 1.5

    @Published var isActive = false

    func startMonitoring(onShake: @escaping @MainActor () -> Void) {
        self.onShake = onShake

        guard motionManager.isAccelerometerAvailable else {
            print("ShakeDetector: Accelerometer not available (Simulator?)")
            return
        }

        motionManager.accelerometerUpdateInterval = 1.0 / 50.0

        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, error in
            guard let self, let data, error == nil else { return }
            MainActor.assumeIsolated {
                self.isActive = true
                self.processAcceleration(data.acceleration)
            }
        }
    }

    func stopMonitoring() {
        motionManager.stopAccelerometerUpdates()
        isActive = false
    }

    private func processAcceleration(_ acceleration: CMAcceleration) {
        let magnitude = sqrt(
            acceleration.x * acceleration.x +
            acceleration.y * acceleration.y +
            acceleration.z * acceleration.z
        ) - 1.0

        guard magnitude > accelerationThreshold else { return }

        let now = Date()
        guard now.timeIntervalSince(lastShakeTime) > cooldownSeconds else { return }

        recentJolts.append(now)
        recentJolts.removeAll { now.timeIntervalSince($0) > joltWindowSeconds }

        if recentJolts.count >= requiredJolts {
            recentJolts.removeAll()
            lastShakeTime = now
            onShake?()
        }
    }

    deinit {
        motionManager.stopAccelerometerUpdates()
    }
}
