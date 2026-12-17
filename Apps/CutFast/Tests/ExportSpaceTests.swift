import XCTest
import Foundation
@testable import CutFast

final class ExportSpaceTests: XCTestCase {
    private let margin = ExportSpace.fixedMargin

    func testEstimateIsProportionalToClipShareWithHeadroomForTwoCopies() {
        let estimate = ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: 10, length: 5)
        XCTAssertEqual(estimate, Int64((500_000 * 2 * 1.1).rounded(.up)) + margin)
    }

    func testLengthLongerThanDurationClampsToWholeSource() {
        let estimate = ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: 10, length: 20)
        XCTAssertEqual(estimate, Int64((1_000_000 * 2 * 1.1).rounded(.up)) + margin)
    }

    func testZeroOrNegativeSourceBytesGiveOnlyTheMargin() {
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 0, duration: 10, length: 5), margin)
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: -1, duration: 10, length: 5), margin)
    }

    func testZeroOrNegativeDurationGivesOnlyTheMargin() {
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: 0, length: 5), margin)
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: -3, length: 5), margin)
    }

    func testZeroOrNegativeLengthGivesOnlyTheMargin() {
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: 10, length: 0), margin)
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: 10, length: -2), margin)
    }

    func testNonFiniteDurationOrLengthGivesOnlyTheMargin() {
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: .nan, length: 5), margin)
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: .infinity, length: 5), margin)
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: 10, length: .nan), margin)
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: 1_000_000, duration: 10, length: .infinity), margin)
    }

    func testHugeSourceClampsInsteadOfOverflowing() {
        XCTAssertEqual(ExportSpace.estimateBytes(sourceBytes: Int.max, duration: 10, length: 10), Int64.max)
    }

    func testCheckSucceedsWhenAvailableEqualsRequired() {
        guard case .success = ExportSpace.check(required: 100, available: 100) else {
            return XCTFail("equal space should pass")
        }
    }

    func testCheckFailsOneByteShortWithBothValues() {
        let result = ExportSpace.check(required: 100, available: 99)
        guard case .failure(let error) = result else {
            return XCTFail("one byte short should fail")
        }
        XCTAssertEqual(error, ExportSpaceError(required: 100, available: 99))
        XCTAssertEqual(error.required, 100)
        XCTAssertEqual(error.available, 99)
    }

    func testUnknownAvailableSpaceSucceeds() {
        guard case .success = ExportSpace.check(required: Int64.max, available: nil) else {
            return XCTFail("unknown free space should not block export")
        }
    }

    func testMessageNamesRequiredAndAvailableSizes() {
        let required: Int64 = 3_500_000_000
        let available: Int64 = 1_200_000_000
        let message = ExportSpaceError(required: required, available: available).message
        let needed = ByteCountFormatter.string(fromByteCount: required, countStyle: .file)
        let free = ByteCountFormatter.string(fromByteCount: available, countStyle: .file)
        XCTAssertTrue(message.contains(needed), message)
        XCTAssertTrue(message.contains(free), message)
    }
}
