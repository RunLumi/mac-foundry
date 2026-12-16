import AppKit
import XCTest
@testable import Redline

@MainActor
final class DeskContrastTests: XCTestCase {
    private struct Ink {
        let name: String
        let light: RGB
        let dark: RGB
    }

    private let inks = [
        Ink(name: "deletion", light: DeskPalette.deletionLight, dark: DeskPalette.deletionDark),
        Ink(name: "insertion", light: DeskPalette.insertionLight, dark: DeskPalette.insertionDark),
        Ink(name: "ochre", light: DeskPalette.ochreLight, dark: DeskPalette.ochreDark),
    ]

    func testLuminanceOfWhiteIsOneAndBlackIsZero() {
        XCTAssertEqual(RGB(hex: 0xFFFFFF).relativeLuminance(), 1, accuracy: 1e-6)
        XCTAssertEqual(RGB(hex: 0x000000).relativeLuminance(), 0, accuracy: 1e-6)
    }

    func testBlackOnWhiteIsTwentyOneToOne() {
        let ratio = RGB.contrast(RGB(hex: 0x000000), RGB(hex: 0xFFFFFF))
        XCTAssertEqual(ratio, 21, accuracy: 0.01)
    }

    func testContrastIsSymmetric() {
        let a = DeskPalette.deletionLight
        let b = DeskPalette.lightPaper
        XCTAssertEqual(RGB.contrast(a, b), RGB.contrast(b, a), accuracy: 1e-9)
    }

    func testBlendAtZeroAlphaReturnsBaseAndAtOneReturnsTop() {
        let top = RGB(hex: 0xFFE066)
        let base = RGB(hex: 0x1E1E1E)
        let zero = top.blended(over: base, alpha: 0)
        let one = top.blended(over: base, alpha: 1)
        XCTAssertEqual(zero.r, base.r, accuracy: 1e-9)
        XCTAssertEqual(zero.g, base.g, accuracy: 1e-9)
        XCTAssertEqual(zero.b, base.b, accuracy: 1e-9)
        XCTAssertEqual(one.r, top.r, accuracy: 1e-9)
        XCTAssertEqual(one.g, top.g, accuracy: 1e-9)
        XCTAssertEqual(one.b, top.b, accuracy: 1e-9)
    }

    func testInksMeetContrastOnPaperAndHighlightedPaperInBothAppearances() {
        let highlight = DeskPalette.highlightLight
        let highlightDark = DeskPalette.highlightDark
        let alpha = DeskPalette.highlightAlpha
        for ink in inks {
            let lightPaper = DeskPalette.lightPaper
            XCTAssertGreaterThanOrEqual(
                RGB.contrast(ink.light, lightPaper), 4.5, "\(ink.name) light on paper")
            XCTAssertGreaterThanOrEqual(
                RGB.contrast(ink.light, highlight.blended(over: lightPaper, alpha: alpha)), 4.5,
                "\(ink.name) light on highlighted paper")

            let darkPaper = DeskPalette.darkPaper
            XCTAssertGreaterThanOrEqual(
                RGB.contrast(ink.dark, darkPaper), 4.5, "\(ink.name) dark on paper")
            XCTAssertGreaterThanOrEqual(
                RGB.contrast(ink.dark, highlightDark.blended(over: darkPaper, alpha: alpha)), 4.5,
                "\(ink.name) dark on highlighted paper")
        }
    }

    func testHighContrastInksMeetSevenToOneOnPaper() {
        XCTAssertGreaterThanOrEqual(
            RGB.contrast(DeskPalette.deletionLightHigh, DeskPalette.lightPaper), 7)
        XCTAssertGreaterThanOrEqual(
            RGB.contrast(DeskPalette.insertionLightHigh, DeskPalette.lightPaper), 7)
        XCTAssertGreaterThanOrEqual(
            RGB.contrast(DeskPalette.deletionDarkHigh, DeskPalette.darkPaper), 7)
        XCTAssertGreaterThanOrEqual(
            RGB.contrast(DeskPalette.insertionDarkHigh, DeskPalette.darkPaper), 7)
    }

    func testLightDeletionIsRedAndLightInsertionIsBlue() {
        let red = DeskPalette.deletionLight
        XCTAssertGreaterThan(red.r, red.g + 0.3)
        XCTAssertGreaterThan(red.r, red.b + 0.3)

        let blue = DeskPalette.insertionLight
        XCTAssertGreaterThan(blue.b, blue.r + 0.3)
    }

    func testDynamicColorResolvesLightAndDarkValues() throws {
        let color = DeskPalette.dynamic(
            name: "TestDeletion",
            light: DeskPalette.deletionLight,
            dark: DeskPalette.deletionDark,
            lightHigh: DeskPalette.deletionLightHigh,
            darkHigh: DeskPalette.deletionDarkHigh
        )
        let light = try resolve(color, .aqua)
        let dark = try resolve(color, .darkAqua)
        assertEqual(light, DeskPalette.deletionLight)
        assertEqual(dark, DeskPalette.deletionDark)
    }

    /// NSAppearance(named:) cannot build the high-contrast appearances outside a real session, so the
    /// choice itself is tested; the system passes those appearances to the provider when Increase Contrast is on.
    func testVariantChoosesHighContrastInks() {
        func pick(_ dark: Bool, _ high: Bool) -> RGB {
            DeskPalette.variant(isDark: dark, isHigh: high,
                                light: DeskPalette.insertionLight, dark: DeskPalette.insertionDark,
                                lightHigh: DeskPalette.insertionLightHigh, darkHigh: DeskPalette.insertionDarkHigh)
        }
        XCTAssertEqual(pick(false, false), DeskPalette.insertionLight)
        XCTAssertEqual(pick(true, false), DeskPalette.insertionDark)
        XCTAssertEqual(pick(false, true), DeskPalette.insertionLightHigh)
        XCTAssertEqual(pick(true, true), DeskPalette.insertionDarkHigh)
        XCTAssertEqual(DeskPalette.variant(isDark: true, isHigh: true,
                                           light: DeskPalette.ochreLight, dark: DeskPalette.ochreDark),
                       DeskPalette.ochreDark)
        XCTAssertEqual(DeskPalette.variant(isDark: false, isHigh: true,
                                           light: DeskPalette.ochreLight, dark: DeskPalette.ochreDark),
                       DeskPalette.ochreLight)
    }

    func testDynamicColorFallsBackToNormalValuesWithoutHighContrastVariants() throws {
        let color = DeskPalette.dynamic(
            name: "TestOchre",
            light: DeskPalette.ochreLight,
            dark: DeskPalette.ochreDark
        )
        assertEqual(try resolve(color, .accessibilityHighContrastAqua), DeskPalette.ochreLight)
        assertEqual(try resolve(color, .accessibilityHighContrastDarkAqua), DeskPalette.ochreDark)
    }

    private func resolve(_ color: NSColor, _ name: NSAppearance.Name) throws -> RGB {
        let appearance = try XCTUnwrap(NSAppearance(named: name))
        var resolved: NSColor?
        appearance.performAsCurrentDrawingAppearance {
            resolved = color.usingColorSpace(.sRGB)
        }
        let srgb = try XCTUnwrap(resolved)
        return RGB(r: Double(srgb.redComponent), g: Double(srgb.greenComponent), b: Double(srgb.blueComponent))
    }

    private func assertEqual(_ actual: RGB, _ expected: RGB, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(actual.r, expected.r, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(actual.g, expected.g, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(actual.b, expected.b, accuracy: 0.01, file: file, line: line)
    }
}
