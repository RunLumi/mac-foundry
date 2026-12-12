import XCTest

/// Demo walkthrough for App Review and the store screenshots: confirm permission to process a synthetic
/// spoken recording, transcribe it with on-device recognition, mark it reviewed and save a timed SRT.
/// Fixtures: `in/Team Standup.m4a` (made with `say` and `afconvert`) and an empty `out/`.
/// Needs Speech Recognition already allowed for VoiceLocal and on-device English (US) recognition on this
/// Mac: the system permission prompt would take the front and stop the walkthrough. No microphone is used.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }

    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let out = fixtures.appendingPathComponent("out")
        let app = Walkthrough.launch(saveIn: out)
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(toggle(app, "I have permission to process this recording."))
        sleep(1)
        Walkthrough.click(app.buttons["Choose audio"].firstMatch)
        Walkthrough.open(app, in: fixtures.appendingPathComponent("in"), item: "Team Standup.m4a")
        Walkthrough.expect(app, "Team Standup.m4a")
        Walkthrough.shot(self, app, "02-recognizing")

        Walkthrough.expect(app, "Recognition completed", timeout: 300)
        sleep(1)
        Walkthrough.shot(self, app, "03-transcript")

        Walkthrough.click(toggle(app, "I reviewed the completed transcript against the audio."))
        sleep(1)
        Walkthrough.click(app.buttons["Save timed SRT…"].firstMatch)
        Walkthrough.save(app, in: out, as: "Team Standup.srt")
        let srt = try String(contentsOf: out.appendingPathComponent("Team Standup.srt"), encoding: .utf8)
        XCTAssertTrue(srt.contains("-->"), "The saved SRT has no timed cues")
        Walkthrough.shot(self, app, "04-srt-saved")
    }

    /// A SwiftUI Toggle is a checkbox on macOS; fall back to any element with that label.
    @MainActor private func toggle(_ app: XCUIApplication, _ label: String) -> XCUIElement {
        let box = app.checkBoxes[label].firstMatch
        if box.waitForExistence(timeout: 5) { return box }
        return app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
    }
}
