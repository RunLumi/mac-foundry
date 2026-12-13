import XCTest

/// Drives the core job from the keyboard on the real build: the sample project opens with its findings,
/// ⌘] walks them, ⌘K marks one "Not an error", ⌘Z restores it, and the verdict follows.
///
/// Keystrokes go to the frontmost app, so every key press goes through `Walkthrough.key`, which stops the
/// run if Parity is not in front. Run it only on an idle Mac or a CI runner.
final class ProofKeyboardTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
        Walkthrough.currentTest = self
    }

    @MainActor func testKeyboardPathThroughTheSampleProject() throws {
        let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Fixtures")
        let app = XCUIApplication()
        app.launchEnvironment["FOUNDRY_DEMO_FILES"] = fixtures.appendingPathComponent("brochure.en-de.xlf").path
        app.launchEnvironment["FOUNDRY_DEMO_GLOSSARY"] = fixtures.appendingPathComponent("terms.en-de.csv").path
        _ = Walkthrough.launch(app)

        let window = app.windows.firstMatch
        XCTAssertTrue(window.staticTexts["4 errors to fix"].waitForExistence(timeout: 20), "verdict for the sample")

        Walkthrough.key(window, "]", .command)   // first finding: the number mismatch in segment 2
        XCTAssertTrue(window.staticTexts["Segment 2"].waitForExistence(timeout: 5))
        Walkthrough.key(window, "k", .command)   // mark it "Not an error"
        XCTAssertTrue(window.staticTexts["3 errors to fix"].waitForExistence(timeout: 5))
        Walkthrough.key(window, "z", .command)   // undo
        XCTAssertTrue(window.staticTexts["4 errors to fix"].waitForExistence(timeout: 5))

        let shot = XCTAttachment(screenshot: window.screenshot())
        shot.name = "parity-keyboard-path"
        shot.lifetime = .keepAlways
        add(shot)
    }
}
