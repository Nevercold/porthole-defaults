import Foundation

/// Remembers which app opened links or files before Porthole, so it can be restored.
struct PreviousApps {
    private static let storageKey = "previousApps"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// The bundle ID of the app that opened `item` (e.g. `scheme.sftp`) before Porthole.
    func app(for item: String) -> String? { stored[item] }

    /// Call after a successful change. Porthole itself is never remembered: choosing it twice would lose the app
    /// before it.
    func remember(_ bundleID: String?, for item: String) {
        guard let bundleID, !DefaultApps.isPorthole(bundleID) else { return }
        var apps = stored
        apps[item] = bundleID
        defaults.set(apps, forKey: Self.storageKey)
    }

    func forget(_ item: String) {
        var apps = stored
        apps[item] = nil
        defaults.set(apps, forKey: Self.storageKey)
    }

    private var stored: [String: String] {
        defaults.dictionary(forKey: Self.storageKey) as? [String: String] ?? [:]
    }
}

enum DefaultApps {
    static let portholeID = "eu.nevercold.porthole.app"

    /// Launch Services treats bundle IDs as case-insensitive.
    static func isPorthole(_ bundleID: String?) -> Bool {
        bundleID?.lowercased() == portholeID
    }

    /// The copy of Porthole to use: the one in /Applications (where the App Store installs it), else the first.
    static func preferredCopy(of apps: [URL]) -> URL? {
        apps.first { $0.deletingLastPathComponent().standardizedFileURL.path == "/Applications" } ?? apps.first
    }

    /// Whether the user declined the change in macOS's own question (possibly wrapped in another error).
    static func isCancellation(_ error: any Error) -> Bool {
        if error is CancellationError { return true }
        let error = error as NSError
        return (error.domain == NSCocoaErrorDomain && error.code == NSUserCancelledError)
            || (error.domain == NSOSStatusErrorDomain && error.code == -128) // userCanceledErr
            || error.underlyingErrors.contains(where: isCancellation)
    }
}
