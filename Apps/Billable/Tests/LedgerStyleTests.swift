import AppKit
import SwiftUI
import XCTest
import FoundryInvoice
@testable import Billable

@MainActor
final class LedgerStyleTests: XCTestCase {
    func testHoursFormatsWholeHoursAndMinutes() {
        XCTAssertEqual(Ledger.hours(0), "0:00")
        XCTAssertEqual(Ledger.hours(59), "0:00", "seconds are truncated, never rounded up")
        XCTAssertEqual(Ledger.hours(3_600 + 60), "1:01")
        XCTAssertEqual(Ledger.hours(5_400), "1:30")
        XCTAssertEqual(Ledger.hours(100 * 3_600 + 59 * 60), "100:59")
    }

    func testSignedHoursShowsDirectionWithATrueMinus() {
        XCTAssertEqual(Ledger.signedHours(900), "+0:15")
        XCTAssertEqual(Ledger.signedHours(0), "+0:00")
        XCTAssertEqual(Ledger.signedHours(-5_400), "−1:30")
    }

    func testDayUsesAnAbbreviatedMonth() throws {
        let day = try XCTUnwrap(DayDate(year: 2026, month: 11, day: 3))
        let text = Ledger.day(day)
        XCTAssertTrue(text.contains("2026"))
        XCTAssertTrue(text.contains("3"))
        XCTAssertEqual(text, BillableModel.localDate(day).formatted(.dateTime.month(.abbreviated).day().year()))
    }

    private func components(_ color: Color, appearance: NSAppearance.Name) throws -> (CGFloat, CGFloat, CGFloat) {
        let ns = NSColor(color)
        var result: NSColor?
        try XCTUnwrap(NSAppearance(named: appearance)).performAsCurrentDrawingAppearance {
            result = ns.usingColorSpace(.sRGB)
        }
        let c = try XCTUnwrap(result)
        return (c.redComponent, c.greenComponent, c.blueComponent)
    }

    func testDynamicColorResolvesPerAppearance() throws {
        let color = Ledger.dynamic(light: (1, 0, 0), dark: (0, 0, 1))
        let light = try components(color, appearance: .aqua)
        let dark = try components(color, appearance: .darkAqua)
        XCTAssertEqual(light.0, 1, accuracy: 0.01)
        XCTAssertEqual(light.2, 0, accuracy: 0.01)
        XCTAssertEqual(dark.0, 0, accuracy: 0.01)
        XCTAssertEqual(dark.2, 1, accuracy: 0.01)
    }

    func testPaperIsLightInLightModeAndDarkInDarkMode() throws {
        let light = try components(Ledger.paper, appearance: .aqua)
        let dark = try components(Ledger.paper, appearance: .darkAqua)
        XCTAssertGreaterThan(light.0, 0.9)
        XCTAssertLessThan(dark.0, 0.3)
    }

