import AppKit

/// An sRGB colour with components in 0...1, used to measure contrast before it becomes an NSColor.
struct RGB: Equatable, Sendable {
    let r: Double
    let g: Double
    let b: Double

    init(r: Double, g: Double, b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }

    init(hex: UInt32) {
        r = Double((hex >> 16) & 0xFF) / 255
        g = Double((hex >> 8) & 0xFF) / 255
        b = Double(hex & 0xFF) / 255
    }

    var nsColor: NSColor {
        NSColor(srgbRed: r, green: g, blue: b, alpha: 1)
    }

    /// WCAG 2.x relative luminance.
    func relativeLuminance() -> Double {
        func linear(_ channel: Double) -> Double {
            channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    /// Simple sRGB alpha composite of `self` (the top layer) over `base`.
    func blended(over base: RGB, alpha: Double) -> RGB {
        RGB(
            r: r * alpha + base.r * (1 - alpha),
            g: g * alpha + base.g * (1 - alpha),
            b: b * alpha + base.b * (1 - alpha)
        )
    }

    /// WCAG contrast ratio between two colours, from 1 to 21.
    static func contrast(_ a: RGB, _ b: RGB) -> Double {
        let la = a.relativeLuminance()
        let lb = b.relativeLuminance()
        let (lighter, darker) = la >= lb ? (la, lb) : (lb, la)
        return (lighter + 0.05) / (darker + 0.05)
    }
}

/// Measured ink and paper colours for the proofreader's desk. Every ink meets WCAG 4.5:1 on its paper
/// and on that paper with the change highlight applied; the High variants meet 7:1 on paper.
enum DeskPalette {
    static let lightPaper = RGB(hex: 0xFFFFFF)
    static let darkPaper = RGB(hex: 0x1E1E1E)

    static let deletionLight = RGB(hex: 0xB3261E)
    static let deletionDark = RGB(hex: 0xFF8A80)
    static let insertionLight = RGB(hex: 0x0B57D0)
    static let insertionDark = RGB(hex: 0x8AB4F8)
    static let ochreLight = RGB(hex: 0x8A5A00)
    static let ochreDark = RGB(hex: 0xE3B862)

    static let highlightLight = RGB(hex: 0xFFE066)
    static let highlightDark = RGB(hex: 0x806600)
    static let highlightAlpha = 0.45

    static let deletionLightHigh = RGB(hex: 0x8C1A12)
    static let insertionLightHigh = RGB(hex: 0x003A9E)
    static let deletionDarkHigh = RGB(hex: 0xFFB4AB)
    static let insertionDarkHigh = RGB(hex: 0xAECBFA)

    /// A colour that resolves per appearance. Increase Contrast uses the High values when supplied.
    static func dynamic(
        name: String,
        light: RGB,
        dark: RGB,
        lightHigh: RGB? = nil,
        darkHigh: RGB? = nil
    ) -> NSColor {
        NSColor(name: name) { appearance in
            let match = appearance.bestMatch(from: [
                .darkAqua, .aqua, .accessibilityHighContrastDarkAqua, .accessibilityHighContrastAqua,
            ])
            let isDark = match == .darkAqua || match == .accessibilityHighContrastDarkAqua
            let isHigh = match == .accessibilityHighContrastDarkAqua || match == .accessibilityHighContrastAqua
            return variant(isDark: isDark, isHigh: isHigh, light: light, dark: dark,
                           lightHigh: lightHigh, darkHigh: darkHigh).nsColor
        }
    }

    /// Picks the ink for an appearance; Increase Contrast falls back to the normal ink when no stronger one is given.
    static func variant(isDark: Bool, isHigh: Bool, light: RGB, dark: RGB,
                        lightHigh: RGB? = nil, darkHigh: RGB? = nil) -> RGB {
        switch (isDark, isHigh) {
        case (true, true): darkHigh ?? dark
        case (true, false): dark
        case (false, true): lightHigh ?? light
        case (false, false): light
        }
    }
}
