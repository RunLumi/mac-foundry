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
}
