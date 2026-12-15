import XCTest
@testable import WorkspaceFlow

final class DisplayFrameValidationTests: XCTestCase {
    private let displays = [
        CGRect(x: 0, y: 0, width: 1440, height: 900),
        CGRect(x: 1440, y: 0, width: 1920, height: 1080)
    ]

    func testOrdinaryFrameIntersectsVisibleDisplay() {
        let frame = CGRect(x: 320, y: 120, width: 900, height: 640)
        XCTAssertTrue(WorkspaceFrameVisibility.intersectsAnyVisibleDisplay(frame, displayFrames: displays))
    }

    func testPartiallyVisibleEdgeFramesRemainEligible() {
        let leftEdge = CGRect(x: -280, y: 80, width: 420, height: 320)
        let betweenDisplays = CGRect(x: 1300, y: 80, width: 420, height: 320)
        XCTAssertTrue(WorkspaceFrameVisibility.intersectsAnyVisibleDisplay(leftEdge, displayFrames: displays))
        XCTAssertTrue(WorkspaceFrameVisibility.intersectsAnyVisibleDisplay(betweenDisplays, displayFrames: displays))
    }

    func testFrameMissingEveryDisplayIsRejected() {
        let frame = CGRect(x: 4000, y: 1200, width: 640, height: 480)
        XCTAssertFalse(WorkspaceFrameVisibility.intersectsAnyVisibleDisplay(frame, displayFrames: displays))
    }

    func testInvalidFrameOrMissingDisplayBoundsIsRejected() {
        let invalid = CGRect(x: CGFloat.infinity, y: 20, width: 300, height: 200)
        let ordinary = CGRect(x: 10, y: 10, width: 300, height: 200)
        XCTAssertFalse(WorkspaceFrameVisibility.intersectsAnyVisibleDisplay(invalid, displayFrames: displays))
        XCTAssertFalse(WorkspaceFrameVisibility.intersectsAnyVisibleDisplay(ordinary, displayFrames: []))
    }
}
