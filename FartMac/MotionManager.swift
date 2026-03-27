import CoreMotion
import Foundation

class MotionManager: ObservableObject {
    private let motionManager = CMMotionManager()

    @Published var isAvailable = false
    @Published var currentG: Double = 0

    var onSlap: (() -> Void)?
    var threshold: Double = 2.5

    private var lastMagnitude: Double = 1.0
    private var cooldown = false

    func startMonitoring() {
        isAvailable = motionManager.isAccelerometerAvailable
        guard isAvailable else { return }

        motionManager.accelerometerUpdateInterval = 0.02 // 50 Hz
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let data else { return }

            let x = data.acceleration.x
            let y = data.acceleration.y
            let z = data.acceleration.z
            let magnitude = (x * x + y * y + z * z).squareRoot()

            let delta = abs(magnitude - self.lastMagnitude)
            self.lastMagnitude = magnitude
            self.currentG = delta

            if delta > self.threshold && !self.cooldown {
                self.cooldown = true
                self.onSlap?()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.cooldown = false
                }
            }
        }
    }

    func stopMonitoring() {
        motionManager.stopAccelerometerUpdates()
    }
}
