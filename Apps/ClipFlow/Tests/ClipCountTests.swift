import XCTest
@testable import ClipFlow

/// English output of the counted phrases. Each helper picks its singular or plural form in code.
final class ClipCountTests: XCTestCase {
    func testCharacterWordAndLineUseSingularForOne() {
        XCTAssertEqual(ClipCount.characters(1), "1 character")
        XCTAssertEqual(ClipCount.words(1), "1 word")
        XCTAssertEqual(ClipCount.lines(1), "1 line")
    }

    func testCharacterWordAndLineUsePluralForOtherCounts() {
        XCTAssertEqual(ClipCount.characters(0), "0 characters")
        XCTAssertEqual(ClipCount.characters(2), "2 characters")
        XCTAssertEqual(ClipCount.words(13), "13 words")
        XCTAssertEqual(ClipCount.lines(3), "3 lines")
    }

    func testCopiedTimesAndLastCopyPhrases() {
        XCTAssertEqual(ClipCount.copiedTimes(1), "Copied 1 time")
        XCTAssertEqual(ClipCount.copiedTimes(4), "Copied 4 times")
        XCTAssertEqual(ClipCount.copiedTimesLastAt(3, time: "3:42 PM"), "Copied 3 times, last at 3:42 PM.")
    }

    func testClearedUnpinnedUsesSingularForOne() {
        XCTAssertEqual(ClipCount.clearedUnpinned(1), "Cleared 1 unpinned item. Pinned items kept.")
        XCTAssertEqual(ClipCount.clearedUnpinned(3), "Cleared 3 unpinned items. Pinned items kept.")
    }

    func testItemsOfLimitAndMinutesLeft() {
        XCTAssertEqual(ClipCount.itemsOfLimit(1), "1 of 100 items")
        XCTAssertEqual(ClipCount.itemsOfLimit(100), "100 of 100 items")
        XCTAssertEqual(ClipCount.minutesLeft(1), "1 minute left")
        XCTAssertEqual(ClipCount.minutesLeft(12), "12 minutes left")
        XCTAssertEqual(ClipCount.shortMinutesLeft(1), "1 min left")
        XCTAssertEqual(ClipCount.shortMinutesLeft(12), "12 min left")
    }

    func testClearAllConfirmationNamesThePinnedCount() {
        XCTAssertEqual(ClipCount.clearAllConfirmation(pinned: 2), "Clear all items, including 2 pinned?")
    }
}
