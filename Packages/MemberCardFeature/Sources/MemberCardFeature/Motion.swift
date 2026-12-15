import CoreMotion
import QuartzCore

public struct MotionState: Equatable, Sendable {
    public var pitch: Double
    public var roll: Double
    public var pressing: Bool
    public var flare: Double

    public static let rest = MotionState(pitch: 0, roll: 0, pressing: false, flare: 0)
}

public enum TiltMath {
    public static let limit = 0.35

    public static func clamp(_ value: Double) -> Double {
        min(limit, max(-limit, value))
    }

    public static func drag(translation: CGSize) -> (pitch: Double, roll: Double) {
        let roll = clamp(Double(translation.width) / 460)
        let pitch = clamp(Double(-translation.height) / 460)
        return (pitch, roll)
    }
}

struct TiltSpring {
    var value = 0.0
    var velocity = 0.0

    mutating func step(toward target: Double, response: Double, damping: Double, dt: Double) {
        let step = min(max(dt, 0), 1.0 / 20)
        let omega = (2 * Double.pi) / max(response, 0.05)
        let accel = (omega * omega) * (target - value) - (2 * damping * omega) * velocity
        velocity += accel * step
        value += velocity * step
    }
}

@MainActor
final class DisplaySpring: NSObject {
    var onTick: ((Double) -> Void)?
    private var link: CADisplayLink?
    private var lastTimestamp: CFTimeInterval?

    func start() {
        guard link == nil else { return }
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        lastTimestamp = nil
    }

    @objc private func tick(_ link: CADisplayLink) {
        let dt: Double
        if let lastTimestamp {
            dt = link.timestamp - lastTimestamp
        } else {
            dt = 1.0 / 120
        }
        lastTimestamp = link.timestamp
        onTick?(dt)
    }
}

final class CoreMotionTiltSource {
    private let manager = CMMotionManager()
    private var lastShake: TimeInterval = 0

    func start(
        onTilt: @escaping (Double, Double) -> Void,
        onShake: @escaping () -> Void
    ) {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 60.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self, let data else { return }
            onTilt(data.attitude.pitch, data.attitude.roll)
            let accel = data.userAcceleration
            let magnitude = (accel.x * accel.x + accel.y * accel.y + accel.z * accel.z).squareRoot()
            if magnitude > 1.7, data.timestamp - self.lastShake > 0.9 {
                self.lastShake = data.timestamp
                onShake()
            }
        }
    }

    func stop() {
        if manager.isDeviceMotionActive {
            manager.stopDeviceMotionUpdates()
        }
    }
}
