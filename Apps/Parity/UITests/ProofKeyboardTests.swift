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
        // The verdict is one combined accessibility element ("4 errors to fix, 13 segments · …").
        let verdict = window.descendants(matching: .any).matching(identifier: "verdict").firstMatch
        XCTAssertTrue(verdict.waitForExistence(timeout: 20), "verdict bar for the sample")
        func verdictReads(_ text: String) -> Bool {
            let match = NSPredicate(format: "label BEGINSWITH %@", text)
            return XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: match, object: verdict)], timeout: 10) == .completed
        }
        XCTAssertTrue(verdictReads("4 errors to fix"), "sample verdict, got: \(verdict.label)")

        Walkthrough.key(window, "]", .command)   // first finding: the number mismatch in segment 2
        Walkthrough.key(window, "k", .command)   // mark it "Not an error"
        XCTAssertTrue(verdictReads("3 errors to fix"), "after ⌘K, got: \(verdict.label)")
        Walkthrough.key(window, "z", .command)   // undo
        XCTAssertTrue(verdictReads("4 errors to fix"), "after ⌘Z, got: \(verdict.label)")

        let shot = XCTAttachment(screenshot: window.screenshot())
        shot.name = "parity-keyboard-path"
        shot.lifetime = .keepAlways
        add(shot)
    }
}
