import XCTest

/// Demo walkthrough for App Review and the store screenshots: confirm consent, import a synthetic spoken
/// session, transcribe it on this Mac, confirm the transcript, draft a SOAP note locally, mark it reviewed
/// and export it as text. Fixtures inside `TEST_RUNNER_FOUNDRY_WALK_FIXTURES`: `Synthetic session.m4a`
/// (macOS `say` reading `session-script.txt`, a fictional client "Test Person, synthetic") and an empty `out/`.
///
/// Before a run: grant Speech Recognition to Private Scribe (System Settings › Privacy & Security), because
/// the permission prompt is a system window and the walkthrough's front-app guard stops at it, and make sure
/// English on-device recognition is installed. Draft text comes from the on-device model when available,
/// otherwise the app shows its manual template; both are shown as drafts that need human review.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }

    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let out = fixtures.appendingPathComponent("out")
        let app = Walkthrough.launch(saveIn: out)
        Walkthrough.expect(app, "nothing is sent to a cloud service")
        Walkthrough.shot(self, app, "01-consent")

        Walkthrough.click(app.checkBoxes["I have permission from all participants to record or process this audio."].firstMatch)
        Walkthrough.click(app.buttons["Import audio"].firstMatch)
        Walkthrough.open(app, in: fixtures, item: "Synthetic session")
        Walkthrough.expect(app, "Review the transcript against the recording", timeout: 180)
        Walkthrough.expect(app, "Test Person")
        Walkthrough.shot(self, app, "02-transcript")

        Walkthrough.click(app.checkBoxes["I checked this transcript for completeness and accuracy."].firstMatch)
        Walkthrough.click(app.buttons["Draft locally"].firstMatch)
        let drafted = app.descendants(matching: .any).matching(NSPredicate(
            // The status line is a static text: its words are in `value`, not `label`.
            format: "label CONTAINS 'Local AI draft' OR label CONTAINS 'Manual template' OR value CONTAINS 'Local AI draft' OR value CONTAINS 'Manual template'")).firstMatch
        XCTAssertTrue(drafted.waitForExistence(timeout: 120), "No draft appeared")
        sleep(1)
        Walkthrough.shot(self, app, "03-draft")

        Walkthrough.click(app.checkBoxes["I have reviewed and corrected the draft."].firstMatch)
        sleep(1)
        Walkthrough.shot(self, app, "04-reviewed")

        Walkthrough.click(app.buttons["Export reviewed note"].firstMatch)
        Walkthrough.save(app, in: out, as: "Reviewed-Note.txt")
        Walkthrough.shot(self, app, "05-exported")
        XCTAssertTrue(FileManager.default.fileExists(atPath: fixtures.appendingPathComponent("Synthetic session.m4a").path),
                      "Imported audio is never deleted")
    }
}
