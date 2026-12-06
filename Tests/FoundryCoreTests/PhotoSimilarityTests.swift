import XCTest
@testable import FoundryCore

final class PhotoSimilarityTests: XCTestCase {
    func testFingerprintDistance() {
        XCTAssertEqual(PhotoSimilarity.distance(0, 0), 0)
        XCTAssertEqual(PhotoSimilarity.distance(0, UInt64.max), 64)
        XCTAssertEqual(PhotoSimilarity.distance(0b1101, 0b0100), 2)
    }
}
