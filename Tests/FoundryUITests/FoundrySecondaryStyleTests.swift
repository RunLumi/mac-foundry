import AppKit
import SwiftUI
import XCTest
@testable import FoundryUI

final class FoundrySecondaryStyleTests: XCTestCase {
    /// WCAG relative luminance of an sRGB channel value.
    private func luminance(_ value: Double) -> Double {
        value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }

    private func contrast(grey: Double, on background: Double) -> Double {
        let a = luminance(grey), b = luminance(background)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    func testLightModeUsesDarkerGreyThatPassesOnWhiteAndWindowGrey() throws {
        let grey = try XCTUnwrap(FoundrySecondaryStyle.grey(colorScheme: .light, contrast: .standard,
                                                            prominence: .standard))
        XCTAssertEqual(grey, 0.33, accuracy: 0.0001)
        XCTAssertGreaterThanOrEqual(contrast(grey: grey, on: 1.0), 4.5, "on white")
        // Headroom for anti-aliasing: caption text at 1x draws lighter than its colour, so the colour needs
        // about 6:1 for the rendered strokes to clear 4.5:1.
        XCTAssertGreaterThanOrEqual(contrast(grey: grey, on: 236.0 / 255.0), 6.0, "on #ECECEC window background")
    }

    func testIncreaseContrastIsDarkerStill() throws {
        let standard = try XCTUnwrap(FoundrySecondaryStyle.grey(colorScheme: .light, contrast: .standard,
                                                                prominence: .standard))
        let increased = try XCTUnwrap(FoundrySecondaryStyle.grey(colorScheme: .light, contrast: .increased,
                                                                 prominence: .standard))
        XCTAssertLessThan(increased, standard)
        XCTAssertGreaterThanOrEqual(contrast(grey: increased, on: 236.0 / 255.0), 7.0)
    }

    func testDarkModeKeepsSystemSecondary() {
        XCTAssertNil(FoundrySecondaryStyle.grey(colorScheme: .dark, contrast: .standard, prominence: .standard))
        XCTAssertNil(FoundrySecondaryStyle.grey(colorScheme: .dark, contrast: .increased, prominence: .standard))
    }

    func testSelectedRowsKeepSystemSecondary() {
        // macOS draws selected-row text in white on the accent: a dark grey would vanish there.
        XCTAssertNil(FoundrySecondaryStyle.grey(colorScheme: .light, contrast: .standard, prominence: .increased))
    }

    func testStyleResolvesInEveryEnvironment() {
        var environment = EnvironmentValues()
        for scheme in [ColorScheme.light, .dark] {
            environment.colorScheme = scheme
            _ = FoundrySecondaryStyle().resolve(in: environment)
        }
        let style: FoundrySecondaryStyle = .foundrySecondary
        _ = style.resolve(in: environment)
    }

    func testAppKitColourFollowsTheSameRules() throws {
        let light = NSAppearance(named: .aqua)!, dark = NSAppearance(named: .darkAqua)!
        XCTAssertEqual(try XCTUnwrap(FoundrySecondaryStyle.grey(for: light, increaseContrast: false)), 0.33, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(FoundrySecondaryStyle.grey(for: light, increaseContrast: true)), 0.24, accuracy: 0.0001)
        XCTAssertNil(FoundrySecondaryStyle.grey(for: dark, increaseContrast: false))
        XCTAssertNil(FoundrySecondaryStyle.grey(for: dark, increaseContrast: true))

        var resolved: NSColor?
        light.performAsCurrentDrawingAppearance { resolved = FoundrySecondaryStyle.nsColor.usingColorSpace(.sRGB) }
        let expected = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast ? 0.24 : 0.33
        XCTAssertEqual(try XCTUnwrap(resolved).redComponent, expected, accuracy: 0.002)
    }
}
