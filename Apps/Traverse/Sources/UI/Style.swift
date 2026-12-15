import AppKit
import SwiftUI

/// Traverse tokens. One accent, survey-ink teal, for the parcel line and selection. Status colours
/// are semantic and always paired with a symbol and words.
enum TraverseStyle {
    static let accent = Color("Ink")
    static var accentNS: NSColor { NSColor(named: "Ink") ?? .systemTeal }

    @MainActor static var descriptionFont: NSFont {
        let base = NSFont.systemFont(ofSize: 15)
        // New York, the system serif, reads like the deed; falls back to the system font.
        guard let serif = base.fontDescriptor.withDesign(.serif) else { return base }
        return NSFont(descriptor: serif, size: 15) ?? base
    }
    static let paneMinWidth: CGFloat = 340
    static let platMinWidth: CGFloat = 380
    static let paneHeaderHeight: CGFloat = 34

    static func symbol(for verdict: DescriptionCheck.Verdict) -> String {
        switch verdict {
        case .empty: "circle.dashed"
        case .incomplete: "exclamationmark.triangle.fill"
        case .open: "xmark.octagon.fill"
        case .closes: "checkmark.seal.fill"
        }
    }

    static func tint(for verdict: DescriptionCheck.Verdict) -> Color {
        switch verdict {
        case .empty: .secondary
        case .incomplete: .orange
        case .open: .red
        case .closes: .green
        }
    }
}

/// Small caps-style pane header used above both panes.
struct PaneHeader<Trailing: View>: View {
    var title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
        .padding(.horizontal, 18)
        .frame(height: TraverseStyle.paneHeaderHeight)
    }
}
