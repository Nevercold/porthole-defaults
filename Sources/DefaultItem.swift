import AppKit
import UniformTypeIdentifiers

/// Something that has a default app: a kind of link or a file type.
enum DefaultItem: Hashable, Identifiable {
    case scheme(String)
    case type(UTType)

    static let links: [DefaultItem] = ["sftp", "ssh", "ftp", "ftps"].map { .scheme($0) }
    /// Text types Porthole's editor opens.
    static let files: [DefaultItem] = [UTType.plainText, .json, .yaml, .xml, .shellScript, .log].map { .type($0) }

    /// Also the key in `PreviousApps`, so keep it stable.
    var id: String {
        switch self {
        case .scheme(let scheme): "scheme.\(scheme)"
        case .type(let type): "type.\(type.identifier)"
        }
    }

    var title: String {
        switch self {
        case .scheme(let scheme): "\(scheme)://"
        case .type(let type): type.localizedDescription ?? type.identifier
        }
    }

    @MainActor var currentApp: URL? {
        switch self {
        case .scheme(let scheme):
            URL(string: "\(scheme)://example.com").flatMap { NSWorkspace.shared.urlForApplication(toOpen: $0) }
        case .type(let type):
            NSWorkspace.shared.urlForApplication(toOpen: type)
        }
    }

    /// Returns once macOS made the change or the user answered its question. Not on the main actor, because the
    /// completion handler is called on another thread.
    nonisolated func setDefaultApp(_ app: URL) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            let done: @Sendable ((any Error)?) -> Void = { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            }
            switch self {
            case .scheme(let scheme):
                NSWorkspace.shared.setDefaultApplication(at: app, toOpenURLsWithScheme: scheme, completion: done)
            case .type(let type):
                NSWorkspace.shared.setDefaultApplication(at: app, toOpen: type, completion: done)
            }
        }
    }
}
