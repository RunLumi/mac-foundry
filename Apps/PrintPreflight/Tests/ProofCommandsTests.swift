import XCTest
@testable import PrintPreflight

final class ProofCommandsTests: XCTestCase {
    func testIdleWithFilesAndValidProfileEnablesEveryCommandWithData() {
        let state = ProofCommandState.make(fileCount: 2, findingCount: 3, busy: false, profileValid: true)
        XCTAssertEqual(state, ProofCommandState(canAdd: true, canInspect: true, canCancel: false, canExport: true, canClear: true))
    }

    func testIdleEmptyEnablesOnlyAdd() {
        let state = ProofCommandState.make(fileCount: 0, findingCount: 0, busy: false, profileValid: true)
        XCTAssertEqual(state, ProofCommandState(canAdd: true, canInspect: false, canCancel: false, canExport: false, canClear: false))
    }

    func testInvalidProfileDisablesInspectOnly() {
        let state = ProofCommandState.make(fileCount: 2, findingCount: 0, busy: false, profileValid: false)
        XCTAssertTrue(state.canAdd)
        XCTAssertFalse(state.canInspect)
        XCTAssertFalse(state.canExport)
        XCTAssertTrue(state.canClear)
        XCTAssertFalse(state.canCancel)
    }

    func testExportNeedsFindingsNotFiles() {
        let state = ProofCommandState.make(fileCount: 1, findingCount: 0, busy: false, profileValid: true)
        XCTAssertFalse(state.canExport)
        XCTAssertTrue(state.canInspect)
    }

    func testBusyEnablesOnlyCancel() {
        let state = ProofCommandState.make(fileCount: 5, findingCount: 5, busy: true, profileValid: true)
        XCTAssertEqual(state, ProofCommandState(canAdd: false, canInspect: false, canCancel: true, canExport: false, canClear: false))
    }
}
