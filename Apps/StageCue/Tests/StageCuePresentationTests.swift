import XCTest
@testable import StageCue

final class StageCuePresentationTests: XCTestCase {
    func testCommandStateOnFirstCueOfThree() {
        let state = OperatorCommandState.make(
            isRunning: false, hasCurrent: true, cueCount: 3, canPrevious: false, canNext: true)
        XCTAssertEqual(state, OperatorCommandState(
            isRunning: false,
            canToggle: true,
            canReset: true,
            canPrevious: false,
            canNext: true,
            canAdjust: true,
            canOpenMonitor: true,
            canImport: true,
            canExport: true))
    }

    func testCommandStateWhileRunningDisablesNavigationImportAndExport() {
        let state = OperatorCommandState.make(
            isRunning: true, hasCurrent: true, cueCount: 3, canPrevious: false, canNext: false)
        XCTAssertTrue(state.isRunning)
        XCTAssertTrue(state.canToggle)
        XCTAssertTrue(state.canReset)
        XCTAssertFalse(state.canPrevious)
        XCTAssertFalse(state.canNext)
        XCTAssertTrue(state.canAdjust)
        XCTAssertTrue(state.canOpenMonitor)
        XCTAssertFalse(state.canImport)
        XCTAssertFalse(state.canExport)
    }

    func testCommandStateWithNoCuesDisablesDataActions() {
        let state = OperatorCommandState.make(
            isRunning: false, hasCurrent: false, cueCount: 0, canPrevious: false, canNext: false)
        XCTAssertFalse(state.canToggle)
        XCTAssertFalse(state.canReset)
        XCTAssertFalse(state.canAdjust)
        XCTAssertTrue(state.canOpenMonitor)
        XCTAssertTrue(state.canImport)
        XCTAssertFalse(state.canExport)
    }

    func testShowTextFormatsDurationsWarningsAndAccessibilitySentences() {
        XCTAssertEqual(ShowText.duration(seconds: 120), "120s")
        XCTAssertEqual(ShowText.warning(seconds: 30), "Warning: 30 s")
        XCTAssertEqual(ShowText.nextCue(title: "Keynote", speaker: "Guest"), "Next: Keynote — Guest")
        XCTAssertEqual(ShowText.monitorNext(title: "Keynote"), "NEXT  •  Keynote")
        XCTAssertEqual(
            ShowText.cueRow(title: "Welcome", speaker: "Host", seconds: 120, isCurrent: true),
            "Current cue: Welcome, Host, 120 seconds")
        XCTAssertEqual(
            ShowText.cueRow(title: "Welcome", speaker: "Host", seconds: 120, isCurrent: false),
            "Welcome, Host, 120 seconds")
        XCTAssertEqual(ShowText.clockStatus(remaining: 45), "45 seconds remaining")
        XCTAssertEqual(ShowText.clockStatus(remaining: -7), "7 seconds over")
        XCTAssertEqual(ShowText.clockStatus(remaining: 0), "0 seconds remaining")
    }
}
