import PDFKit
import XCTest
@testable import Parity

final class ReportTests: XCTestCase {
    private func brochure() throws -> ProofResult {
        try ProofChecker.check([Fixtures.read("brochure.en-de.xlf")], glossary: Glossary.read(Fixtures.url("terms.en-de.csv")))
    }

    func testVerdictLevelsAndHeadlines() {
        XCTAssertEqual(Verdict(errors: 1, checks: 0, style: 0).headline, "1 error to fix")
        XCTAssertEqual(Verdict(errors: 3, checks: 2, style: 0).level, .blocked)
        XCTAssertEqual(Verdict(errors: 0, checks: 2, style: 1).headline, "No errors · 2 to check")
        XCTAssertEqual(Verdict(errors: 0, checks: 0, style: 2).headline, "Ready to deliver · 2 style notes")
        XCTAssertEqual(Verdict(errors: 0, checks: 0, style: 0).level, .clean)
    }

    func testDismissedFindingsLeaveTheOpenCountButStayInTheReport() throws {
        let result = try brochure()
        let errors = result.findings.filter { $0.severity == .error }
        let report = QAReport(result: result, dismissed: Set(errors.map(\.id)), date: .now)
        XCTAssertEqual(report.verdict.level, .review)
        XCTAssertEqual(report.count(.error, open: false), 4)
        XCTAssertTrue(report.summaryLine.contains("4 marked not an error"), report.summaryLine)
        let csv = String(decoding: report.csv(), as: UTF8.self)
        XCTAssertEqual(csv.components(separatedBy: "Not an error").count - 1, 4)
    }

    func testCSVHasEveryFindingQuotedSafely() throws {
        let result = try brochure()
        let data = QAReport(result: result, dismissed: [], date: .now).csv()
        XCTAssertTrue(data.starts(with: [0xEF, 0xBB, 0xBF]), "UTF-8 byte-order mark for Excel")
        let csv = String(decoding: data.dropFirst(3), as: UTF8.self)
        let lines = csv.components(separatedBy: "\r\n").filter { !$0.isEmpty }
        XCTAssertEqual(lines.first, "File,Segment,Severity,Check,Issue,Source,Target,Status")
        XCTAssertEqual(QAReport.csvField("a\nb"), "\"a\nb\"", "a lone line feed must be quoted")
        XCTAssertEqual(QAReport.csvField("a\rb"), "\"a\rb\"")
        XCTAssertEqual(lines.count, result.findings.count + 1)
        XCTAssertEqual(QAReport.csvField("a,b"), "\"a,b\"")
        XCTAssertEqual(QAReport.csvField(#"say "x""#), #""say ""x""""#)
        XCTAssertEqual(QAReport.csvField("=SUM(A1)"), "'=SUM(A1)")
        XCTAssertEqual(QAReport.csvField("-1"), "'-1")
        XCTAssertEqual(QAReport.csvField("plain"), "plain")
    }

    func testPDFIsVerifiedAndContainsEveryFinding() throws {
        let report = QAReport(result: try brochure(), dismissed: [], date: Date(timeIntervalSince1970: 0))
        let data = try report.pdf()
        let document = try XCTUnwrap(PDFDocument(data: data))
        let text = try XCTUnwrap(document.string)
        XCTAssertTrue(text.contains("Parity QA report"))
        XCTAssertTrue(QAReport.squeeze(text).contains(QAReport.squeeze("4 errors to fix")))
        XCTAssertTrue(text.contains("terms.en-de.csv"))
    }

    func testLongReportsPaginate() throws {
        let pairs = (0..<400).map { ("Order \($0) units.", Optional("Bestellen Sie \($0 + 1) Einheiten.")) }
        let result = try ProofChecker.check([XLIFFReader().parse(Fixtures.xliff12(pairs), name: "long.xlf")])
        let data = try QAReport(result: result, dismissed: [], date: .now).pdf()
        XCTAssertGreaterThan(try XCTUnwrap(PDFDocument(data: data)).pageCount, 5)
    }

    func testCleanReport() throws {
        let result = try ProofChecker.check([Fixtures.read("manual.en-fr.xlf")])
        let report = QAReport(result: result, dismissed: [], date: .now)
        let text = try XCTUnwrap(PDFDocument(data: try report.pdf())?.string)
        XCTAssertTrue(text.contains("No findings."))
        XCTAssertTrue(text.contains("1 locked units skipped") || text.contains("locked units skipped"))
    }

    func testVerificationRejectsAPDFWithoutTheFindings() throws {
        let report = QAReport(result: try brochure(), dismissed: [], date: .now)
        let other = QAReport.render(NSAttributedString(string: report.summaryLine)).data
        XCTAssertThrowsError(try report.verify(other)) {
            guard case QAReport.ExportError.verificationFailed(let why) = $0 else { return XCTFail("\($0)") }
            XCTAssertTrue(why.contains("Segment"))
        }
        XCTAssertThrowsError(try report.verify(Data("not a pdf".utf8)))
        XCTAssertThrowsError(try report.verify(QAReport.render(NSAttributedString(string: "nothing")).data))
        XCTAssertNotNil(QAReport.ExportError.verificationFailed("x").errorDescription)
        XCTAssertNotNil(QAReport.ExportError.verificationFailed("x").recoverySuggestion)
    }

    func testVerificationNeedsEveryFindingInOrderNotJustRepeatedText() throws {
        let result = try ProofChecker.check([XLIFFReader().parse(Fixtures.xliff12([("One thing", ""), ("Two things", "")]), name: "u.xlf")])
        let report = QAReport(result: result, dismissed: [], date: .now)
        let onlyFirst = NSMutableAttributedString(string: report.summaryLine + "\n" + report.header(result.findings[0]) + "\n" + result.findings[0].detail + "\n" + result.findings[1].detail)
        XCTAssertThrowsError(try report.verify(QAReport.render(onlyFirst).data))
        XCTAssertNoThrow(try report.pdf())
    }

    func testRenderReportsTruncationAndClipShortensHugeSegments() {
        let long = NSAttributedString(string: String(repeating: "line\n", count: 400))
        let original = QAReport.render(long)
        XCTAssertTrue(original.complete)
        XCTAssertEqual(QAReport.clip("short"), "short")
        XCTAssertTrue(QAReport.clip(String(repeating: "a", count: 2_100)).hasSuffix("… (100 more characters)"))
    }
}
