import XCTest
@testable import Parity

/// End to end on the committed sample project: every planted mistake is found, nothing else is.
final class FixtureTests: XCTestCase {
    func testBrochureFindsEveryPlantedMistake() throws {
        let glossary = try Glossary.read(Fixtures.url("terms.en-de.csv"))
        let result = try ProofChecker.check([Fixtures.read("brochure.en-de.xlf")], glossary: glossary)
        let byUnit = Dictionary(grouping: result.findings, by: \.segment.unitID).mapValues { $0.map(\.kind) }
        XCTAssertEqual(byUnit["1"], nil)
        XCTAssertEqual(byUnit["2"], [.numbers])
        XCTAssertEqual(byUnit["3"], [.tags])
        XCTAssertEqual(byUnit["4"], [.links])
        XCTAssertEqual(byUnit["5"], [.untranslated])
        XCTAssertEqual(byUnit["6"], [.inconsistentTarget])
        XCTAssertEqual(byUnit["7"], [.sameAsSource])
        XCTAssertEqual(byUnit["8"], [.endPunctuation])
        XCTAssertEqual(byUnit["9"], [.glossary, .inconsistentTarget])
        XCTAssertEqual(byUnit["10"], [.glossary])
        XCTAssertEqual(byUnit["11"], [.spacing])
        XCTAssertNil(byUnit["13"])
        XCTAssertNil(byUnit["14"])
        let report = QAReport(result: result, dismissed: [], date: .now)
        XCTAssertEqual(report.verdict, Verdict(errors: 4, checks: 5, style: 2))
    }

    func testCleanManualIsReadyToDeliver() throws {
        let result = try ProofChecker.check([Fixtures.read("manual.en-fr.xlf")])
        XCTAssertEqual(result.findings, [])
        XCTAssertEqual(QAReport(result: result, dismissed: [], date: .now).verdict.headline, "Ready to deliver")
    }

    func testHandbookCatchesTransposedDigits() throws {
        let result = try ProofChecker.check([Fixtures.read("handbook.en-es.sdlxliff")])
        XCTAssertEqual(result.findings.map(\.kind), [.numbers])
        XCTAssertEqual(result.findings[0].segment.label, "a1/2")
    }

    func testBundledSampleMatchesTheFixture() throws {
        let bundled = Fixtures.folder.deletingLastPathComponent().appendingPathComponent("Resources/Samples/brochure.en-de.xlf")
        XCTAssertEqual(try Data(contentsOf: bundled), try Data(contentsOf: Fixtures.url("brochure.en-de.xlf")))
    }

    func testOriginalsAreNeverModified() throws {
        let url = Fixtures.url("brochure.en-de.xlf")
        let before = try Data(contentsOf: url)
        let date = try url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
        let result = try ProofChecker.check([XLIFFReader().read(url)])
        _ = try QAReport(result: result, dismissed: [], date: .now).pdf()
        XCTAssertEqual(try Data(contentsOf: url), before)
        XCTAssertEqual(try url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate, date)
    }
}
