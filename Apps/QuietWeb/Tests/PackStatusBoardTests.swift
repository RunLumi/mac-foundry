import Foundation
import XCTest
@testable import QuietWeb

final class PackStatusBoardTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_000_000)

    func testBothPacksStartUnknownAndNeverChecked() {
        let board = PackStatusBoard()
        for pack in RulePack.allCases {
            XCTAssertEqual(board.report(for: pack), .unknown)
            XCTAssertNil(board.lastChecked(pack))
        }
    }

    func testUpdatingReturnsANewBoardAndLeavesTheOriginalUnchanged() {
        let original = PackStatusBoard()
        let updated = original.updating(.youtube, with: .enabled, at: start)
        XCTAssertEqual(updated.report(for: .youtube), .enabled)
        XCTAssertEqual(original.report(for: .youtube), .unknown)
        XCTAssertNil(original.lastChecked(.youtube))
        XCTAssertNotEqual(updated, original)
    }

    func testUpdatingOnePackDoesNotChangeTheOther() {
        let board = PackStatusBoard().updating(.social, with: .notEnabled, at: start)
        XCTAssertEqual(board.report(for: .social), .notEnabled)
        XCTAssertEqual(board.report(for: .youtube), .unknown)
        XCTAssertNil(board.lastChecked(.youtube))
    }

    func testLastCheckedIsStoredPerPack() {
        let later = start.addingTimeInterval(30)
        let board = PackStatusBoard()
            .updating(.youtube, with: .enabled, at: start)
            .updating(.social, with: .enabled, at: later)
        XCTAssertEqual(board.lastChecked(.youtube), start)
        XCTAssertEqual(board.lastChecked(.social), later)
    }

    func testAnOlderAnswerNeverOverwritesANewerOne() {
        let board = PackStatusBoard()
            .updating(.youtube, with: .notEnabled, at: start.addingTimeInterval(10))
            .updating(.youtube, with: .enabled, at: start)
        XCTAssertEqual(board.report(for: .youtube), .notEnabled)
        XCTAssertEqual(board.lastChecked(.youtube), start.addingTimeInterval(10))
    }

    func testAccessibilityLineNamesThePackAndItsState() {
        let board = PackStatusBoard().updating(.youtube, with: .enabled, at: start)
        let line = board.accessibilityLine(for: .youtube)
        XCTAssertTrue(line.contains(RulePack.youtube.title))
        XCTAssertTrue(line.contains(ExtensionReport.enabled.title))
        XCTAssertTrue(PackStatusBoard().accessibilityLine(for: .social).contains(ExtensionReport.unknown.title))
    }

    func testCheckedLineIsNilWithoutADateAndShowsATimeWithOne() {
        XCTAssertNil(PackStatusBoard.checkedLine(nil))
        let line = PackStatusBoard.checkedLine(start)
        XCTAssertNotNil(line)
        XCTAssertTrue(line?.contains(where: \.isNumber) == true)
    }

    func testRecheckIsSkippedWhileBusy() {
        XCTAssertFalse(RecheckPolicy.shouldRecheck(busy: true, lastChecked: nil, now: start))
        XCTAssertFalse(RecheckPolicy.shouldRecheck(busy: true, lastChecked: start.addingTimeInterval(-60), now: start))
    }

    func testRecheckRunsWhenNeverChecked() {
        XCTAssertTrue(RecheckPolicy.shouldRecheck(busy: false, lastChecked: nil, now: start))
    }

    func testRecheckWaitsForTheMinimumIntervalAfterTheLastCheck() {
        XCTAssertFalse(RecheckPolicy.shouldRecheck(busy: false, lastChecked: start.addingTimeInterval(-1), now: start))
        XCTAssertTrue(RecheckPolicy.shouldRecheck(busy: false, lastChecked: start.addingTimeInterval(-5), now: start))
    }
}
