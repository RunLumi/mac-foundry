import XCTest
import FoundryDocuments
@testable import PrintPreflight

final class FindingGroupsTests: XCTestCase {
    // Interleaved files: a.pdf, b.pdf, c.pdf (info only).
    private let findings = [
        PreflightFinding(level: .warning, file: "a.pdf", page: 1, message: "one"),
        PreflightFinding(level: .info, file: "b.pdf", page: nil, message: "info b"),
        PreflightFinding(level: .review, file: "a.pdf", page: 2, message: "two"),
        PreflightFinding(level: .info, file: "c.pdf", page: nil, message: "info c"),
        PreflightFinding(level: .review, file: "b.pdf", page: nil, message: "review b"),
        PreflightFinding(level: .review, file: "a.pdf", page: 3, message: "three"),
        PreflightFinding(level: .info, file: "a.pdf", page: nil, message: "info a")
    ]

    func testGroupsKeepFirstAppearanceOrderAndFindingOrder() {
        let groups = FindingGroups.group(findings, hideInfo: false)
        XCTAssertEqual(groups.map(\.file), ["a.pdf", "b.pdf", "c.pdf"])
        XCTAssertEqual(groups[0].findings.map(\.message), ["one", "two", "three", "info a"])
        XCTAssertEqual(groups[1].findings.map(\.message), ["info b", "review b"])
    }

    func testCountsCoverAllFindingsIncludingHiddenInfo() {
        let hidden = FindingGroups.group(findings, hideInfo: true)
        XCTAssertEqual(hidden[0].warnings, 1)
        XCTAssertEqual(hidden[0].reviews, 2)
        XCTAssertEqual(hidden[1].reviews, 1)
    }

    func testHideInfoRemovesRowsButKeepsEmptyGroup() {
        let groups = FindingGroups.group(findings, hideInfo: true)
        XCTAssertEqual(groups.map(\.file), ["a.pdf", "b.pdf", "c.pdf"])
        XCTAssertEqual(groups[0].findings.map(\.message), ["one", "two", "three"])
        XCTAssertEqual(groups[1].findings.map(\.message), ["review b"])
        XCTAssertTrue(groups[2].findings.isEmpty)
        XCTAssertEqual(groups[2].warnings, 0)
        XCTAssertEqual(groups[2].reviews, 0)
    }

    func testHeader() {
        let group = FindingGroups.group(findings, hideInfo: false)[0]
        let header = FindingGroups.header(group)
        XCTAssertEqual(header, "a.pdf — Warnings: 1 · To review: 2")
    }

    func testSummary() {
        let summary = FindingGroups.summary(findings)
        XCTAssertEqual(summary, "Files: 3 · Warnings: 1 · To review: 3")
    }

    func testSentenceWithPage() {
        let finding = PreflightFinding(level: .warning, file: "Flyer.pdf", page: 1,
                                       message: "Effective bleed box does not extend by 3.0 mm on all sides.")
        XCTAssertEqual(FindingGroups.sentence(finding),
                       "Warning. Flyer.pdf, page 1. Effective bleed box does not extend by 3.0 mm on all sides.")
    }

    func testSentenceWithoutPage() {
        let finding = PreflightFinding(level: .info, file: "Flyer.pdf", page: nil, message: "2 pages; geometric checks only.")
        XCTAssertEqual(FindingGroups.sentence(finding), "Info. Flyer.pdf. 2 pages; geometric checks only.")
    }

    func testLevelSymbols() {
        XCTAssertEqual(PreflightFinding.Level.warning.symbol, "exclamationmark.triangle.fill")
        XCTAssertEqual(PreflightFinding.Level.review.symbol, "eye")
        XCTAssertEqual(PreflightFinding.Level.info.symbol, "info.circle")
    }
}
