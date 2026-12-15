import PDFKit
import XCTest
@testable import Draw

final class ExportTests: XCTestCase {
    private func billedJob() -> Job {
        Fixture.billed(Fixture.job(), app: 0, work: [Fixture.mobilization: 500_000, Fixture.piping: 1_000_000], stored: [Fixture.equipment: 200_000])
    }

    func testPDFHasSummaryAndContinuationAndTheAmountsReadBack() throws {
        let data = try PayApplicationPDF.make(job: billedJob(), applicationIndex: 0, madeOn: "2026-12-14")
        let document = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertEqual(document.pageCount, 2)
        let text = document.string ?? ""
        XCTAssertTrue(text.contains("Application for Payment"))
        XCTAssertTrue(text.contains("$15,300.00"), "current payment due")
        XCTAssertTrue(text.contains("Harbor Mechanical"))
        XCTAssertTrue(text.contains("Piping rough-in"))
        XCTAssertTrue(text.contains("Prepared with Draw on 2026-12-14"))
    }

    func testLongSchedulePaginates() throws {
        var job = Fixture.job()
        job.lines = (1...60).map { Line(number: "\($0)", title: "Item \($0)", scheduledCents: 10_000) }
        job.contractSumCents = 600_000
        job.applications[0].set(Entry(lineID: job.lines[59].id, workCents: 5_000, storedCents: 0))
        let data = try PayApplicationPDF.make(job: job, applicationIndex: 0)
        XCTAssertEqual(PDFDocument(data: data)?.pageCount, 1 + 3)
    }

    func testBlockedApplicationsAreNotExported() {
        let job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.mobilization: 600_000])
        XCTAssertThrowsError(try PayApplicationPDF.make(job: job, applicationIndex: 0)) {
            XCTAssertEqual($0 as? PayApplicationPDF.Failure, .blocked(errors: 1))
        }
        XCTAssertThrowsError(try PayApplicationPDF.make(job: job, applicationIndex: 5)) {
            XCTAssertEqual($0 as? PayApplicationPDF.Failure, .noApplication)
        }
    }

    func testVerificationRejectsAPDFThatDoesNotMatchTheWorksheet() throws {
        let job = billedJob()
        let data = try PayApplicationPDF.make(job: job, applicationIndex: 0)
        var other = Calculator.sheet(job, applicationIndex: 0)
        other.summary.currentDue += 1
        XCTAssertThrowsError(try PayApplicationPDF.verify(data, sheet: other, expectedPages: 2)) {
            guard case .verificationFailed(let what) = $0 as? PayApplicationPDF.Failure else { return XCTFail("wrong error") }
            XCTAssertTrue(what.contains("current payment due"), what)
        }
        XCTAssertThrowsError(try PayApplicationPDF.verify(data, sheet: Calculator.sheet(job, applicationIndex: 0), expectedPages: 3))
        XCTAssertThrowsError(try PayApplicationPDF.verify(Data([1, 2, 3]), sheet: other, expectedPages: 1))
        for failure in [PayApplicationPDF.Failure.noApplication, .drawFailed, .verificationFailed("x"), .blocked(errors: 2), .blocked(errors: 1)] {
            XCTAssertFalse(failure.localizedDescription.isEmpty)
        }
    }

    func testCSVRowsTotalsAndFormulaNeutralising() throws {
        var job = billedJob()
        job.lines[0].title = "=HYPERLINK(\"x\")"
        job.lines[1].title = "Piping, rough-in"
        let csv = try XCTUnwrap(PayApplicationCSV.make(job: job, applicationIndex: 0))
        let rows = csv.components(separatedBy: "\r\n")
        XCTAssertEqual(rows[0], "Application,Line,Description,Change order,Scheduled,Previous,This period,Stored,Completed,Percent,Balance,Retainage")
        XCTAssertTrue(rows[1].contains("\"'=HYPERLINK(\"\"x\"\")\""), rows[1])
        XCTAssertTrue(rows[2].contains("\"Piping, rough-in\""))
        XCTAssertTrue(rows[2].hasSuffix(",45000.00,0.00,10000.00,0.00,10000.00,22.22%,35000.00,1000.00"), rows[2])
        XCTAssertTrue(rows[5].hasPrefix(",,Totals"))
        XCTAssertEqual(rows.last, "")
        XCTAssertNil(PayApplicationCSV.make(job: job, applicationIndex: 3))
        XCTAssertEqual(PayApplicationCSV.field("@x"), "\"'@x\"")
        XCTAssertEqual(PayApplicationCSV.field("a\nb"), "a b")
    }
}