    private func assertRGB(_ actual: Ledger.RGB, _ expected: Ledger.RGB, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(actual.0, expected.0, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(actual.1, expected.1, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(actual.2, expected.2, accuracy: 0.0001, file: file, line: line)
    }

    func testHighContrastRuleMeetsThreeToOneAndInkMeetsSevenToOneInBothAppearances() {
        XCTAssertGreaterThanOrEqual(Ledger.contrastRatio(Ledger.ruleHighContrastRGB.light, Ledger.paperRGB.light), 3.0)
        XCTAssertGreaterThanOrEqual(Ledger.contrastRatio(Ledger.ruleHighContrastRGB.dark, Ledger.paperRGB.dark), 3.0)
        XCTAssertGreaterThanOrEqual(Ledger.contrastRatio(Ledger.inkHighContrastRGB.light, Ledger.paperRGB.light), 7.0)
        XCTAssertGreaterThanOrEqual(Ledger.contrastRatio(Ledger.inkHighContrastRGB.dark, Ledger.paperRGB.dark), 7.0)
    }

    func testHighContrastVariantsAreStricterThanDefaults() {
        XCTAssertGreaterThan(Ledger.contrastRatio(Ledger.ruleHighContrastRGB.light, Ledger.paperRGB.light),
                             Ledger.contrastRatio(Ledger.ruleRGB.light, Ledger.paperRGB.light))
        XCTAssertGreaterThan(Ledger.contrastRatio(Ledger.ruleHighContrastRGB.dark, Ledger.paperRGB.dark),
                             Ledger.contrastRatio(Ledger.ruleRGB.dark, Ledger.paperRGB.dark))
    }

    func testDefaultRuleAndInkValuesAreUnchanged() {
        assertRGB(Ledger.ruleRGB.light, (0.737, 0.827, 0.769))
        assertRGB(Ledger.ruleRGB.dark, (0.212, 0.298, 0.251))
        assertRGB(Ledger.inkRGB.light, (0.184, 0.365, 0.290))
        assertRGB(Ledger.inkRGB.dark, (0.549, 0.780, 0.659))
    }

    func testComponentsResolvesEachAppearanceName() {
        let rule = Ledger.ruleRGB
        let hc = Ledger.ruleHighContrastRGB
        assertRGB(Ledger.components(for: .aqua, light: rule.light, dark: rule.dark,
                                    highContrastLight: hc.light, highContrastDark: hc.dark), rule.light)
        assertRGB(Ledger.components(for: .darkAqua, light: rule.light, dark: rule.dark,
                                    highContrastLight: hc.light, highContrastDark: hc.dark), rule.dark)
        assertRGB(Ledger.components(for: .accessibilityHighContrastAqua, light: rule.light, dark: rule.dark,
                                    highContrastLight: hc.light, highContrastDark: hc.dark), hc.light)
        assertRGB(Ledger.components(for: .accessibilityHighContrastDarkAqua, light: rule.light, dark: rule.dark,
                                    highContrastLight: hc.light, highContrastDark: hc.dark), hc.dark)
    }

    func testComponentsFallsBackToStandardValuesWithoutHighContrastValues() {
        let rule = Ledger.ruleRGB
        assertRGB(Ledger.components(for: .accessibilityHighContrastAqua, light: rule.light, dark: rule.dark,
                                    highContrastLight: nil, highContrastDark: nil), rule.light)
        assertRGB(Ledger.components(for: .accessibilityHighContrastDarkAqua, light: rule.light, dark: rule.dark,
                                    highContrastLight: nil, highContrastDark: nil), rule.dark)
    }

    /// NSAppearance(named:) cannot build the Increase Contrast appearances in-process (it returns the
    /// plain Aqua appearance), so the high-contrast branch is covered by `components(for:)` above, and
    /// the real high-contrast drawing path is listed as unverified in the PR.
    func testDynamicRuleAndInkKeepStandardValuesInStandardAppearances() throws {
        let rule = try components(Ledger.rule, appearance: .aqua)
        XCTAssertEqual(rule.0, CGFloat(Ledger.ruleRGB.light.0), accuracy: 0.01)
        let ruleDark = try components(Ledger.rule, appearance: .darkAqua)
        XCTAssertEqual(ruleDark.2, CGFloat(Ledger.ruleRGB.dark.2), accuracy: 0.01)
        let ink = try components(Ledger.ink, appearance: .aqua)
        XCTAssertEqual(ink.1, CGFloat(Ledger.inkRGB.light.1), accuracy: 0.01)
        let inkDark = try components(Ledger.ink, appearance: .darkAqua)
        XCTAssertEqual(inkDark.0, CGFloat(Ledger.inkRGB.dark.0), accuracy: 0.01)
    }

    func testFontsAndPrimitivesAreConstructible() {
        _ = [Ledger.heading, Ledger.subheading, Ledger.columnLabel, Ledger.figure, Ledger.smallFigure, Ledger.total]
        _ = [Ledger.rule, Ledger.ink]
        XCTAssertFalse(LedgerRule().double)
        XCTAssertTrue(LedgerRule(double: true).double)
        let row = FigureRow(label: "Total due", value: "$1.00", emphasized: true)
        XCTAssertEqual(row.label, "Total due")
        XCTAssertTrue(row.emphasized)
    }
}
