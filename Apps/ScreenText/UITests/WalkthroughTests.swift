import XCTest

/// Demo walkthrough for App Review and the store screenshots: open a synthetic invoice screenshot from disk,
/// recognize its text locally, review the source beside the editable result and save the text as a new file.
/// It never uses Paste screenshot or Copy text, so the run neither reads nor changes the clipboard, and it never
/// captures the screen. Fixtures: `images/Invoice Screenshot.png` and an empty `out/` folder inside
/// `TEST_RUNNER_FOUNDRY_WALK_FIXTURES`.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }
    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let out = fixtures.appendingPathComponent("out")
        let app = Walkthrough.launch(saveIn: out)
        let window = app.windows.firstMatch
        Walkthrough.expect(app, "Copy the words in any image")
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(app.buttons["Open image"].firstMatch)
        Walkthrough.open(app, in: fixtures.appendingPathComponent("images"), item: "Invoice Screenshot.png")
        // Vision OCR has been slow under parallel load: wait generously for the recognized text.
        Walkthrough.expect(app, "INV-2048", timeout: 180)
        Walkthrough.expect(app, "Total due")
        sleep(1)
        Walkthrough.shot(self, app, "02-recognized")

        // Send the menu shortcut to the window so the query does not walk Apple-menu Recent Items metadata.
        Walkthrough.key(window, "s", .command)
        Walkthrough.save(app, in: out, as: "Invoice INV-2048.txt")
        let saved = try String(contentsOf: out.appendingPathComponent("Invoice INV-2048.txt"), encoding: .utf8)
        XCTAssertTrue(saved.contains("INV-2048"), "The saved text does not contain the recognized invoice number")
        Walkthrough.shot(self, app, "03-saved")
    }
}