final class PDFLayoutTests: XCTestCase {
    private func job(lines: Int) -> Job {
        var job = Fixture.job()
        job.lines = (1...lines).map { Line(number: "\($0)", title: "Item \($0)", scheduledCents: 1_000_000 + Cents($0)) }
        job.contractSumCents = job.lines.reduce(0) { $0 + $1.scheduledCents }
        job.applications[0].entries = job.lines.map { Entry(lineID: $0.id, workCents: 123_456, storedCents: 7_890) }
        return job
    }

    /// The boundary rows: the last row, the totals row and the footer must all be on the page and readable.
    func testPaginationBoundariesKeepTotalsOnThePage() throws {
        for count in [1, 21, 22, 23, 44, 45] {
            let data = try PayApplicationPDF.make(job: job(lines: count), applicationIndex: 0)
            let document = try XCTUnwrap(PDFDocument(data: data))
            let expectedPages = 1 + max(1, Int((Double(count) / Double(PayApplicationPDF.rowsPerPage)).rounded(.up)))
            XCTAssertEqual(document.pageCount, expectedPages, "\(count) lines")
            let last = try XCTUnwrap(document.page(at: document.pageCount - 1)?.string)
            XCTAssertTrue(last.contains("Totals"), "\(count) lines: totals row is on the last page")
            XCTAssertTrue(last.contains("Page \(expectedPages) of \(expectedPages)"), "\(count) lines: footer")
        }
    }

    func testLargeAmountsFitTheirColumnsOrExportIsRefused() throws {
        var big = job(lines: 2)
        big.lines[0].scheduledCents = 9_999_999_999
        big.contractSumCents = big.lines.reduce(0) { $0 + $1.scheduledCents }
        // $99,999,999.99 fits its column; the read-back proves it.
        XCTAssertNoThrow(try PayApplicationPDF.make(job: big, applicationIndex: 0))
        // $9,999,999,999.99 cannot fit: it must be refused, never printed clipped.
        big.lines[0].scheduledCents = Money.limit - 1
        big.contractSumCents = big.lines.reduce(0) { $0 + $1.scheduledCents }
        big.applications[0].entries[0].workCents = 1
        big.applications[0].entries[0].storedCents = 0
        XCTAssertThrowsError(try PayApplicationPDF.make(job: big, applicationIndex: 0)) {
            guard case .verificationFailed(let what) = $0 as? PayApplicationPDF.Failure else { return XCTFail("\($0)") }
            XCTAssertTrue(what.contains("clipped"), what)
        }
    }

    func testVerificationMatchesWholeAmountsNotSubstrings() throws {
        let job = job(lines: 2)
        let data = try PayApplicationPDF.make(job: job, applicationIndex: 0)
        var sheet = Calculator.sheet(job, applicationIndex: 0)
        // Dollars present only as part of a longer amount must not satisfy the check.
        sheet.lines[0].retainage = 1_000      // "10.00": not a whole word anywhere on the page
        XCTAssertThrowsError(try PayApplicationPDF.verify(data, sheet: sheet, expectedPages: 2))
    }

    func testRetainageRateOfTheApplicationIsPrinted() throws {
        var job = job(lines: 2)
        job.setRetainage(500)
        let text = PDFDocument(data: try PayApplicationPDF.make(job: job, applicationIndex: 0))?.string ?? ""
        XCTAssertTrue(text.contains("Retainage (5%)"))
    }
}
