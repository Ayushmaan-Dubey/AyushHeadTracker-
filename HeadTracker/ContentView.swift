import SwiftUI

struct ContentView: View {
    @EnvironmentObject var tracker: HeadTracker

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AirPods Head Tracker").font(.title2).bold()
            Text(tracker.status)

            Divider()

            Text(String(format: "Yaw   %7.1f°", tracker.yaw)).monospaced()
            Text(String(format: "Pitch %7.1f°", tracker.pitch)).monospaced()
            Text(String(format: "Roll  %7.1f°", tracker.roll)).monospaced()

            Divider()

            Text("UDP → 127.0.0.1:9000   packets sent: \(tracker.packetsSent)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(minWidth: 340)
        .onAppear { tracker.start() }
    }
}
