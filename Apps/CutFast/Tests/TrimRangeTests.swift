import XCTest
@testable import CutFast

final class TrimRangeTests: XCTestCase {
    func testWholeVideoSpansDuration() {
        let range = TrimRange.whole(duration: 10)
        XCTAssertEqual(range.start, 0)
        XCTAssertEqual(range.end, 10)
        XCTAssertEqual(range.duration, 10)
    }

    func testMarkingStartInsideKeepsEnd() {
        let range = TrimRange.whole(duration: 10).marking(start: 2.5)
        XCTAssertEqual(range.start, 2.5)
        XCTAssertEqual(range.end, 10)
    }

    func testMarkingStartBeforeZeroClampsToZero() {
        let range = TrimRange.whole(duration: 10).marking(end: 6).marking(start: -4)
        XCTAssertEqual(range.start, 0)
        XCTAssertEqual(range.end, 6)
    }

    func testMarkingStartAfterDurationClampsToDuration() {
        let range = TrimRange(start: 0, end: 5, duration: 10).marking(start: 42)
        XCTAssertEqual(range.start, 10)
        XCTAssertEqual(range.end, 10, "a start at the duration moves the end to the duration too")
    }

    func testMarkingStartAtOrAfterEndMovesEndToDuration() {
        let atEnd = TrimRange(start: 0, end: 4, duration: 10).marking(start: 4)
        XCTAssertEqual(atEnd.start, 4)
        XCTAssertEqual(atEnd.end, 10)

        let afterEnd = TrimRange(start: 0, end: 4, duration: 10).marking(start: 7)
        XCTAssertEqual(afterEnd.start, 7)
        XCTAssertEqual(afterEnd.end, 10)
    }

    func testMarkingEndBeforeOrAtStartMovesStartToZero() {
        let before = TrimRange(start: 3, end: 10, duration: 10).marking(end: 2)
        XCTAssertEqual(before.start, 0)
        XCTAssertEqual(before.end, 2)

        let atStart = TrimRange(start: 3, end: 10, duration: 10).marking(end: 3)
        XCTAssertEqual(atStart.start, 0)
        XCTAssertEqual(atStart.end, 3)
    }

    func testMarkingEndAfterDurationClampsToDuration() {
        let range = TrimRange(start: 1, end: 2, duration: 10).marking(end: 99)
        XCTAssertEqual(range.start, 1)
        XCTAssertEqual(range.end, 10)
    }

    func testNonFiniteMarksAreIgnored() {
        let range = TrimRange(start: 2, end: 6, duration: 10)
        XCTAssertEqual(range.marking(start: .nan), range)
        XCTAssertEqual(range.marking(start: .infinity), range)
        XCTAssertEqual(range.marking(end: .nan), range)
        XCTAssertEqual(range.marking(end: -.infinity), range)
    }

    func testLengthIsNeverNegative() {
        XCTAssertEqual(TrimRange(start: 2, end: 7.5, duration: 10).length, 5.5, accuracy: 1e-9)
        XCTAssertEqual(TrimRange(start: 7, end: 2, duration: 10).length, 0)
    }

    func testCanExportBoundaries() {
        XCTAssertTrue(TrimRange(start: 0, end: 0.1, duration: 10).canExport, "exactly 0.1 s is allowed")
        XCTAssertFalse(TrimRange(start: 0, end: 0.0999, duration: 10).canExport, "just under 0.1 s is refused")
        XCTAssertTrue(TrimRange(start: 0, end: 10, duration: 10).canExport, "the whole video can be exported")
        XCTAssertFalse(TrimRange(start: 0, end: 10.5, duration: 10).canExport, "an end past the duration is refused")
        XCTAssertFalse(TrimRange(start: -1, end: 5, duration: 10).canExport, "a negative start is refused")
        XCTAssertFalse(TrimRange(start: .nan, end: 5, duration: 10).canExport)
        XCTAssertFalse(TrimRange(start: 1, end: .nan, duration: 10).canExport)
        XCTAssertFalse(TrimRange(start: 6, end: 2, duration: 10).canExport, "an end before the start is refused")
    }
}
