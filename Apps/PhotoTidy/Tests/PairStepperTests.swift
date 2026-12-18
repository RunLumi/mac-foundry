import XCTest
@testable import PhotoTidy

final class PairStepperTests: XCTestCase {
    private let ids = ["a", "b", "c"]

    func testStepOnEmptyIdsIsNil() {
        XCTAssertNil(PairStepper.step(ids: [], current: nil, forward: true))
        XCTAssertNil(PairStepper.step(ids: [], current: "a", forward: false))
    }

    func testStepFromNilForwardGoesToFirst() {
        XCTAssertEqual(PairStepper.step(ids: ids, current: nil, forward: true), "a")
    }

    func testStepFromNilBackwardGoesToLast() {
        XCTAssertEqual(PairStepper.step(ids: ids, current: nil, forward: false), "c")
    }

    func testStepMovesToNeighbourInMiddle() {
        XCTAssertEqual(PairStepper.step(ids: ids, current: "b", forward: true), "c")
        XCTAssertEqual(PairStepper.step(ids: ids, current: "b", forward: false), "a")
    }

    func testStepAtEndsReturnsCurrentWithoutWrapping() {
        XCTAssertEqual(PairStepper.step(ids: ids, current: "c", forward: true), "c")
        XCTAssertEqual(PairStepper.step(ids: ids, current: "a", forward: false), "a")
    }

    func testStepWithCurrentNotInIdsBehavesLikeNil() {
        XCTAssertEqual(PairStepper.step(ids: ids, current: "zzz", forward: true), "a")
        XCTAssertEqual(PairStepper.step(ids: ids, current: "zzz", forward: false), "c")
    }

    func testStepWithSingleIdStaysPut() {
        XCTAssertEqual(PairStepper.step(ids: ["only"], current: nil, forward: true), "only")
        XCTAssertEqual(PairStepper.step(ids: ["only"], current: "only", forward: true), "only")
        XCTAssertEqual(PairStepper.step(ids: ["only"], current: "only", forward: false), "only")
    }

    func testCanStepOnEmptyIdsIsFalse() {
        XCTAssertFalse(PairStepper.canStep(ids: [], current: nil, forward: true))
        XCTAssertFalse(PairStepper.canStep(ids: [], current: nil, forward: false))
    }

    func testCanStepFromNilIsTrueInBothDirections() {
        XCTAssertTrue(PairStepper.canStep(ids: ids, current: nil, forward: true))
        XCTAssertTrue(PairStepper.canStep(ids: ids, current: nil, forward: false))
    }

    func testCanStepRespectsEnds() {
        XCTAssertFalse(PairStepper.canStep(ids: ids, current: "c", forward: true))
        XCTAssertTrue(PairStepper.canStep(ids: ids, current: "c", forward: false))
        XCTAssertTrue(PairStepper.canStep(ids: ids, current: "a", forward: true))
        XCTAssertFalse(PairStepper.canStep(ids: ids, current: "a", forward: false))
    }

    func testCanStepWithCurrentNotInIdsIsTrue() {
        XCTAssertTrue(PairStepper.canStep(ids: ids, current: "zzz", forward: true))
        XCTAssertTrue(PairStepper.canStep(ids: ids, current: "zzz", forward: false))
    }

    func testPositionIsOneBased() {
        XCTAssertEqual(PairStepper.position(ids: ids, current: "a"), 1)
        XCTAssertEqual(PairStepper.position(ids: ids, current: "b"), 2)
        XCTAssertEqual(PairStepper.position(ids: ids, current: "c"), 3)
    }

    func testPositionIsNilWhenNotFoundOrNil() {
        XCTAssertNil(PairStepper.position(ids: ids, current: nil))
        XCTAssertNil(PairStepper.position(ids: ids, current: "zzz"))
        XCTAssertNil(PairStepper.position(ids: [], current: "a"))
    }
}
