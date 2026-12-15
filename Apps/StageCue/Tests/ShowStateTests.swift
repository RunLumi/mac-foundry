import XCTest
@testable import StageCue

@MainActor
final class ShowStateTests: XCTestCase {
    func testPauseResumeAndResetUseInjectedMonotonicInstants() {
        let show = ShowState()
        let start = ContinuousClock.now

        show.toggle(at: start)
        XCTAssertTrue(show.running)
        XCTAssertEqual(show.elapsed(at: start.advanced(by: .seconds(45))), 45, accuracy: 0.001)
        XCTAssertEqual(show.remaining(at: start.advanced(by: .seconds(45))), 75)

        show.toggle(at: start.advanced(by: .seconds(45)))
        XCTAssertFalse(show.running)
        XCTAssertEqual(show.elapsed(at: start.advanced(by: .seconds(3_600))), 45, accuracy: 0.001)

        show.toggle(at: start.advanced(by: .seconds(3_600)))
        XCTAssertEqual(show.remaining(at: start.advanced(by: .seconds(3_601))), 74)

        show.reset()
        XCTAssertFalse(show.running)
        XCTAssertEqual(show.elapsed(at: start.advanced(by: .seconds(7_200))), 0, accuracy: 0.001)
        XCTAssertEqual(show.remaining(at: start.advanced(by: .seconds(7_200))), 120)
    }

    func testOvertimeAndTimeAdjustmentBounds() {
        let show = ShowState()
        let start = ContinuousClock.now
        show.addTime(30)
        show.toggle(at: start)

        XCTAssertEqual(show.remaining(at: start.advanced(by: .seconds(151))), -1)
        show.toggle(at: start.advanced(by: .seconds(151)))
        show.reset()

        show.addTime(Int.max)
        XCTAssertEqual(show.remaining(at: start), 86_520)
        show.addTime(Int.max)
        XCTAssertEqual(show.remaining(at: start), 86_520)
        show.addTime(Int.min)
        XCTAssertEqual(show.remaining(at: start), -86_280)
        show.addTime(Int.min)
        XCTAssertEqual(show.remaining(at: start), -86_280)
    }

    func testMovingCuePreservesSelectionAndIsDisabledWhileRunning() {
        let show = ShowState()
        let start = ContinuousClock.now
        show.select(1)
        let selectedID = show.current?.id

        XCTAssertTrue(show.canMoveCurrentUp)
        XCTAssertTrue(show.canMoveCurrentDown)
        show.moveCurrentCue(to: 2)
        XCTAssertEqual(show.cues.map(\.title), ["Welcome", "Questions", "Keynote"])
        XCTAssertEqual(show.current?.id, selectedID)
        XCTAssertTrue(show.canMoveCurrentUp)
        XCTAssertFalse(show.canMoveCurrentDown)

        show.toggle(at: start)
        XCTAssertFalse(show.canMoveCurrentUp)
        XCTAssertFalse(show.canMoveCurrentDown)
        show.moveCurrentCue(to: 1)
        XCTAssertEqual(show.index, 2)
        XCTAssertEqual(show.current?.id, selectedID)
        show.toggle(at: start.advanced(by: .seconds(5)))
    }
}
