import XCTest
import FoundryInvoice
@testable import Billable

@MainActor
final class AccessibilityLabelTests: XCTestCase {
    private func issued(total: Decimal = 1_234, day: DayDate? = nil) throws -> IssuedInvoice {
        IssuedInvoice(number: "INV-2026-003", client: Support.northwind, total: total, currencyCode: "USD",
                      issueDate: try day ?? Support.day(2026, 11, 30), entryFingerprints: [])
    }

    func testIssuedRowReadsAsOneSentence() throws {
        let day = try Support.day(2026, 11, 30)
        let row = LedgerAccessibility.issuedRow(try issued(day: day))
        XCTAssertEqual(row, "INV-2026-003, Northwind, 1234.00 USD, issued \(Ledger.day(day))")
        XCTAssertTrue(row.contains("2026"), row)
    }

    func testIssuedRowFromAnIssuedInvoiceInTheLedger() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        try Support.issueAndSave(model)
        let invoice = try XCTUnwrap(model.store.ledger.last)
        let row = LedgerAccessibility.issuedRow(invoice)
        XCTAssertTrue(row.hasPrefix("\(invoice.number), \(Support.northwind), "), row)
        XCTAssertTrue(row.hasSuffix(" \(invoice.currencyCode), issued \(Ledger.day(invoice.issueDate))"), row)
        XCTAssertFalse(row.contains("\n"), "a row is one line")
    }

    func testClientRowWithoutBilledEntriesOmitsTheBilledClause() {
        let row = LedgerAccessibility.clientRow(name: Support.northwind, unbilledSeconds: 9_000,
                                                amount: "$250.00", billedEntries: 0)
        XCTAssertEqual(row, "Northwind, 2:30 hours unbilled, about $250.00")
    }

    func testClientRowPluralisesBilledEntries() {
        let row = LedgerAccessibility.clientRow(name: Support.northwind, unbilledSeconds: 9_000,
                                                amount: "$250.00", billedEntries: 2)
        XCTAssertEqual(row, "Northwind, 2:30 hours unbilled, about $250.00, 2 entries already billed")
    }

    func testClientRowSingularBilledEntry() {
        let row = LedgerAccessibility.clientRow(name: Support.bluebird, unbilledSeconds: 0,
                                                amount: "$0.00", billedEntries: 1)
        XCTAssertEqual(row, "Bluebird, 0:00 hours unbilled, about $0.00, 1 entry already billed")
    }

    func testShouldAnnounceOnlyNewNonEmptyMessages() {
        XCTAssertTrue(LedgerAccessibility.shouldAnnounce(old: nil, new: "Imported 3 entries"))
        XCTAssertFalse(LedgerAccessibility.shouldAnnounce(old: "Imported 3 entries", new: "Imported 3 entries"))
        XCTAssertFalse(LedgerAccessibility.shouldAnnounce(old: "Imported 3 entries", new: nil))
        XCTAssertFalse(LedgerAccessibility.shouldAnnounce(old: nil, new: ""))
        XCTAssertFalse(LedgerAccessibility.shouldAnnounce(old: nil, new: "   \n"))
        XCTAssertTrue(LedgerAccessibility.shouldAnnounce(old: "Imported 3 entries", new: "Issued INV-2026-003"))
    }

    func testAnnouncementTrimsSurroundingWhitespace() {
        XCTAssertEqual(LedgerAccessibility.announcement(for: "  Invoice issued \n"), "Invoice issued")
    }

    func testInkOnPaperMeetsAAInBothAppearances() {
        let light = Ledger.contrastRatio(Ledger.inkRGB.light, Ledger.paperRGB.light)
        let dark = Ledger.contrastRatio(Ledger.inkRGB.dark, Ledger.paperRGB.dark)
        XCTAssertGreaterThanOrEqual(light, 4.5)
        XCTAssertGreaterThanOrEqual(dark, 4.5)
    }

    func testPrimaryTextOnPaperMeetsAAAInBothAppearances() {
        let black = (0.0, 0.0, 0.0)
        let white = (1.0, 1.0, 1.0)
        XCTAssertGreaterThanOrEqual(Ledger.contrastRatio(black, Ledger.paperRGB.light), 7)
        XCTAssertGreaterThanOrEqual(Ledger.contrastRatio(white, Ledger.paperRGB.dark), 7)
    }

    func testContrastRatioEndpointsAndSymmetry() {
        let black = (0.0, 0.0, 0.0)
        let white = (1.0, 1.0, 1.0)
        XCTAssertEqual(Ledger.contrastRatio(black, white), 21, accuracy: 0.001)
        XCTAssertEqual(Ledger.contrastRatio(white, black), Ledger.contrastRatio(black, white), accuracy: 0.0001)
        XCTAssertEqual(Ledger.contrastRatio(white, white), 1, accuracy: 0.0001)
    }
}
