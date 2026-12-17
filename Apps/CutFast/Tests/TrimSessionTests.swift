import XCTest
@testable import CutFast

final class TrimSessionTests: XCTestCase {
    @MainActor func testEmptyDropSetsErrorAndLeavesNoSource() {
        let session = TrimSession()

        session.handleDrop([])

        XCTAssertEqual(session.dropError, VideoDropError.none.message)
        XCTAssertNil(session.source)
        XCTAssertFalse(session.hasVideo)
    }

    @MainActor func testNudgeAndPlayAreNoOpsWithoutVideo() {
        let session = TrimSession()
        let seeded = TrimRange.whole(duration: 10)
        session.range = seeded

        session.nudgeStart(by: TrimSession.coarseNudge)
        session.nudgeEnd(by: -TrimSession.fineNudge)
        session.playRange()

        XCTAssertEqual(session.range, seeded, "nudges are refused until a video is loaded")
        XCTAssertNil(session.player)
    }

    @MainActor func testNudgeStepsAreOneSecondAndTenthOfASecond() {
        XCTAssertEqual(TrimSession.coarseNudge, 1.0)
        XCTAssertEqual(TrimSession.fineNudge, 0.1)
    }

    @MainActor func testPlayRangeWithoutRangeDoesNothing() {
        let session = TrimSession()

        session.playRange()

        XCTAssertNil(session.range)
        XCTAssertNil(session.player)
    }
}
