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
