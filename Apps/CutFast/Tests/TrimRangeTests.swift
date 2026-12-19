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

    func testNudgingStartInsideMovesStart() {
        let range = TrimRange(start: 2, end: 6, duration: 10).nudging(start: 1)
        XCTAssertEqual(range.start, 3, accuracy: 1e-9)
        XCTAssertEqual(range.end, 6)
    }

    func testNudgingStartBelowZeroClampsToZero() {
        let range = TrimRange(start: 0.5, end: 6, duration: 10).nudging(start: -1)
        XCTAssertEqual(range.start, 0)
        XCTAssertEqual(range.end, 6)
    }

    func testNudgingStartAgainstEndStopsAtMinimumLength() {
        let range = TrimRange(start: 2, end: 5, duration: 10).nudging(start: 10)
        XCTAssertEqual(range.start, 4.9, accuracy: 1e-9, "the start stops one minimum length before the end")
        XCTAssertEqual(range.end, 5)
    }

    func testNudgingEndInsideMovesEnd() {
        let range = TrimRange(start: 2, end: 6, duration: 10).nudging(end: -1)
        XCTAssertEqual(range.start, 2)
        XCTAssertEqual(range.end, 5, accuracy: 1e-9)
    }

    func testNudgingEndPastDurationClampsToDuration() {
        let range = TrimRange(start: 2, end: 9.5, duration: 10).nudging(end: 3)
        XCTAssertEqual(range.start, 2)
        XCTAssertEqual(range.end, 10)
    }

    func testNudgingEndAgainstStartStopsAtMinimumLength() {
        let range = TrimRange(start: 2, end: 6, duration: 10).nudging(end: -10)
        XCTAssertEqual(range.start, 2)
        XCTAssertEqual(range.end, 2.1, accuracy: 1e-9, "the end stops one minimum length after the start")
    }

    func testNonFiniteNudgeReturnsSelf() {
        let range = TrimRange(start: 2, end: 6, duration: 10)
        XCTAssertEqual(range.nudging(start: .nan), range)
        XCTAssertEqual(range.nudging(start: .infinity), range)
        XCTAssertEqual(range.nudging(end: -.infinity), range)
        XCTAssertEqual(range.nudging(end: .nan), range)
    }

    func testNudgingNarrowRangeNeverSwapsOrLeavesVideo() {
        let narrow = TrimRange(start: 2, end: 2.05, duration: 10)
        let movedStart = narrow.nudging(start: 5)
        XCTAssertLessThanOrEqual(movedStart.start, movedStart.end)
        XCTAssertTrue((0...10).contains(movedStart.start))
        XCTAssertTrue((0...10).contains(movedStart.end))

        let movedEnd = narrow.nudging(end: -5)
        XCTAssertLessThanOrEqual(movedEnd.start, movedEnd.end)
        XCTAssertEqual(movedEnd.end, 2.1, accuracy: 1e-9, "a narrow end is pushed out to the minimum length")
        XCTAssertTrue((0...10).contains(movedEnd.end))
    }

    func testNudgingZeroLengthRangeAtDurationStaysInside() {
        let atDuration = TrimRange(start: 10, end: 10, duration: 10)
        let movedStart = atDuration.nudging(start: 1)
        XCTAssertLessThanOrEqual(movedStart.start, movedStart.end)
        XCTAssertTrue((0...10).contains(movedStart.start))

        let movedEnd = atDuration.nudging(end: 1)
        XCTAssertEqual(movedEnd.end, 10)
        XCTAssertLessThanOrEqual(movedEnd.start, movedEnd.end)
    }

    func testPlaybackWindowIsTheRangeWhenExportable() {
        let window = TrimRange(start: 1, end: 4, duration: 10).playbackWindow
        XCTAssertEqual(window, 1...4)
    }

    func testPlaybackWindowIsNilWhenShorterThanMinimum() {
        XCTAssertNil(TrimRange(start: 1, end: 1.05, duration: 10).playbackWindow)
    }
}
