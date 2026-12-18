import Foundation
import XCTest
@testable import PhotoTidy

final class ScanSummaryTests: XCTestCase {
    func testSimilarWithNoPairs() {
        XCTAssertEqual(
            ScanSummary.similar(examined: 12, skipped: 1, pairs: 0, truncated: false),
            "12 examined · 1 skipped · 0 candidate pairs"
        )
    }

    func testSimilarWithOneCandidatePairUsesSingular() {
        XCTAssertEqual(
            ScanSummary.similar(examined: 12, skipped: 1, pairs: 1, truncated: false),
            "12 examined · 1 skipped · 1 candidate pair"
        )
    }

    func testSimilarWithTwoCandidatePairsUsesPlural() {
        XCTAssertEqual(
            ScanSummary.similar(examined: 12, skipped: 1, pairs: 2, truncated: false),
            "12 examined · 1 skipped · 2 candidate pairs"
        )
    }

    func testSimilarAppendsTruncatedSuffixWhenTruncated() {
        XCTAssertEqual(
            ScanSummary.similar(examined: 12, skipped: 1, pairs: 2, truncated: true),
            "12 examined · 1 skipped · 2 candidate pairs · more matches omitted"
        )
    }

    func testSimilarOmitsTruncatedSuffixWhenNotTruncated() {
        let text = ScanSummary.similar(examined: 5, skipped: 0, pairs: 3, truncated: false)
        XCTAssertFalse(text.contains("more matches omitted"))
    }

    func testSimilarPartsAppearInOrder() {
        let text = ScanSummary.similar(examined: 7, skipped: 2, pairs: 4, truncated: true)
        let examined = try? XCTUnwrap(text.range(of: "7 examined"))
        let skipped = try? XCTUnwrap(text.range(of: "2 skipped"))
        let pairs = try? XCTUnwrap(text.range(of: "4 candidate pairs"))
        let omitted = try? XCTUnwrap(text.range(of: "more matches omitted"))
        XCTAssertNotNil(examined)
        XCTAssertNotNil(skipped)
        XCTAssertNotNil(pairs)
        XCTAssertNotNil(omitted)
        if let examined, let skipped, let pairs, let omitted {
            XCTAssertLessThan(examined.lowerBound, skipped.lowerBound)
            XCTAssertLessThan(skipped.lowerBound, pairs.lowerBound)
            XCTAssertLessThan(pairs.lowerBound, omitted.lowerBound)
        }
    }

    func testExactWithOneGroupUsesSingular() {
        let bytes = ByteCountFormatter.string(fromByteCount: 12_400_000, countStyle: .file)
        XCTAssertEqual(
            ScanSummary.exact(groups: 1, redundantBytes: 12_400_000),
            "1 match group · \(bytes) estimated redundant"
        )
    }

    func testExactWithThreeGroupsUsesPlural() {
        let bytes = ByteCountFormatter.string(fromByteCount: 12_400_000, countStyle: .file)
        XCTAssertEqual(
            ScanSummary.exact(groups: 3, redundantBytes: 12_400_000),
            "3 match groups · \(bytes) estimated redundant"
        )
    }

    func testExactWithZeroGroupsUsesPlural() {
        let text = ScanSummary.exact(groups: 0, redundantBytes: 0)
        XCTAssertTrue(text.hasPrefix("0 match groups · "))
        XCTAssertTrue(text.hasSuffix(" estimated redundant"))
    }

    func testExactFormatsBytesWithFileStyle() {
        let expected = ByteCountFormatter.string(fromByteCount: 1_500_000, countStyle: .file)
        XCTAssertTrue(ScanSummary.exact(groups: 2, redundantBytes: 1_500_000).contains(expected))
        XCTAssertNotEqual(expected, "1500000")
    }
}
