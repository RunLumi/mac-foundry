import XCTest

/// Demo walkthrough for App Review and the store screenshots: the container app's own screens only. It checks
/// Safari's reported state for the YouTube rule pack, switches to the Social shortcuts pack from the keyboard
/// and asks Safari to reload its rules. It never drives Safari or System Settings, so the reported state depends
/// on the Mac it runs on; enabling the extensions in Safari and showing a filtered page must be recorded by a
/// person. No file fixtures are needed; like the other walkthroughs it runs only when
/// `TEST_RUNNER_FOUNDRY_WALK_FIXTURES` is set.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }
    @MainActor func testWalkthrough() throws {
        guard ProcessInfo.processInfo.environment["FOUNDRY_WALK_FIXTURES"] != nil else { throw XCTSkip("Walkthrough not requested") }
        let app = Walkthrough.launch()
        let window = app.windows.firstMatch
        Walkthrough.expect(app, "Make room for attention")
        Walkthrough.expect(app, "Home recommendations")
        waitForStatus(app, Self.checkMessages)
        Walkthrough.shot(self, app, "01-youtube-pack")

        // Send shortcuts to the window, not the application: an app-level snapshot on this Mac walks the
        // Apple menu's Recent Items and can stall on external-volume metadata.
        Walkthrough.key(window, "r", .command)
        waitForStatus(app, Self.checkMessages)
        Walkthrough.expect(app, "Open Safari → Settings → Extensions")
        Walkthrough.shot(self, app, "02-enable-instructions")

        Walkthrough.key(window, "2", .command)
        Walkthrough.expect(app, "Reddit Popular and All links")
        waitForStatus(app, Self.checkMessages)
        Walkthrough.shot(self, app, "03-social-pack")

        Walkthrough.key(window, "r", [.command, .shift])
        waitForStatus(app, Self.reloadMessages)
        Walkthrough.shot(self, app, "04-reload")
    }

    /// Status lines `QuietDesk.check()` can show, success or a plain-language Safari error.
    private static let checkMessages = ["Safari reported the extension state"] + errorMessages
    /// Status lines `QuietDesk.reload()` can show.
    private static let reloadMessages = ["Safari accepted the reload request"] + errorMessages
    private static let errorMessages = [
        "Safari did not answer in time",
        "Safari has not registered this rule pack yet",
        "Safari could not read this rule pack's rules",
        "Safari stopped loading the rules",
        "Safari did not report the rule pack's state"
    ]

    /// Waits for any of the status lines, then for the Check status button to be enabled again (not busy).
    @MainActor private func waitForStatus(_ app: XCUIApplication, _ messages: [String], timeout: TimeInterval = 30) {
        let predicates = messages.map {
            NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", $0, $0)
        }
        let match = app.descendants(matching: .any)
            .matching(NSCompoundPredicate(orPredicateWithSubpredicates: predicates)).firstMatch
        XCTAssertTrue(match.waitForExistence(timeout: timeout), "No Safari status message appeared")
        let idle = NSPredicate(format: "isEnabled == true")
        expectation(for: idle, evaluatedWith: app.buttons["Check status"].firstMatch)
        waitForExpectations(timeout: timeout)
        sleep(1)
    }
}
