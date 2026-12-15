import XCTest
import FoundryInvoice
@testable import Billable

@MainActor
final class InvoicePDFCheckTests: XCTestCase {
    /// Issues a Northwind invoice through the model and returns the checked PDF item.
    private func issuedNorthwind(_ model: BillableModel) throws -> (Invoice, ExportItem) {
        model.select(Support.northwind)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        let item = try XCTUnwrap(model.exportItem)
        guard case .invoicePDF(let invoice) = item.kind else { throw XCTSkip("not a PDF item") }
        return (invoice, item)
    }

    func testValidPDFPassesWithOnePage() async throws {
        let (model, _) = try await Support.importedModel(self)
        let (invoice, item) = try issuedNorthwind(model)
        let report = try InvoicePDFCheck.verify(item.data, invoice: invoice, expectedPages: 1)
        XCTAssertEqual(report, InvoicePDFCheck.Report(pageCount: 1))
    }

    func testGarbageDataIsUnreadable() async throws {
        let (model, _) = try await Support.importedModel(self)
        let (invoice, _) = try issuedNorthwind(model)
        XCTAssertThrowsError(try InvoicePDFCheck.verify(Data("garbage".utf8), invoice: invoice, expectedPages: 1)) { error in
            XCTAssertEqual(error as? InvoicePDFCheck.Problem, .unreadable)
        }
    }

    func testWrongExpectedPageCountThrows() async throws {
        let (model, _) = try await Support.importedModel(self)
        let (invoice, item) = try issuedNorthwind(model)
        XCTAssertThrowsError(try InvoicePDFCheck.verify(item.data, invoice: invoice, expectedPages: 2)) { error in
            XCTAssertEqual(error as? InvoicePDFCheck.Problem, .pageCount(expected: 2, found: 1))
        }
        XCTAssertThrowsError(try InvoicePDFCheck.verify(item.data, invoice: invoice, expectedPages: 0)) { error in
            XCTAssertEqual(error as? InvoicePDFCheck.Problem, .pageCount(expected: 0, found: 1))
        }
    }

    func testPDFForAnotherInvoiceIsMissingTheNumber() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        let northwindInvoice = try Support.issueAndSave(model)
        model.select(Support.bluebird)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        let bluebird = try XCTUnwrap(model.exportItem)
        guard case .invoicePDF(let bluebirdInvoice) = bluebird.kind else { return XCTFail("not a PDF item") }
        XCTAssertNotEqual(bluebirdInvoice.number, northwindInvoice.number)

        XCTAssertThrowsError(try InvoicePDFCheck.verify(bluebird.data, invoice: northwindInvoice, expectedPages: 1)) { error in
            guard case .missing(let names) = error as? InvoicePDFCheck.Problem else { return XCTFail("expected .missing, got \(error)") }
            XCTAssertTrue(names.contains("number"), "\(names)")
        }
    }

    func testProblemDescriptionsAreUserFacing() {
        let problems: [InvoicePDFCheck.Problem] = [
            .unreadable, .pageCount(expected: 1, found: 2), .pageCount(expected: 2, found: 1), .missing(["number", "total due"]),
        ]
        for problem in problems {
            let text = problem.errorDescription ?? ""
            XCTAssertFalse(text.isEmpty)
            XCTAssertTrue(text.hasSuffix("."), text)
            for jargon in ["nil", "PDFKit", "CoreText", "Optional", "exception", "Error(", "rawValue"] {
                XCTAssertFalse(text.contains(jargon), "\(text) contains \(jargon)")
            }
        }
        XCTAssertEqual(InvoicePDFCheck.Problem.unreadable.errorDescription, "The invoice PDF could not be opened after rendering.")
        XCTAssertEqual(InvoicePDFCheck.Problem.pageCount(expected: 2, found: 1).errorDescription,
                       "The invoice PDF has 1 page; 2 were expected.")
        XCTAssertEqual(InvoicePDFCheck.Problem.missing(["number", "total due"]).errorDescription,
                       "The invoice PDF is missing: number, total due.")
    }

    func testNormaliserCollapsesWhitespaceAndNoBreakSpaces() {
        XCTAssertEqual(InvoicePDFCheck.normalised("Total\u{00A0}due\n  $1,000.00\u{202F}USD\t"), "Total due $1,000.00 USD")
        XCTAssertEqual(InvoicePDFCheck.normalised(" a \r\n b "), "a b")
    }

    func testSuccessMessageReportsTheCheck() async throws {
        let (model, _) = try await Support.importedModel(self)
        try Support.issueAndSave(model)
        let message = try XCTUnwrap(model.message)
        XCTAssertTrue(message.contains("PDF checked: 1 page; number, client and total found."), message)
    }

    func testIssueLeavesLedgerAndSequenceUnchangedUntilSaved() async throws {
        let (model, _) = try await Support.importedModel(self)
        _ = try issuedNorthwind(model)
        XCTAssertTrue(model.store.ledger.isEmpty)
        XCTAssertEqual(model.store.nextSequence, 1)
        XCTAssertNil(model.lastIssued)
    }

    func testEightyLineInvoiceSpansPagesAndVerifiesQuickly() async throws {
        let rows = (1...80).map { index in
            ["2026-11-\(String(format: "%02d", index % 30 + 1))", Support.northwind, "Website", "Task \(index)", "0:30:00"]
        }
        let (model, _) = try await Support.importedModel(self, preferences: Preferences(grouping: .perEntry), rows: rows)
        model.select(Support.northwind)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        let item = try XCTUnwrap(model.exportItem)
        guard case .invoicePDF(let invoice) = item.kind else { throw XCTSkip("not a PDF item") }
        XCTAssertEqual(invoice.lines.count, 80)

        let pages = InvoicePDF.pageCount(invoice)
        XCTAssertGreaterThanOrEqual(pages, 2)
        let clock = ContinuousClock()
        let start = clock.now
        let report = try InvoicePDFCheck.verify(item.data, invoice: invoice, expectedPages: pages)
        let elapsed = start.duration(to: clock.now)
        print("InvoicePDFCheck.verify on 80-line invoice (\(pages) pages): \(elapsed)")
        XCTAssertEqual(report.pageCount, pages)
        XCTAssertLessThan(elapsed, .milliseconds(500), "verify took \(elapsed)")
    }
}
