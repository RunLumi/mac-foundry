import SwiftUI

/// Issue Sheet tokens. One accent (drafting-ink blue) for identity and the next-issue column;
/// status colours are semantic and always paired with a symbol and words.
enum SheetStyle {
    static let ink = Color("Ink")
    static let draftWash = Color("Ink").opacity(0.12)

    static let sheetColumnWidth: CGFloat = 96
    static let issueColumnWidth: CGFloat = 124
    static let draftColumnWidth: CGFloat = 170
    static let inspectorWidth: CGFloat = 320

    static func symbol(for severity: Severity) -> String {
        switch severity {
        case .ok: "checkmark.circle.fill"
        case .review: "exclamationmark.triangle.fill"
        case .blocking: "xmark.octagon.fill"
        }
    }

    static func tint(for severity: Severity) -> Color {
        switch severity {
        case .ok: .green
        case .review: .orange
        case .blocking: .red
        }
    }

    static func symbol(for finding: Finding) -> String {
        switch finding {
        case .new: "plus.circle.fill"
        case .revised: "arrow.up.circle.fill"
        case .reissued: "equal.circle.fill"
        default: symbol(for: finding.severity)
        }
    }

    static func tint(for finding: Finding) -> Color {
        switch finding {
        case .new, .revised: ink
        case .reissued: .secondary
        default: tint(for: finding.severity)
        }
    }

    static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated).year(.twoDigits))
    }
}
