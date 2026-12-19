import XCTest

/// Demo walkthrough for App Review and the store screenshots: import a synthetic run-of-show CSV, pick a
/// cue, add 30 seconds and start the countdown, open the confidence monitor, then pause, reorder a cue and
/// save the revised run of show as a new CSV. Fixtures: `in/Conference Day 1.csv` and an empty `out/`.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }

    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let out = fixtures.appendingPathComponent("out")
        let app = Walkthrough.launch(saveIn: out)
        let window = app.windows.firstMatch
        Walkthrough.shot(self, app, "01-default-show")

        Walkthrough.click(app.buttons["Import"].firstMatch)
        Walkthrough.open(app, in: fixtures.appendingPathComponent("in"), item: "Conference Day 1.csv")
        Walkthrough.expect(app, "Opening keynote")
        Walkthrough.expect(app, "Closing remarks")
        Walkthrough.shot(self, app, "02-imported")

        Walkthrough.click(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Opening keynote: Building for the long run")).firstMatch)
        sleep(1)
        Walkthrough.click(app.buttons["+30 s"].firstMatch)
        // Show menu shortcut Start/Pause (⌘↩), sent to the operator window to avoid Apple-menu metadata walks.
        Walkthrough.key(window, .return, .command)
        Walkthrough.expect(app, "Pause")
        sleep(3)
        Walkthrough.shot(self, app, "03-running")

        Walkthrough.click(app.buttons["Open confidence monitor"].firstMatch)
        let monitor = app.windows["Confidence Monitor"].firstMatch
        XCTAssertTrue(monitor.waitForExistence(timeout: 10), "The confidence monitor did not open")
        sleep(3)
        // The monitor is a second window: crop to it alone so no other app on screen is captured.
        sleep(1)
        Walkthrough.shot(self, window: monitor, "04-monitor")
        Walkthrough.key(monitor, "w", .command)
        XCTAssertTrue(monitor.waitForNonExistence(timeout: 10), "The confidence monitor did not close")
        sleep(1)

        Walkthrough.key(window, .return, .command)
        Walkthrough.expect(app, "Start")
        Walkthrough.click(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Audience questions")).firstMatch)
        sleep(1)
        Walkthrough.click(app.buttons["Move up"].firstMatch)
        sleep(1)

        Walkthrough.key(window, "e", .command)
        Walkthrough.save(app, in: out, as: "Conference Day 1 revised.csv")
        let saved = try String(contentsOf: out.appendingPathComponent("Conference Day 1 revised.csv"), encoding: .utf8)
        XCTAssertTrue(saved.contains("Audience questions"), "The saved CSV is missing a cue")
        Walkthrough.shot(self, app, "05-saved")
    }
}
