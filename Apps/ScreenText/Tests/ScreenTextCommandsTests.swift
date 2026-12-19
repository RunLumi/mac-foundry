import XCTest
@testable import ScreenText

final class ScreenTextCommandsTests: XCTestCase {
    func testIdleWithSourceAndTextEnablesActions() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: true, hasText: true)
        XCTAssertEqual(state, ScreenTextCommandState(
            canOpen: true, canPaste: true, canClear: true, canCopy: true, canSave: true, canCancel: false,
            canJoinLines: true, canRevert: false))
    }

    func testIdleEmptyAllowsOpenAndPasteOnly() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: false, hasText: false)
        XCTAssertTrue(state.canOpen)
        XCTAssertTrue(state.canPaste)
        XCTAssertFalse(state.canClear)
        XCTAssertFalse(state.canCopy)
        XCTAssertFalse(state.canSave)
        XCTAssertFalse(state.canCancel)
        XCTAssertFalse(state.canJoinLines)
        XCTAssertFalse(state.canRevert)
    }

    func testSourceWithoutTextAllowsClearButNotCopyOrSave() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: true, hasText: false)
        XCTAssertTrue(state.canClear)
        XCTAssertFalse(state.canCopy)
        XCTAssertFalse(state.canSave)
        XCTAssertFalse(state.canJoinLines)
    }

    func testBusyEnablesOnlyCancel() {
        let state = ScreenTextCommandState.make(busy: true, hasSource: true, hasText: true, isEdited: true)
        XCTAssertFalse(state.canOpen)
        XCTAssertFalse(state.canPaste)
        XCTAssertFalse(state.canClear)
        XCTAssertFalse(state.canCopy)
        XCTAssertFalse(state.canSave)
        XCTAssertTrue(state.canCancel)
        XCTAssertFalse(state.canJoinLines)
        XCTAssertFalse(state.canRevert)
    }

    func testBusyDisablesJoinAndRevertEvenWhenEdited() {
        let state = ScreenTextCommandState.make(busy: true, hasSource: true, hasText: true, isEdited: true)
        XCTAssertFalse(state.canJoinLines)
        XCTAssertFalse(state.canRevert)
    }

    func testUneditedTextDisablesRevertButNotJoin() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: true, hasText: true, isEdited: false)
        XCTAssertFalse(state.canRevert)
        XCTAssertTrue(state.canJoinLines)
    }

    func testEditedTextEnablesRevert() {
        let state = ScreenTextCommandState.make(busy: false, hasSource: true, hasText: true, isEdited: true)
        XCTAssertTrue(state.canRevert)
    }
}
