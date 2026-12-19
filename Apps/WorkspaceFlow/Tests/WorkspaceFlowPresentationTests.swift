import XCTest
@testable import WorkspaceFlow

final class WorkspaceFlowPresentationTests: XCTestCase {
    func testPermissionAndSnapshotStates() {
        let s = LayoutCommandState.make(permission: true, hasSnapshot: true, busy: false, hasImported: false)
        XCTAssertEqual(s, LayoutCommandState(permission: true, canCheckPermission: true, canRequestAccessibility: false,
            canCapture: true, canRestore: true, canOpen: true, canSave: true, canClear: true))
        let denied = LayoutCommandState.make(permission: false, hasSnapshot: false, busy: false, hasImported: false)
        XCTAssertFalse(denied.canCapture); XCTAssertFalse(denied.canRestore); XCTAssertFalse(denied.canSave)
        XCTAssertFalse(denied.canClear); XCTAssertTrue(denied.canRequestAccessibility); XCTAssertTrue(denied.canOpen)
    }
    func testBusyDisablesEverything() {
        let s = LayoutCommandState.make(permission: true, hasSnapshot: true, busy: true, hasImported: true)
        XCTAssertFalse(s.canCheckPermission || s.canRequestAccessibility || s.canCapture || s.canRestore || s.canOpen || s.canSave || s.canClear)
    }
    func testImportedWithoutWindowsStillAllowsClear() {
        let s = LayoutCommandState.make(permission: true, hasSnapshot: false, busy: false, hasImported: true)
        XCTAssertTrue(s.canClear); XCTAssertFalse(s.canRestore); XCTAssertFalse(s.canSave)
    }
}
