import Foundation
import XCTest
@testable import Redline

/// Slip shortcut menu: which actions are offered, when they are enabled, and their titles. Synthetic inputs only.
/// Show in Finder and Open are never run here, so no Finder or app window opens during tests.
@MainActor
final class SlipActionsTests: XCTestCase {

    // MARK: Offered actions

    func testEmptySlipOffersNoActions() {
        XCTAssertEqual(SlipActions.available(hasFile: false), [])
    }

    func testFilledSlipOffersAllThreeActionsInMenuOrder() {
        XCTAssertEqual(SlipActions.available(hasFile: true), [.showInFinder, .open, .remove])
    }

    // MARK: Enabled state

    func testRemoveIsEnabledOnlyWhenNotBusy() {
        XCTAssertTrue(SlipActions.isEnabled(.remove, busy: false, fileExists: true))
        XCTAssertTrue(SlipActions.isEnabled(.remove, busy: false, fileExists: false),
                      "removing a slip whose file has moved still clears it")
        XCTAssertFalse(SlipActions.isEnabled(.remove, busy: true, fileExists: true))
        XCTAssertFalse(SlipActions.isEnabled(.remove, busy: true, fileExists: false))
    }

    func testShowInFinderAndOpenNeedIdleAndAnExistingFile() {
        for action in [SlipAction.showInFinder, .open] {
            XCTAssertTrue(SlipActions.isEnabled(action, busy: false, fileExists: true), "\(action)")
            XCTAssertFalse(SlipActions.isEnabled(action, busy: false, fileExists: false), "\(action) with a missing file")
            XCTAssertFalse(SlipActions.isEnabled(action, busy: true, fileExists: true), "\(action) while busy")
            XCTAssertFalse(SlipActions.isEnabled(action, busy: true, fileExists: false), "\(action) while busy and missing")
        }
    }

    // MARK: Titles and icons

    func testTitlesAreNonEmptyAndDistinct() {
        let titles = SlipAction.allCases.map(\.title)
        XCTAssertEqual(titles.count, 3)
        XCTAssertTrue(titles.allSatisfy { !$0.isEmpty })
        XCTAssertEqual(Set(titles).count, titles.count)
    }

    func testEveryActionHasASystemImage() {
        let images = SlipAction.allCases.map(\.systemImage)
        XCTAssertTrue(images.allSatisfy { !$0.isEmpty })
        XCTAssertEqual(Set(images).count, images.count)
    }

    // MARK: Perform

    func testPerformRemoveDoesNothingHere() {
        // Removal belongs to the caller (CompareModel.clear); this must not touch the workspace or crash.
        SlipActions.perform(.remove, url: URL(fileURLWithPath: "/nonexistent/synthetic.txt"))
    }
}
