import XCTest
@testable import ScreenText

final class ScreenTextCommandsTests: XCTestCase {
    func testIdleWithSourceAndTextEnablesActions() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: true, hasText: true)
        XCTAssertEqual(state, ScreenTextCommandState(
            canOpen: true, canPaste: true, canClear: true, canCopy: true, canSave: true, canCancel: false))
    }

    func testIdleEmptyAllowsOpenAndPasteOnly() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: false, hasText: false)
        XCTAssertTrue(state.canOpen)
        XCTAssertTrue(state.canPaste)
        XCTAssertFalse(state.canClear)
        XCTAssertFalse(state.canCopy)
        XCTAssertFalse(state.canSave)
        XCTAssertFalse(state.canCancel)
    }

    func testSourceWithoutTextAllowsClearButNotCopyOrSave() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: true, hasText: false)
        XCTAssertTrue(state.canClear)
        XCTAssertFalse(state.canCopy)
        XCTAssertFalse(state.canSave)
    }

    func testBusyEnablesOnlyCancel() {
        let state = ScreenTextCommandState.make(busy: true, hasSource: true, hasText: true)
        XCTAssertFalse(state.canOpen)
        XCTAssertFalse(state.canPaste)
        XCTAssertFalse(state.canClear)
        XCTAssertFalse(state.canCopy)
        XCTAssertFalse(state.canSave)
        XCTAssertTrue(state.canCancel)
    }
}
