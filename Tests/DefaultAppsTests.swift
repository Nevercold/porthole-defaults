import Foundation
import Testing

@Suite("Default apps")
struct DefaultAppsTests {
    @Test func remembersTheAppBeforePorthole() throws {
        let suite = "porthole-defaults-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let previous = PreviousApps(defaults: defaults)

        #expect(previous.app(for: "scheme.sftp") == nil)
        previous.remember("org.videolan.vlc", for: "scheme.sftp")
        previous.remember("com.apple.TextEdit", for: "type.public.json")
        // Neither Porthole nor "no app" replaces what came before.
        previous.remember("eu.nevercold.porthole.app", for: "scheme.sftp")
        previous.remember("EU.Nevercold.Porthole.App", for: "scheme.sftp")
        previous.remember(nil, for: "scheme.sftp")
        #expect(PreviousApps(defaults: defaults).app(for: "scheme.sftp") == "org.videolan.vlc")

        previous.forget("scheme.sftp")
        #expect(previous.app(for: "scheme.sftp") == nil)
        #expect(previous.app(for: "type.public.json") == "com.apple.TextEdit")
    }

    @Test func prefersTheCopyInApplications() {
        let build = URL(fileURLWithPath: "/Users/me/build/Porthole.app")
        let home = URL(fileURLWithPath: "/Users/me/Applications/Porthole.app")
        let store = URL(fileURLWithPath: "/Applications/Porthole.app")
        #expect(DefaultApps.preferredCopy(of: [build, home, store]) == store)
        #expect(DefaultApps.preferredCopy(of: [home, build]) == home)
        #expect(DefaultApps.preferredCopy(of: []) == nil)
    }

    @Test func recognizesADeclinedChange() {
        let declined = NSError(domain: NSOSStatusErrorDomain, code: -128)
        let wrapped = NSError(domain: NSCocoaErrorDomain, code: 256, userInfo: [NSUnderlyingErrorKey: declined])
        #expect(DefaultApps.isCancellation(declined))
        #expect(DefaultApps.isCancellation(wrapped))
        #expect(DefaultApps.isCancellation(NSError(domain: NSCocoaErrorDomain, code: NSUserCancelledError)))
        #expect(DefaultApps.isCancellation(CancellationError()))
        #expect(!DefaultApps.isCancellation(NSError(domain: NSOSStatusErrorDomain, code: -54)))
    }
}
