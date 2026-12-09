import SwiftUI
import AppKit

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
    ///
    /// It also sets the hierarchical secondary style to `.foundrySecondary`, so system views that draw
    /// secondary text (empty-state descriptions) meet the 4.5:1 text target in light mode (DESIGN.md §11).
    func foundryIdentity(_ identity: FoundryIdentity) -> some View {
        environment(\.foundryIdentity, identity)
            .foregroundStyle(.primary, .foundrySecondary)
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
                        .foregroundStyle(.foundrySecondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
        }
    }
}

/// Secondary text that meets the studio's 4.5:1 target (DESIGN.md §5, §11) as it is actually drawn. On macOS 27
/// the system secondary style renders #929292 in light mode: 3.1:1 on white. This keeps the system style where
/// it already passes (dark mode 6.1:1, selected rows, which macOS draws in white) and otherwise uses #545459
/// (7.5:1 on white, 6.4:1 on the window grey). The colour sits well above 4.5:1 because caption-size text on a
/// 1x display anti-aliases lighter: #6B6B70 measured 3.6:1 there, #545459 is chosen so it clears 4.5:1.
/// Increase Contrast uses #3D3D42.
public struct FoundrySecondaryStyle: ShapeStyle {
    public init() {}
    public func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
        guard let grey = Self.grey(colorScheme: environment.colorScheme,
                                   contrast: environment.colorSchemeContrast,
                                   prominence: environment.backgroundProminence) else {
            return AnyShapeStyle(HierarchicalShapeStyle.secondary)
        }
        return AnyShapeStyle(Color(.sRGB, red: grey, green: grey, blue: grey + 0.02))
    }

    /// The sRGB grey level to draw with, or nil where the system secondary style already passes.
    static func grey(colorScheme: ColorScheme, contrast: ColorSchemeContrast,
                     prominence: BackgroundProminence) -> Double? {
        if colorScheme == .dark || prominence == .increased { return nil }
        return contrast == .increased ? 0.24 : 0.33
    }
}

public extension FoundrySecondaryStyle {
    /// The same colour for AppKit and `AttributedString` text, where a `ShapeStyle` cannot be used. It
    /// follows the appearance it is drawn in; selected-row prominence is not available here, so use it
    /// only for text that is never drawn on a selection.
    static let nsColor = NSColor(name: "FoundrySecondary") { appearance in
        let increase = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
        guard let grey = grey(for: appearance, increaseContrast: increase) else { return .secondaryLabelColor }
        return NSColor(srgbRed: grey, green: grey, blue: grey + 0.02, alpha: 1)
    }

    /// The grey for an AppKit appearance, or nil where the system secondary colour already passes.
    /// Increase Contrast is a system setting, not an appearance name, so the caller passes it in.
    static func grey(for appearance: NSAppearance, increaseContrast: Bool) -> Double? {
        let dark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        return grey(colorScheme: dark ? .dark : .light, contrast: increaseContrast ? .increased : .standard,
                    prominence: .standard)
    }
}

public extension ShapeStyle where Self == FoundrySecondaryStyle {
    /// Use instead of `.secondary` for text a person needs to read.
    static var foundrySecondary: FoundrySecondaryStyle { FoundrySecondaryStyle() }
}
