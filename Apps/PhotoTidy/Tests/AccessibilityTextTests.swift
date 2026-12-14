import Foundation
import XCTest
@testable import PhotoTidy

final class AccessibilityTextTests: XCTestCase {
    func testGroupSentenceContainsCountAndRedundantSize() {
        let text = AccessibilityText.group(fileCount: 2, redundantBytes: 3_250_000)
        XCTAssertTrue(text.contains("2"))
        XCTAssertTrue(text.contains("matching files"))
        XCTAssertTrue(text.contains("redundant"))
        XCTAssertTrue(text.contains("MB"))
    }

    func testPairSentenceContainsNamesLowercaseBandAndDistance() {
        let text = AccessibilityText.pair(first: "IMG_1.jpg", second: "IMG_2.jpg", distance: 4)
        XCTAssertEqual(text, "IMG_1.jpg and IMG_2.jpg, close, fingerprint distance 4")
    }

    func testPairSentenceUsesVeryCloseForSmallDistance() {
        let text = AccessibilityText.pair(first: "A.png", second: "B.png", distance: 1)
        XCTAssertTrue(text.contains("very close"))
        XCTAssertTrue(text.contains("distance 1"))
    }

    func testThumbnailWithSize() {
        let text = AccessibilityText.thumbnail(name: "IMG_1.jpg", size: PixelSize(width: 4032, height: 3024))
        XCTAssertEqual(text, "IMG_1.jpg, 4032 by 3024 pixels")
    }

    func testThumbnailWithoutSizeIsNameOnly() {
        XCTAssertEqual(AccessibilityText.thumbnail(name: "IMG_1.jpg", size: nil), "IMG_1.jpg")
    }
}
