import SwiftUI
import AppKit
import FoundryInvoice

/// The accountant's-ledger identity: cream ledger paper, green column rules, serif headings and
/// tabular figures. Colors have light and dark variants; status colors keep their system meaning.
enum Ledger {
    /// An sRGB colour as plain components, so colours can be measured as well as drawn.
    typealias RGB = (Double, Double, Double)

    /// A dynamic colour that resolves per appearance. The Increase Contrast variants fall back to the
    /// standard light or dark value when no high-contrast value is supplied.
    static func dynamic(light: RGB, dark: RGB, highContrastLight: RGB? = nil, highContrastDark: RGB? = nil) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let name = appearance.bestMatch(from: [.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua]) ?? .aqua
            let c = components(for: name, light: light, dark: dark, highContrastLight: highContrastLight, highContrastDark: highContrastDark)
            return NSColor(srgbRed: CGFloat(c.0), green: CGFloat(c.1), blue: CGFloat(c.2), alpha: 1)
        })
    }

    /// The colour an appearance resolves to, as plain components. Pure, so resolution can be tested without drawing.
    static func components(for appearanceName: NSAppearance.Name, light: RGB, dark: RGB,
                           highContrastLight: RGB?, highContrastDark: RGB?) -> RGB {
        switch appearanceName {
        case .accessibilityHighContrastAqua: return highContrastLight ?? light
        case .accessibilityHighContrastDarkAqua: return highContrastDark ?? dark
        case .darkAqua: return dark
        default: return light
        }
    }

    static let paperRGB: (light: RGB, dark: RGB) = ((0.984, 0.976, 0.941), (0.125, 0.137, 0.129))
    static let ruleRGB: (light: RGB, dark: RGB) = ((0.737, 0.827, 0.769), (0.212, 0.298, 0.251))
    static let inkRGB: (light: RGB, dark: RGB) = ((0.184, 0.365, 0.290), (0.549, 0.780, 0.659))
    /// Increase Contrast rule: at least 3:1 on `paperRGB` in both appearances.
    static let ruleHighContrastRGB: (light: RGB, dark: RGB) = ((0.33, 0.50, 0.40), (0.45, 0.62, 0.52))
    /// Increase Contrast ink: at least 7:1 on `paperRGB` in both appearances.
    static let inkHighContrastRGB: (light: RGB, dark: RGB) = ((0.10, 0.25, 0.18), (0.70, 0.90, 0.79))

    /// Ledger paper.
    static let paper = dynamic(light: paperRGB.light, dark: paperRGB.dark)
    /// Green ruling between ledger rows.
    static let rule = dynamic(light: ruleRGB.light, dark: ruleRGB.dark,
                              highContrastLight: ruleHighContrastRGB.light, highContrastDark: ruleHighContrastRGB.dark)
    /// Ledger-green ink for headings and the total (≈ 7:1 on paper in light mode).
    static let ink = dynamic(light: inkRGB.light, dark: inkRGB.dark,
                             highContrastLight: inkHighContrastRGB.light, highContrastDark: inkHighContrastRGB.dark)

    /// WCAG 2.x contrast ratio between two sRGB colours, from 1 (none) to 21 (black on white).
    static func contrastRatio(_ a: RGB, _ b: RGB) -> Double {
        let la = relativeLuminance(a)
        let lb = relativeLuminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    /// WCAG relative luminance of an sRGB colour (channels 0…1).
    static func relativeLuminance(_ c: RGB) -> Double {
        func linear(_ channel: Double) -> Double {
            channel <= 0.03928 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(c.0) + 0.7152 * linear(c.1) + 0.0722 * linear(c.2)
    }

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
