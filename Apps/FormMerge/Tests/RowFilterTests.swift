import XCTest
@testable import FormMerge

/// Synthetic rows only. Every name and value is invented.
final class RowFilterTests: XCTestCase {
    private let rows = [
        RowItem(id: 1, values: ["Ana", "Müller", "12"]),
        RowItem(id: 2, values: ["Bo", "Okafor", "7"]),
        RowItem(id: 3, values: ["Chen", "Lindqvist", "120"]),
        RowItem(id: 4, values: ["Dara", "Okafor", "33"]),
    ]

    private func filter(
        _ query: String = "",
        scope: RowScope = .all,
        problems: Set<Int> = [],
        excluded: Set<Int> = []
    ) -> [Int] {
        RowFilter.matching(rows, query: query, scope: scope, problemRows: problems, excludedRows: excluded).map(\.id)
    }

    // MARK: Query

    func testEmptyQueryReturnsAllRowsInOrder() {
        XCTAssertEqual(filter(), [1, 2, 3, 4])
    }

    func testWhitespaceOnlyQueryReturnsAllRows() {
        XCTAssertEqual(filter("   \t "), [1, 2, 3, 4])
    }

    func testNumberQueryMatchesRowIdAndCellContents() {
        // Row 3 matches by id. Row 4 matches because its cell "33" contains "3".
        XCTAssertEqual(filter("3"), [3, 4])
    }

    func testNumberQueryMatchesRowIdAndCellContentsInOtherRows() {
        // Row 2 matches by id only (its cells are "Bo", "Okafor", "7"). Rows 1 and 3 match through "12" and "120".
        XCTAssertEqual(filter("2"), [1, 2, 3])
    }

    func testNumberQueryMatchesCellContentWhenIdDiffers() {
        XCTAssertEqual(filter("120"), [3])
    }

    func testTextQueryMatchesAcrossAnyColumn() {
        XCTAssertEqual(filter("okafor"), [2, 4])
        XCTAssertEqual(filter("Lindq"), [3])
    }

    func testTextQueryIsCaseInsensitive() {
        XCTAssertEqual(filter("ANA"), [1])
        XCTAssertEqual(filter("okAFOR"), [2, 4])
    }

    func testTextQueryIsDiacriticInsensitive() {
        XCTAssertEqual(filter("muller"), [1])
        XCTAssertEqual(filter("Müller"), [1])
    }

    func testQueryIsTrimmedBeforeMatching() {
        XCTAssertEqual(filter("  Chen  "), [3])
    }

    func testNoMatchReturnsEmpty() {
        XCTAssertEqual(filter("zzz"), [])
    }

    func testNonMatchingNumberReturnsEmpty() {
        XCTAssertEqual(filter("999"), [])
    }

    // MARK: Scope

    func testProblemsScopeKeepsOnlyProblemRows() {
        XCTAssertEqual(filter(scope: .problems, problems: [2, 4]), [2, 4])
    }

    func testProblemsScopeWithoutProblemsIsEmpty() {
        XCTAssertEqual(filter(scope: .problems), [])
    }

    func testExcludedScopeKeepsOnlyExcludedRows() {
        XCTAssertEqual(filter(scope: .excluded, excluded: [3]), [3])
    }

    func testAllScopeIgnoresProblemsAndExclusions() {
        XCTAssertEqual(filter(scope: .all, problems: [1], excluded: [2]), [1, 2, 3, 4])
    }

    // MARK: Scope combined with query

    func testProblemsScopeCombinedWithQuery() {
        XCTAssertEqual(filter("okafor", scope: .problems, problems: [2, 3]), [2])
    }

    func testExcludedScopeCombinedWithQuery() {
        XCTAssertEqual(filter("okafor", scope: .excluded, excluded: [1, 2]), [2])
    }

    func testQueryMatchingOutsideScopeIsEmpty() {
        XCTAssertEqual(filter("Ana", scope: .excluded, excluded: [2, 3]), [])
    }

    func testNumberQueryCombinedWithScope() {
        XCTAssertEqual(filter("3", scope: .problems, problems: [1, 3]), [3])
    }

    // MARK: Accessibility summary

    func testSummaryForIncludedRowWithoutProblemsOrProof() {
        XCTAssertEqual(
            RowFilter.accessibilitySummary(row: 5, isIncluded: true, hasProblems: false, isOnProof: false),
            "Row 5, included"
        )
    }

    func testSummaryForExcludedRowWithProblems() {
        XCTAssertEqual(
            RowFilter.accessibilitySummary(row: 5, isIncluded: false, hasProblems: true, isOnProof: false),
            "Row 5, excluded, has problems"
        )
    }

    func testSummaryForIncludedRowOnProof() {
        XCTAssertEqual(
            RowFilter.accessibilitySummary(row: 5, isIncluded: true, hasProblems: false, isOnProof: true),
            "Row 5, included, on the proof"
        )
    }

    func testSummaryWithEveryFlag() {
        XCTAssertEqual(
            RowFilter.accessibilitySummary(row: 12, isIncluded: false, hasProblems: true, isOnProof: true),
            "Row 12, excluded, has problems, on the proof"
        )
    }

    func testScopeTitles() {
        XCTAssertEqual(RowScope.allCases.map(\.title), ["All", "Problems", "Excluded"])
        XCTAssertEqual(RowScope.allCases.map(\.id), ["all", "problems", "excluded"])
    }
}
