import Foundation
import XCTest
@testable import QuietWeb

final class SafariSettingsOpenerTests: XCTestCase {
    func testSuccessTellsThePersonToTurnThePackOn() {
        let text = SafariSettingsOpener.message(for: nil, extensionName: "QuietWeb Blocker")
        XCTAssertTrue(text.contains("Safari opened its settings"))
        XCTAssertTrue(text.contains("Turn the rule pack on"))
    }

    func testFailureNamesTheExtensionAndTheManualPath() {
        let error = NSError(domain: "SFErrorDomain", code: 1)
        let text = SafariSettingsOpener.message(for: error, extensionName: "QuietWeb Social Focus")
        XCTAssertTrue(text.contains("QuietWeb Social Focus"))
        XCTAssertTrue(text.contains("Safari → Settings → Extensions"))
        XCTAssertFalse(text.contains("SFErrorDomain"))
    }

    func testSuccessAndFailureMessagesDiffer() {
        let success = SafariSettingsOpener.message(for: nil, extensionName: "QuietWeb Blocker")
        let failure = SafariSettingsOpener.message(
            for: NSError(domain: "SFErrorDomain", code: 1), extensionName: "QuietWeb Blocker")
        XCTAssertNotEqual(success, failure)
    }
}
