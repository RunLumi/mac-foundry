import XCTest
@testable import ClipFlow

final class ClipTrimTests: XCTestCase {
    func testRemovesTrailingNewline() {
        XCTAssertEqual(ClipTrim.trimmed("hello\n"), "hello")
    }

    func testRemovesLeadingSpacesAndTabs() {
        XCTAssertEqual(ClipTrim.trimmed("  \thello"), "hello")
    }

    func testRemovesTrailingSpacesTabsAndCarriageReturns() {
        XCTAssertEqual(ClipTrim.trimmed("hello \t\r\n"), "hello")
    }

    func testKeepsInnerNewlinesAndSpacingUnchanged() {
        XCTAssertEqual(ClipTrim.trimmed("\n a\n  b  \t\n"), "a\n  b")
    }

    func testNothingToTrimReturnsNil() {
        XCTAssertNil(ClipTrim.trimmed("hello"))
        XCTAssertNil(ClipTrim.trimmed("a b\nc"))
    }

    func testWhitespaceOnlyReturnsNil() {
        XCTAssertNil(ClipTrim.trimmed("  \n\t "))
        XCTAssertNil(ClipTrim.trimmed("\n"))
    }

    func testEmptyTextReturnsNil() {
        XCTAssertNil(ClipTrim.trimmed(""))
    }

    func testEmojiAndCJKArePreserved() {
        XCTAssertEqual(ClipTrim.trimmed("\n 👍🏽 日本語 \n"), "👍🏽 日本語")
        XCTAssertEqual(ClipTrim.trimmed("  中文 ✅\n"), "中文 ✅")
    }
}
