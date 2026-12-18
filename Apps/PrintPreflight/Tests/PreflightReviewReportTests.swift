import XCTest
import PDFKit
import FoundryDocuments
@testable import PrintPreflight

final class PreflightReviewReportTests: XCTestCase {
    func testReviewReportIncludesJobProfileCoverageAndFindings() throws {
        let findings = [
            PreflightFinding(level: .warning, file: "Synthetic-Flyer.pdf", page: 1,
                             message: "Effective bleed box does not extend by 3.0 mm on all sides."),
            PreflightFinding(level: .review, file: "Synthetic-Flyer.pdf", page: nil,
                             message: "NOT CHECKED: actual artwork bleed, RGB/CMYK, ink coverage, spot colors, fonts, image DPI, overprint, PDF/X.")
        ]
        let data = try PreflightReviewReport.make(
            client: "Synthetic job",
            criteria: "Minimum bleed: 3 mm; target trim: 210 × 297 mm",
            findings: findings
        )
        let document = try XCTUnwrap(PDFDocument(data: data))
        let text = document.string ?? ""

        XCTAssertGreaterThan(document.pageCount, 0)
        XCTAssertTrue(text.contains("Job: Synthetic job"))
        XCTAssertTrue(text.contains("Minimum bleed: 3 mm; target trim: 210 × 297 mm"))
        XCTAssertTrue(text.contains("NOT print certification"))
        XCTAssertTrue(text.contains("Manual printer approval required"))
        XCTAssertTrue(text.contains("Files: 1 • Warnings: 1 • To review: 1"))
        XCTAssertTrue(text.contains("WARNING | Synthetic-Flyer.pdf p.1"))
        XCTAssertTrue(text.contains("NOT CHECKED: actual artwork bleed"))
        XCTAssertFalse(text.contains("Press-ready certificate"))
    }

    func testReviewReportPrintsMadeTimestampInGivenTimeZone() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let made = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 15, minute: 40)))
        let data = try PreflightReviewReport.make(
            client: "Synthetic job",
            criteria: "Minimum bleed: 3 mm; target trim: any size",
            findings: [],
            made: made,
            timeZone: try XCTUnwrap(TimeZone(identifier: "UTC"))
        )
        let text = try XCTUnwrap(PDFDocument(data: data)).string ?? ""

        XCTAssertTrue(text.contains("Made: 2026-12-18 15:40"))
    }
}
