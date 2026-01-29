import Foundation
import CoreMotion
import Combine

/// Tracks device yaw so the wheel selection changes as the user rotates the phone.
final class MotionManager: ObservableObject {
    private let manager = CMMotionManager()
    private var queue = OperationQueue()

    // Yaw angle in radians, relative to reference attitude. Positive clockwise when viewed from above.
    @Published private(set) var yawAngle: Double = 0

    // Internal state for continuous angle unwrapping
    private var lastWrappedYaw: Double?
    private var cumulativeYaw: Double = 0

    func start() async {
        guard manager.isDeviceMotionAvailable else { return }
        // Use reference frame that aligns with gravity and magnetic north when possible.
        manager.deviceMotionUpdateInterval = 1.0 / 60.0
        queue.qualityOfService = .userInteractive

        // Reset reference on start so yaw is relative to current device orientation.
        var reference: CMAttitude?

        // Reset unwrapping state on start
        lastWrappedYaw = nil
        cumulativeYaw = 0

        manager.startDeviceMotionUpdates(using: .xMagneticNorthZVertical, to: queue) { [weak self] motion, error in
            guard let self, let motion else { return }
            if reference == nil { reference = motion.attitude }
            if let ref = reference {
                motion.attitude.multiply(byInverseOf: ref)
            }

            // Wrapped yaw in [-π, π]
            let wrappedYaw = motion.attitude.yaw

            // Initialize or unwrap to a continuous yaw
            if let last = self.lastWrappedYaw {
                var delta = wrappedYaw - last
                // Adjust delta across the discontinuity at ±π
                if delta > .pi {
                    delta -= 2 * .pi
                } else if delta < -.pi {
                    delta += 2 * .pi
                }
                self.cumulativeYaw += delta
            } else {
                // First sample: seed the unwrapping
                self.cumulativeYaw = 0
            }

            self.lastWrappedYaw = wrappedYaw
            let continuousYaw = self.cumulativeYaw

            DispatchQueue.main.async {
                self.yawAngle = continuousYaw
            }
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
    }
}
