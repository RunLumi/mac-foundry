import XCTest
import FoundryDocuments
@testable import LegalBinder

/// Go to Bates Number: parsing, page arithmetic and the model's jump. Synthetic PDFs only.
@MainActor
final class BatesLookupTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws { folder = try makeFolder() }

    private func plan(_ pages: [Int], start: Int = 1) -> [ExhibitRange] {
        ExhibitRange.plan(names: pages.indices.map { "E\($0)" }, pageCounts: pages, start: start)
    }

    /// Alpha (three pages, SMITH000001–000003) and Beta (one page, SMITH000004), scanned.
    private func scannedBinder() async throws -> BinderModel {
        let model = BinderModel()
        model.add([
            try Fixtures.write(["Alpha one", "Alpha two", "Alpha three"], named: "Alpha.pdf", in: folder),
            try Fixtures.write(["Beta one"], named: "Beta.pdf", in: folder),
        ])
        model.prefix = "SMITH"
        model.scan()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertTrue(model.scanned)
        return model
    }

    // MARK: Parsing

    func testParseAcceptsDigitsAndPrefixedDigits() {
        XCTAssertEqual(BatesLookup.parse("123", prefix: "SMITH"), 123)
        XCTAssertEqual(BatesLookup.parse("SMITH000123", prefix: "SMITH"), 123)
        XCTAssertEqual(BatesLookup.parse("EX-000007", prefix: "EX-"), 7)
    }

    func testParseMatchesThePrefixCaseInsensitively() {
        XCTAssertEqual(BatesLookup.parse("smith123", prefix: "SMITH"), 123)
        XCTAssertEqual(BatesLookup.parse("Smith000123", prefix: "sMiTh"), 123)
    }

    func testParseAcceptsLeadingZeros() {
        XCTAssertEqual(BatesLookup.parse("000123", prefix: "SMITH"), 123)
        XCTAssertEqual(BatesLookup.parse("SMITH000000", prefix: "SMITH"), 0)
    }

    func testParseIgnoresSurroundingWhitespace() {
        XCTAssertEqual(BatesLookup.parse("  SMITH000042 \n", prefix: "SMITH"), 42)
        XCTAssertEqual(BatesLookup.parse("\t 9 ", prefix: "SMITH"), 9)
    }

    func testParseRejectsEmptyInput() {
        XCTAssertNil(BatesLookup.parse("", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("   ", prefix: "SMITH"))
    }

    func testParseRejectsAWrongPrefix() {
        XCTAssertNil(BatesLookup.parse("JONES000123", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("SMITH000123", prefix: "EX-"))
    }

    func testParseRejectsPrefixWithoutDigitsAndNonNumericInput() {
        XCTAssertNil(BatesLookup.parse("SMITH", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("12a", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("abc", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("SMITH 000123", prefix: "SMITH"), "no space between prefix and digits")
        XCTAssertNil(BatesLookup.parse("+5", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("-5", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("\u{0663}", prefix: "SMITH"), "other scripts' numerals are not Bates digits")
    }

    func testParseAcceptsNineDigitsAndRejectsMore() {
        XCTAssertEqual(BatesLookup.parse("123456789", prefix: "SMITH"), 123_456_789)
        XCTAssertNil(BatesLookup.parse("1234567890", prefix: "SMITH"))
        XCTAssertNil(BatesLookup.parse("SMITH1234567890", prefix: "SMITH"))
    }

    func testDigitsOnlyInputWinsOverANumericPrefix() {
        XCTAssertEqual(BatesLookup.parse("202600012", prefix: "2026"), 202_600_012)
        XCTAssertEqual(BatesLookup.parse("202600012", prefix: ""), 202_600_012)
    }

    func testEmptyPrefixAcceptsOnlyDigits() {
        XCTAssertEqual(BatesLookup.parse("42", prefix: ""), 42)
        XCTAssertNil(BatesLookup.parse("ABC42", prefix: ""))
    }

    // MARK: Page arithmetic

    func testLocateFindsFirstAndLastPageOfEachExhibit() {
        let ranges = plan([3, 1, 2], start: 10) // 10–12, 13, 14–15
        XCTAssertEqual(BatesLookup.locate(10, in: ranges), BatesLookup.Location(exhibitIndex: 0, page: 0))
        XCTAssertEqual(BatesLookup.locate(12, in: ranges), BatesLookup.Location(exhibitIndex: 0, page: 2))
        XCTAssertEqual(BatesLookup.locate(13, in: ranges), BatesLookup.Location(exhibitIndex: 1, page: 0))
        XCTAssertEqual(BatesLookup.locate(14, in: ranges), BatesLookup.Location(exhibitIndex: 2, page: 0))
        XCTAssertEqual(BatesLookup.locate(15, in: ranges), BatesLookup.Location(exhibitIndex: 2, page: 1))
    }

    func testLocateLeavesNoGapsAndRejectsNumbersOutsideTheBinder() {
        let ranges = plan([2, 3])
        for number in 1...5 {
            XCTAssertNotNil(BatesLookup.locate(number, in: ranges), "\(number)")
        }
        XCTAssertNil(BatesLookup.locate(0, in: ranges))
        XCTAssertNil(BatesLookup.locate(6, in: ranges))
        XCTAssertNil(BatesLookup.locate(-1, in: ranges))
        XCTAssertNil(BatesLookup.locate(1, in: []))
    }

    func testReverseMappingRoundTripsEveryPage() {
        let ranges = plan([3, 1, 2], start: 10)
        for (index, range) in ranges.enumerated() {
            for page in 0..<range.pages {
                let number = BatesLookup.number(exhibitIndex: index, page: page, in: ranges)
                XCTAssertEqual(number, range.firstNumber + page)
                XCTAssertEqual(number.flatMap { BatesLookup.locate($0, in: ranges) },
                               BatesLookup.Location(exhibitIndex: index, page: page))
            }
        }
    }

    func testReverseMappingRejectsOutOfRangeExhibitAndPage() {
        let ranges = plan([2])
        XCTAssertNil(BatesLookup.number(exhibitIndex: 1, page: 0, in: ranges))
        XCTAssertNil(BatesLookup.number(exhibitIndex: -1, page: 0, in: ranges))
        XCTAssertNil(BatesLookup.number(exhibitIndex: 0, page: 2, in: ranges))
        XCTAssertNil(BatesLookup.number(exhibitIndex: 0, page: -1, in: ranges))
    }

    // MARK: Model

    func testGoToBatesSelectsExhibitAndPage() async throws {
        let model = try await scannedBinder()
        let alpha = model.exhibits[0].id, beta = model.exhibits[1].id
        XCTAssertNil(model.goToBates("SMITH000002"))
        XCTAssertEqual(model.selection, alpha)
        XCTAssertEqual(model.focusedPage, 1)
        XCTAssertNil(model.goToBates("4"))
        XCTAssertEqual(model.selection, beta)
        XCTAssertEqual(model.focusedPage, 0)
        XCTAssertNil(model.goToBates("  smith000001 "))
        XCTAssertEqual(model.selection, alpha)
        XCTAssertEqual(model.focusedPage, 0)
    }

    func testGoToBatesReportsEachKindOfProblemAndKeepsTheCurrentPage() async throws {
        let unscanned = BinderModel()
        unscanned.add([try Fixtures.write(["x"], named: "Solo.pdf", in: folder)])
        XCTAssertEqual(unscanned.goToBates("1"), "Scan first to plan Bates numbers.")

        let model = try await scannedBinder()
        model.selection = model.exhibits[1].id
        model.focusedPage = 0
        XCTAssertEqual(model.goToBates("JONES000002"), "Enter a Bates number such as SMITH000001.")
        XCTAssertEqual(model.goToBates(""), "Enter a Bates number such as SMITH000001.")
        XCTAssertEqual(model.goToBates("SMITH000005"), "SMITH000005 is outside this binder (SMITH000001 – SMITH000004).")
        XCTAssertEqual(model.goToBates("0"), "0 is outside this binder (SMITH000001 – SMITH000004).")
        XCTAssertEqual(model.selection, model.exhibits[1].id, "a failed lookup moves nothing")
        XCTAssertEqual(model.focusedPage, 0)
    }

    func testCurrentBatesFollowsTheFocusedPage() async throws {
        let model = try await scannedBinder()
        XCTAssertEqual(model.currentBates, "SMITH000001")
        model.focusedPage = 2
        XCTAssertEqual(model.currentBates, "SMITH000003")
        model.focusedPage = 3
        XCTAssertNil(model.currentBates, "past the last page of the exhibit")
        model.selection = model.exhibits[1].id
        model.focusedPage = 0
        XCTAssertEqual(model.currentBates, "SMITH000004")
        model.selection = nil
        XCTAssertNil(model.currentBates)
    }

    func testCurrentBatesIsNilBeforeAScan() throws {
        let model = BinderModel()
        model.add([try Fixtures.write(["a"], named: "Solo.pdf", in: folder)])
        XCTAssertNil(model.currentBates)
    }

    func testOpenFindingsCountsPerExhibitAndFollowsReview() async throws {
        let model = BinderModel()
        model.add([
            try Fixtures.write(["Clean", "Ref \(Fixtures.ssn) filed"], named: "Alpha.pdf", in: folder),
            try Fixtures.write([nil], named: "Beta.pdf", in: folder),
            try Fixtures.write(["Clean"], named: "Gamma.pdf", in: folder),
        ])
        model.scan()
        await settle { model.busy }
        let alpha = model.exhibits[0].id, beta = model.exhibits[1].id, gamma = model.exhibits[2].id
        XCTAssertEqual(model.openFindings(for: alpha), 1)
        XCTAssertEqual(model.openFindings(for: beta), 1)
        XCTAssertEqual(model.openFindings(for: gamma), 0)
        XCTAssertEqual(model.openFindings(for: UUID()), 0)
        model.toggleReviewed(model.findings[0])
        XCTAssertEqual(model.openFindings(for: alpha), 0)
        XCTAssertEqual(model.openFindings(for: beta), 1)
        XCTAssertEqual(model.openFindings, 1, "the binder total follows the per-exhibit count")
    }
}
