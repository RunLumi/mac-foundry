import SwiftUI

/// One bundled Safari content-blocker pack and the copy that explains it.
enum RulePack: String, CaseIterable, Identifiable, Sendable {
    case youtube = "com.runlumi.quietweb.blocker"
    case social = "com.runlumi.quietweb.socialblocker"

    var id: String { rawValue }
    var identifier: String { rawValue }

    var title: String {
        switch self {
        case .youtube: String(localized: "YouTube")
        case .social: String(localized: "Social shortcuts")
        }
    }

    /// The extension name Safari shows in Settings → Extensions. It comes from the extension Info.plist
    /// and is not localized.
    var extensionName: String {
        switch self {
        case .youtube: "QuietWeb Blocker"
        case .social: "QuietWeb Social Focus"
        }
    }

    var instructions: String {
        String(
            format: String(localized: "Open Safari → Settings → Extensions, then enable %@. Return here to check its state."),
            extensionName)
    }

    var shortcut: KeyEquivalent {
        switch self {
        case .youtube: "1"
        case .social: "2"
        }
    }

    var targets: [RuleTarget] {
        switch self {
        case .youtube:
            [
                RuleTarget(id: "home", systemImage: "rectangle.grid.2x2",
                           title: String(localized: "Home recommendations")),
                RuleTarget(id: "shorts", systemImage: "rectangle.portrait",
                           title: String(localized: "Shorts shelves and navigation link")),
                RuleTarget(id: "related", systemImage: "list.bullet",
                           title: String(localized: "Related-video panel")),
            ]
        case .social:
            [
                RuleTarget(id: "instagram", systemImage: "photo",
                           title: String(localized: "Instagram Reels and Explore shortcuts")),
                RuleTarget(id: "x", systemImage: "bubble.left",
                           title: String(localized: "X Explore and selected trends")),
                RuleTarget(id: "reddit", systemImage: "list.bullet",
                           title: String(localized: "Reddit Popular and All links")),
            ]
        }
    }
}

struct RuleTarget: Identifiable, Equatable, Sendable {
    let id: String
    let systemImage: String
    let title: String
}

/// Safari's reported extension state, always shown as a symbol and a word.
enum ExtensionReport: Equatable, Sendable {
    case enabled
    case notEnabled
    case unknown

    init(isEnabled: Bool?) {
        if isEnabled == true {
            self = .enabled
        } else if isEnabled == false {
            self = .notEnabled
        } else {
            self = .unknown
        }
    }

    var title: String {
        switch self {
        case .enabled: String(localized: "Enabled in Safari")
        case .notEnabled: String(localized: "Not enabled")
        case .unknown: String(localized: "Status unknown")
        }
    }

    var systemImage: String {
        switch self {
        case .enabled: "checkmark.circle"
        case .notEnabled: "minus.circle"
        case .unknown: "questionmark.circle"
        }
    }
}
