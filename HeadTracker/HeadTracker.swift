import Foundation
import CoreMotion
import Network
import Combine

/// Reads AirPods head rotation and sends it to Unity over UDP.
/// Each packet is plain text: "x,y,z,w" (a quaternion), sent to 127.0.0.1:9000.
@MainActor
final class HeadTracker: NSObject, ObservableObject, CMHeadphoneMotionManagerDelegate {
    @Published var status = "Starting…"
    @Published var yaw = 0.0
    @Published var pitch = 0.0
    @Published var roll = 0.0
    @Published var packetsSent = 0

    private let manager = CMHeadphoneMotionManager()
    private let udp = NWConnection(host: "127.0.0.1", port: 9000, using: .udp)
    private var lastPrint = Date.distantPast

    func start() {
        udp.start(queue: .main)
        manager.delegate = self

        // Fails if the Mac or headphones don't support head tracking.
        guard manager.isDeviceMotionAvailable else {
            setStatus("Headphone motion not available on this Mac")
            return
        }
        print("Motion authorization status: \(CMHeadphoneMotionManager.authorizationStatus().rawValue)")
        print("  (0 = not asked yet, 1 = restricted, 2 = denied, 3 = allowed)")

        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            guard let self else { return }
            if let error {
                self.setStatus("Error: \(error.localizedDescription)")
                return
            }
            guard let motion else { return }
            self.handle(motion)
        }
        setStatus("Waiting for AirPods… put them in your ears")
    }

    private func handle(_ motion: CMDeviceMotion) {
        let q = motion.attitude.quaternion

        // Send x,y,z,w to Unity. Nothing needs to be listening for this to work.
        let text = "\(q.x),\(q.y),\(q.z),\(q.w)"
        udp.send(content: text.data(using: .utf8), completion: .idempotent)
        packetsSent += 1

        // Human-readable angles for the window and console.
        yaw = motion.attitude.yaw * 180 / .pi
        pitch = motion.attitude.pitch * 180 / .pi
        roll = motion.attitude.roll * 180 / .pi

        // Print about 4 times a second so the console stays readable.
        if Date().timeIntervalSince(lastPrint) > 0.25 {
            lastPrint = Date()
            print(String(format: "yaw %7.1f°  pitch %7.1f°  roll %7.1f°   quat %@",
                         yaw, pitch, roll, text))
        }
    }

    private func setStatus(_ s: String) {
        status = s
        print(s)
    }

    // Called when AirPods go in or out of your ears.
    nonisolated func headphoneMotionManagerDidConnect(_ manager: CMHeadphoneMotionManager) {
        Task { @MainActor in self.setStatus("AirPods connected — turn your head") }
    }

    nonisolated func headphoneMotionManagerDidDisconnect(_ manager: CMHeadphoneMotionManager) {
        Task { @MainActor in self.setStatus("AirPods disconnected") }
    }
}
