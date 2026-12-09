import SwiftUI
import AppKit
import FoundryInvoice

/// The accountant's-ledger identity: cream ledger paper, green column rules, serif headings and
/// tabular figures. Colors have light and dark variants; status colors keep their system meaning.
enum Ledger {
    static func dynamic(light: (CGFloat, CGFloat, CGFloat), dark: (CGFloat, CGFloat, CGFloat)) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let c = isDark ? dark : light
            return NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: 1)
        })
    }

    /// Ledger paper.
    static let paper = dynamic(light: (0.984, 0.976, 0.941), dark: (0.125, 0.137, 0.129))
    /// Green ruling between ledger rows.
    static let rule = dynamic(light: (0.737, 0.827, 0.769), dark: (0.212, 0.298, 0.251))
    /// Ledger-green ink for headings and the total (≈ 7:1 on paper in light mode).
    static let ink = dynamic(light: (0.184, 0.365, 0.290), dark: (0.549, 0.780, 0.659))

    static let heading = Font.system(.title2, design: .serif).weight(.semibold)
    static let subheading = Font.system(.headline, design: .serif)
    static let columnLabel = Font.caption2.weight(.semibold).smallCaps()
    static let figure = Font.body.monospacedDigit()
    static let smallFigure = Font.callout.monospacedDigit()
    static let total = Font.system(.title3, design: .serif).weight(.bold).monospacedDigit()

    static func hours(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 3600, (seconds % 3600) / 60)
    }

    static func signedHours(_ seconds: Int) -> String {
        (seconds >= 0 ? "+" : "−") + hours(abs(seconds))
    }

    static func day(_ day: DayDate) -> String {
        BillableModel.localDate(day).formatted(.dateTime.month(.abbreviated).day().year())
    }
}

/// A horizontal ledger rule; `double` draws the accountant's double underline under a total.
struct LedgerRule: View {
    var double = false
    var color = Ledger.rule
    var body: some View {
        VStack(spacing: 2) {
            Rectangle().fill(color).frame(height: double ? 1.5 : 1)
            if double { Rectangle().fill(color).frame(height: 1.5) }
        }
        .accessibilityHidden(true)
    }
}

/// A label/figure row on the ledger sheet.
struct FigureRow: View {
    let label: String
    let value: String
    var emphasized = false
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).font(emphasized ? Ledger.subheading : .callout)
            Spacer(minLength: 12)
            Text(value).font(emphasized ? Ledger.total : Ledger.figure)
                .foregroundStyle(emphasized ? Ledger.ink : .primary)
                .textSelection(.enabled)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isStaticText)
    }
}
