import XCTest
@testable import Reclaim

final class ReclaimCommandsTests: XCTestCase {
    func testIdleWithVisibleSelectionAndFiltersEnablesDataActions() {
        let state = ReclaimCommandState.make(
            busy: false,
            hasFolder: true,
            hasResult: true,
            visibleCount: 2,
            selectedVisible: true,
            filtersActive: true)
        XCTAssertEqual(state, ReclaimCommandState(
            canScan: true,
            canRescan: true,
            canCancel: false,
            canReveal: true,
            canExport: true,
            canClearFilters: true))
    }

    func testIdleWithoutFolderCannotRescan() {
        let state = ReclaimCommandState.make(
            busy: false,
            hasFolder: false,
            hasResult: false,
            visibleCount: 0,
            selectedVisible: false,
            filtersActive: false)
        XCTAssertTrue(state.canScan)
        XCTAssertFalse(state.canRescan)
        XCTAssertFalse(state.canCancel)
        XCTAssertFalse(state.canReveal)
        XCTAssertFalse(state.canExport)
        XCTAssertFalse(state.canClearFilters)
    }

    func testBusyEnablesOnlyCancel() {
        let state = ReclaimCommandState.make(
            busy: true,
            hasFolder: true,
            hasResult: true,
            visibleCount: 5,
            selectedVisible: true,
            filtersActive: true)
        XCTAssertFalse(state.canScan)
        XCTAssertFalse(state.canRescan)
        XCTAssertTrue(state.canCancel)
        XCTAssertFalse(state.canReveal)
        XCTAssertFalse(state.canExport)
        XCTAssertFalse(state.canClearFilters)
    }

    func testHiddenSelectionDisablesRevealOnly() {
        let state = ReclaimCommandState.make(
            busy: false,
            hasFolder: true,
            hasResult: true,
            visibleCount: 3,
            selectedVisible: false,
            filtersActive: false)
        XCTAssertFalse(state.canReveal)
        XCTAssertTrue(state.canExport)
        XCTAssertFalse(state.canClearFilters)
    }

    func testEmptyVisibleListDisablesExportAndFiltersActivateClear() {
        let state = ReclaimCommandState.make(
            busy: false,
            hasFolder: true,
            hasResult: true,
            visibleCount: 0,
            selectedVisible: false,
            filtersActive: true)
        XCTAssertFalse(state.canExport)
        XCTAssertTrue(state.canClearFilters)
        XCTAssertTrue(state.canRescan)
    }
}
