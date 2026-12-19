import AppKit
import SwiftUI

/// Colours from DESIGN.md. Each token is dynamic, so light and dark appearance both resolve.
/// With Increase Contrast on, surfaces and text use the system label colours instead.
enum Palette {
    static let scorePaper = dynamic(light: 0xF7F4EC, dark: 0x1E1D1A)
    static let ink = dynamic(light: 0x1F1D1A, dark: 0xEFEBE2)
    static let secondaryInk = dynamic(light: 0x575247, dark: 0xB5AE9F)
    static let oxblood = dynamic(light: 0x7A2E2E, dark: 0xE39B8C)
    static let meterTrack = Color(nsColor: .quaternaryLabelColor)

    static func surface(increased: Bool) -> Color {
        increased ? Color(nsColor: .textBackgroundColor) : scorePaper
    }

    static func text(increased: Bool) -> Color {
        increased ? Color(nsColor: .labelColor) : ink
    }

    static func secondaryText(increased: Bool) -> Color {
        increased ? Color(nsColor: .secondaryLabelColor) : secondaryInk
    }

    static func accent(increased: Bool) -> Color {
        increased ? Color(nsColor: .labelColor) : oxblood
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return nsColor(isDark ? dark : light)
        })
    }

    private static func nsColor(_ hex: UInt32) -> NSColor {
        NSColor(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
