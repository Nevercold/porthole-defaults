import AppKit
import Observation

@MainActor
@Observable
final class DefaultsModel {
    /// The installed copy of Porthole; `nil` when there is none.
    private(set) var porthole: URL?
    private(set) var currentApps: [DefaultItem: URL] = [:]
    /// The item being changed right now.
    private(set) var changing: DefaultItem?
    /// Why the last change failed.
    var errorMessage: String?

    @ObservationIgnored private let previousApps = PreviousApps()

    func refresh() {
        porthole = DefaultApps.preferredCopy(
            of: NSWorkspace.shared.urlsForApplications(withBundleIdentifier: DefaultApps.portholeID)
        )
        for item in DefaultItem.links + DefaultItem.files {
            currentApps[item] = item.currentApp
        }
    }

    func opensInPorthole(_ item: DefaultItem) -> Bool {
        DefaultApps.isPorthole(bundleID(of: currentApps[item]))
    }

    /// The app to go back to, while Porthole is the default and that app is still installed.
    func previousApp(of item: DefaultItem) -> URL? {
        guard opensInPorthole(item) else { return nil }
        return previousApps.app(for: item.id).flatMap { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) }
    }

    func usePorthole(for item: DefaultItem) {
        guard let porthole else { return }
        let before = bundleID(of: item.currentApp)
        change(item, to: porthole) { $0.remember(before, for: item.id) }
    }

    func restorePreviousApp(of item: DefaultItem) {
        guard let app = previousApp(of: item) else { return }
        change(item, to: app) { $0.forget(item.id) }
    }

    /// Changes the default app and runs `onSuccess` only when macOS reports the new app afterwards.
    private func change(_ item: DefaultItem, to app: URL, onSuccess: @escaping (PreviousApps) -> Void) {
        guard changing == nil else { return }
        changing = item
        errorMessage = nil
        Task {
            do {
                try await item.setDefaultApp(app)
                // Launch Services may need a moment until it reports the new app.
                if !isDefault(app, for: item) { try await Task.sleep(for: .seconds(1)) }
                if isDefault(app, for: item) {
                    onSuccess(previousApps)
                } else {
                    errorMessage = String(localized: "macOS didn’t change the app. Please try again.")
                }
            } catch {
                if !DefaultApps.isCancellation(error) { errorMessage = error.localizedDescription }
            }
            refresh()
            changing = nil
        }
    }

    private func isDefault(_ app: URL, for item: DefaultItem) -> Bool {
        guard let wanted = bundleID(of: app), let current = bundleID(of: item.currentApp) else { return false }
        return wanted.caseInsensitiveCompare(current) == .orderedSame
    }

    private func bundleID(of app: URL?) -> String? {
        app.flatMap { Bundle(url: $0)?.bundleIdentifier }
    }
}
