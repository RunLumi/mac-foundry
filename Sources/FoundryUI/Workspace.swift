import SwiftUI

/// The 4-point spacing rhythm from DESIGN.md §5. Use these instead of ad-hoc padding values.
public enum FoundrySpace {
    /// Tight pairing, such as a symbol and its label.
    public static let tight: CGFloat = 4
    /// Related items inside one group.
    public static let related: CGFloat = 8
    /// Separate groups inside one section.
    public static let group: CGFloat = 12
    /// Sections of one workspace.
    public static let section: CGFloat = 16
    /// Workspace margins.
    public static let workspace: CGFloat = 24
    /// Major separation.
    public static let major: CGFloat = 32
}

/// An app's visual fingerprint: one signature symbol and one restrained brand accent (DESIGN.md §3, §5).
///
/// The accent is tuned so white on it measures at least 4.5:1 and the colour itself at least 3:1 against
/// the dark window background, so one value serves both appearances. It is for identity marks and
/// decorative symbols only: never for text, control tint, warnings, errors or success.
public struct FoundryIdentity: Sendable {
    public let symbol: String
    public let accent: Color

    public init(symbol: String, red: Double, green: Double, blue: Double) {
        self.symbol = symbol
        self.accent = Color(.sRGB, red: red, green: green, blue: blue)
    }

    /// Neutral fallback for views shown outside an app that declared its identity.
    public static let neutral = FoundryIdentity(symbol: "square.dashed", red: 0.38, green: 0.40, blue: 0.44)
}

private struct FoundryIdentityKey: EnvironmentKey {
    static let defaultValue = FoundryIdentity.neutral
}

public extension EnvironmentValues {
    var foundryIdentity: FoundryIdentity {
        get { self[FoundryIdentityKey.self] }
        set { self[FoundryIdentityKey.self] = newValue }
    }
}

public extension View {
    /// Declares the app's identity for the FoundryUI components below. Controls keep the user's system
    /// accent (DESIGN.md §5): a brand tint would also colour bordered-button labels, which then fall below
    /// 4.5:1 on the dark window background.
    func foundryIdentity(_ identity: FoundryIdentity) -> some View {
        environment(\.foundryIdentity, identity)
    }

    /// Lays a workspace out from the top-leading corner with the standard margins, so content never floats
    /// in the middle of a large window.
    func foundryWorkspace() -> some View {
        padding(.horizontal, FoundrySpace.workspace)
            .padding(.vertical, FoundrySpace.section + 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

/// The app's signature symbol on its accent: a small, quiet identity mark for the workspace header.
public struct IdentityMark: View {
    @Environment(\.foundryIdentity) private var identity
    private let size: CGFloat
    public init(size: CGFloat = 32) { self.size = size }
    public var body: some View {
        Image(systemName: identity.symbol)
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(identity.accent, in: RoundedRectangle(cornerRadius: size * 0.26, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .strokeBorder(.white.opacity(0.14), lineWidth: 0.5)
            }
            .accessibilityHidden(true)
    }
}

/// Workspace title with the identity mark: 22 pt semibold title, secondary context line (DESIGN.md §5).
/// The title carries the header trait, so VoiceOver can jump to it.
public struct WorkspaceTitle: View {
    private let title: String
    private let subtitle: String?
    public init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }
    public var body: some View {
        HStack(spacing: FoundrySpace.group) {
            IdentityMark()
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title2.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
        }
    }
}
