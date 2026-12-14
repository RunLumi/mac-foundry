import XCTest

/// Launch smoke test for the real build. It does not type or click: the shared QA walkthrough and
/// accessibility audit are not included because a document-based app opens to the system document
/// picker, which the shared audit does not understand. Keyboard path and VoiceOver remain unverified
/// (see RELEASE-EVIDENCE.md G05 and G06).
final class DrawLaunchTests: XCTestCase {
    @MainActor func testAppLaunchesAndStaysRunning() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 20), "Draw did not reach the foreground")
        XCTAssertTrue(app.menuBars.menuBarItems["Application"].waitForExistence(timeout: 10), "Application menu exists")
        app.terminate()
    }
}
