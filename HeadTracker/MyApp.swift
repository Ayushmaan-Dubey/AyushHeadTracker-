import SwiftUI

@main
struct HeadTrackerApp: App {
    @StateObject private var tracker = HeadTracker()

    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(tracker)
        }
    }
}
