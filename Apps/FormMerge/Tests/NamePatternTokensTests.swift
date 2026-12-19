import XCTest
import FoundryMerge
@testable import FormMerge

final class NamePatternTokensTests: XCTestCase {
    func testInsertingIntoEmptyPatternUsesTokenAlone() {
        XCTAssertEqual(NamePatternTokens.inserting("{Last}", into: ""), "{Last}")
    }

    func testWhitespaceOnlyPatternUsesTokenAlone() {
        XCTAssertEqual(NamePatternTokens.inserting("{Last}", into: "   "), "{Last}")
    }

    func testInsertingAfterColumnAddsSeparator() {
        XCTAssertEqual(NamePatternTokens.inserting("{Last}", into: "{First}"), "{First} - {Last}")
    }

    func testTrailingSeparatorIsNotDoubled() {
        XCTAssertEqual(NamePatternTokens.inserting("{Last}", into: "{First} - "), "{First} - {Last}")
    }

    func testTrailingUnderscoreJoinsDirectly() {
        XCTAssertEqual(NamePatternTokens.inserting("{Last}", into: "{First}_"), "{First}_{Last}")
    }

    func testTrailingDotJoinsDirectly() {
        XCTAssertEqual(NamePatternTokens.inserting("{row}", into: "Form."), "Form.{row}")
    }

    func testTrailingWhitespaceIsTrimmedBeforeSeparator() {
        XCTAssertEqual(NamePatternTokens.inserting("{row}", into: "Cert   "), "Cert - {row}")
    }

    func testTrailingDashWithoutSpaceGetsOneSpace() {
        XCTAssertEqual(NamePatternTokens.inserting("{row}", into: "Cert-"), "Cert- {row}")
    }

    func testInsertableColumnsDeduplicatesInFirstOccurrenceOrder() {
        XCTAssertEqual(NamePatternTokens.insertableColumns(["Last", "First", "Last", "First", "Age"]),
                       ["Last", "First", "Age"])
    }

    func testInsertableColumnsExcludesBracesEmptyAndBlankHeaders() {
        let headers = ["Last", "Bad{Name", "Other}", "", "   ", "{x}", "First"]
        XCTAssertEqual(NamePatternTokens.insertableColumns(headers), ["Last", "First"])
    }

    func testInsertableColumnsExcludesRowNamedColumn() {
        XCTAssertEqual(NamePatternTokens.insertableColumns(["row", " Row ", "Last"]), ["Last"])
    }

    func testInsertableColumnsOfNoHeadersIsEmpty() {
        XCTAssertEqual(NamePatternTokens.insertableColumns([]), [])
    }

    func testTokenWrapsColumnInBraces() {
        XCTAssertEqual(NamePatternTokens.token(for: "Last Name"), "{Last Name}")
    }

    func testRowTokenIsReadAsRowNumberByEngine() {
        XCTAssertEqual(NamePatternTokens.rowToken, "{row}")
        XCTAssertEqual(NamePattern(NamePatternTokens.rowToken).parts, [.rowNumber])
    }

    func testInsertedTokensRoundTripThroughEngine() {
        let withRow = NamePatternTokens.inserting(NamePatternTokens.rowToken, into: "Form")
        let pattern = NamePatternTokens.inserting(NamePatternTokens.token(for: "Last"), into: withRow)
        XCTAssertEqual(NamePattern(pattern).parts, [.literal("Form - "), .rowNumber, .literal(" - "), .column("Last")])
    }
}
