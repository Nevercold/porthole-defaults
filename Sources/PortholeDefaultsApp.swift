import AppKit
import SwiftUI

/// Makes Porthole the default app for links and text files, and restores the previous app. A separate app, because
/// the App Sandbox doesn't let apps from the App Store change default apps.
@main
struct PortholeDefaultsApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        Window(Text(verbatim: "Porthole Defaults"), id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .help) {}
        }
    }
}

private final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
