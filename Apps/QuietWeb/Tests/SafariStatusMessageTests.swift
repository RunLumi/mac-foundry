import Foundation
import XCTest
@testable import QuietWeb

final class SafariStatusMessageTests: XCTestCase {
    private func safariError(_ code: Int) -> NSError {
        NSError(domain: "SFErrorDomain", code: code)
    }

    func testNotRegisteredTellsPersonWhereToTurnItOn() {
        let text = SafariStatusMessage.text(safariError(1))
        XCTAssertTrue(text.contains("Safari → Settings → Extensions"))
        XCTAssertFalse(text.contains("SFErrorDomain"))
    }

    func testUnreadableRulesSuggestsReinstall() {
        XCTAssertTrue(SafariStatusMessage.text(safariError(2)).contains("Reinstall QuietWeb"))
    }

    func testInterruptedLoadSuggestsReload() {
        XCTAssertTrue(SafariStatusMessage.text(safariError(3)).contains("Reload rules"))
    }

    func testUnknownErrorsKeepTheSystemDescription() {
        let other = NSError(domain: "OtherDomain", code: 1,
                            userInfo: [NSLocalizedDescriptionKey: "Something specific"])
        let text = SafariStatusMessage.text(other)
        XCTAssertTrue(text.contains("Something specific"))
        XCTAssertTrue(text.contains("Safari → Settings → Extensions"))
    }

    func testUnknownSafariCodeFallsBack() {
        XCTAssertTrue(SafariStatusMessage.text(safariError(99)).hasPrefix("Safari did not report"))
    }

    func testNoAnswerTellsThePersonWhatToDo() {
        XCTAssertTrue(SafariStatusMessage.noAnswer.contains("Safari → Settings → Extensions"))
        XCTAssertTrue(SafariStatusMessage.noAnswer.contains("Check status"))
        XCTAssertLessThanOrEqual(SafariStatusMessage.answerTimeout, .seconds(30))
    }
}
