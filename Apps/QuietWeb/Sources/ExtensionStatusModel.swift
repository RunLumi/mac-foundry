import Foundation
import SafariServices

/// Talks to Safari about one content blocker. Completion handlers may run on any queue.
protocol ContentBlockerClient: Sendable {
    func state(of identifier: String, completion: @escaping @Sendable (_ enabled: Bool?, _ message: String?) -> Void)
    func reload(_ identifier: String, completion: @escaping @Sendable (_ message: String?) -> Void)
}

struct SafariContentBlockerClient: ContentBlockerClient {
    func state(of identifier: String, completion: @escaping @Sendable (Bool?, String?) -> Void) {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: identifier) { state, error in
            completion(state?.isEnabled, error?.localizedDescription)
        }
    }
    func reload(_ identifier: String, completion: @escaping @Sendable (String?) -> Void) {
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: identifier) { error in
            completion(error?.localizedDescription)
        }
    }
}

@MainActor @Observable final class ExtensionStatusModel {
    static let youTubeIdentifier = "com.runlumi.quietweb.blocker"
    var enabled: Bool?
    var status = "Check Safari extension status."
    var busy = false
    var identifier = ExtensionStatusModel.youTubeIdentifier
    @ObservationIgnored private let client: ContentBlockerClient

    init(client: ContentBlockerClient = SafariContentBlockerClient()) { self.client = client }

    var isYouTube: Bool { identifier == Self.youTubeIdentifier }

    /// What the selected pack's built-in rules target, as shown in the window.
    var targets: [(title: String, symbol: String)] {
        isYouTube ? [("Home recommendations", "rectangle.grid.2x2"),
                     ("Shorts shelves and navigation link", "rectangle.portrait"),
                     ("Related-video panel", "list.bullet")]
                  : [("Instagram Reels and Explore shortcuts", "photo"),
                     ("X Explore and selected trends", "bubble.left"),
                     ("Reddit Popular and All links", "list.bullet")]
    }

    func packChanged() { enabled = nil; check() }

    func check() {
        guard !busy else { return }; busy = true
        client.state(of: identifier) { value, message in
            Task { @MainActor [self] in
                enabled = value; busy = false
                status = message ?? "Safari reported the extension state. This does not verify that page selectors match."
            }
        }
    }

    func reload() {
        guard !busy else { return }; busy = true
        client.reload(identifier) { message in
            Task { @MainActor [self] in
                busy = false
                status = message ?? "Safari accepted the reload request. Refresh the affected page to check the effect."
                if message != nil { enabled = nil }
            }
        }
    }
}
