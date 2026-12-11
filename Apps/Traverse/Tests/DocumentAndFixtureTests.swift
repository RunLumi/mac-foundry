import XCTest
import PDFKit
@testable import Traverse

final class DocumentAndFixtureTests: XCTestCase {
    private var fixtures: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Fixtures")
    }

    func testCommittedFixturesGiveTheDocumentedVerdicts() async throws {
        let closes = try TraverseDocument(data: Data(contentsOf: fixtures.appendingPathComponent("harrow-creek.traverse")))
        XCTAssertEqual(try DescriptionCheck.run(closes.text, threshold: closes.threshold).verdict, .closes)

        let typo = try TraverseDocument(data: Data(contentsOf: fixtures.appendingPathComponent("harrow-creek-typo.traverse")))
        let typoCheck = try DescriptionCheck.run(typo.text, threshold: typo.threshold)
        XCTAssertEqual(typoCheck.verdict, .open)
        let suggestions = try await TypoSearch.suggestions(for: typoCheck)
        XCTAssertEqual(suggestions.map(\.callIndex), [3])

        let curve = try TraverseDocument(data: Data(contentsOf: fixtures.appendingPathComponent("curve-incomplete.traverse")))
        let curveCheck = try DescriptionCheck.run(curve.text, threshold: curve.threshold)
        XCTAssertEqual(curveCheck.verdict, .incomplete)
        XCTAssertEqual(Set(curveCheck.parsed.issues.map(\.kind)), [.curveNotPlotted, .malformedBearing])

        let text = try DescriptionImport.text(from: fixtures.appendingPathComponent("harrow-creek.txt"))
        XCTAssertEqual(try DescriptionCheck.run(text, threshold: 10_000).verdict, .closes)
    }

    func testSampleShowsTheTypoSearch() async throws {
        let check = try DescriptionCheck.run(SampleDescription.text, threshold: DescriptionCheck.defaultThreshold)
        XCTAssertEqual(check.verdict, .open)
        let suggestions = try await TypoSearch.suggestions(for: check)
        XCTAssertEqual(suggestions.first?.callIndex, 3)
    }

    func testDocumentRoundTrip() throws {
        let document = TraverseDocument(text: Fixtures.rectangle, threshold: 5_000)
        let reread = try TraverseDocument(data: document.encoded())
        XCTAssertEqual(reread.text, Fixtures.rectangle)
        XCTAssertEqual(reread.threshold, 5_000)
    }

    func testDocumentRejectsDamagedNewerAndOutOfRangeFiles() {
        XCTAssertThrowsError(try TraverseDocument(data: Data("not json".utf8)))
        XCTAssertThrowsError(try TraverseDocument(data: Data(#"{"version":2,"text":"","threshold":10000}"#.utf8))) { error in
            XCTAssertEqual(error as? TraverseDocument.Failure, .newerVersion)
        }
        XCTAssertThrowsError(try TraverseDocument(data: Data(#"{"version":1,"text":"","threshold":0}"#.utf8)))
        XCTAssertThrowsError(try TraverseDocument(data: Data(#"{"version":1,"text":"","threshold":1e400}"#.utf8)))
    }

    func testIncompleteReportStatesClosureWasNotChecked() throws {
        let curve = try TraverseDocument(data: Data(contentsOf: fixtures.appendingPathComponent("curve-incomplete.traverse")))
        let check = try DescriptionCheck.run(curve.text, threshold: curve.threshold)
        let data = try ClosureReport.pdfData(for: check, title: "Curve", source: curve.text)
        XCTAssertTrue(try ClosureReport.verify(pdf: data, check: check))
        let text = try XCTUnwrap(PDFDocument(data: data)?.string)
        XCTAssertTrue(text.contains("Closure was not checked"))
        XCTAssertFalse(text.contains("Closure error"), "no closure figures for an unchecked description")
    }

    func testLongDescriptionPaginatesAndStaysVerifiable() throws {
        var text = "Beginning at a pin;"
        for _ in 0..<60 { text += " thence N 45°00'00\" E 10 feet; thence S 45°00'00\" W 10 feet;" }
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        let data = try ClosureReport.pdfData(for: check, title: "Long", source: text)
        XCTAssertGreaterThan(PDFDocument(data: data)?.pageCount ?? 0, 1)
        XCTAssertTrue(try ClosureReport.verify(pdf: data, check: check))
    }

    func testSurveyNumberFormattingIgnoresRegion() {
        XCTAssertEqual(Format.ratio(10_000), "1:10,000")
        XCTAssertEqual(Format.threshold(15_000), "1:15,000")
        XCTAssertEqual(Format.squareFeet(162_410.4), "162,410 sq ft")
        XCTAssertEqual(Format.ratio(nil), "exact")
    }

    @MainActor
    func testSessionLabelsAndCaretLookup() throws {
        let session = CheckSession()
        let parsed = try DescriptionParser.parse(Fixtures.harrowCreek)
        session.update(text: Fixtures.harrowCreek, threshold: 10_000)
        let expectation = expectation(description: "check lands")
        Task { @MainActor in
            while session.check == nil { try? await Task.sleep(for: .milliseconds(10)) }
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 5)
        XCTAssertEqual(session.label(for: 0), "T1")
        XCTAssertEqual(session.label(for: 1), "1")
        XCTAssertEqual(session.callIndex(containing: parsed.calls[2].range.location + 1), 2)
        session.selectNext(); session.selectNext()
        XCTAssertEqual(session.selectedCall, 1)
        session.selectPrevious(); session.selectPrevious()
        XCTAssertEqual(session.selectedCall, 0)
    }
}
