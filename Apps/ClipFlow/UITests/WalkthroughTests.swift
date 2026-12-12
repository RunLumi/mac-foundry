import XCTest
import AppKit

/// Demo walkthrough for App Review and the store screenshots: turn capture on, copy synthetic text,
/// search, pin an item and copy it back. The test restores the clipboard's previous text when it ends.
final class WalkthroughTests: XCTestCase {
    private var previousText: String?

    override func setUp() { previousText = NSPasteboard.general.string(forType: .string) }
    override func tearDown() {
        NSPasteboard.general.clearContents()
        if let previousText { NSPasteboard.general.setString(previousText, forType: .string) }
    }

    @MainActor func testWalkthrough() throws {
        guard ProcessInfo.processInfo.environment["FOUNDRY_WALK_FIXTURES"] != nil else { throw XCTSkip("Walkthrough not requested") }
        let app = Walkthrough.launch()
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(app.switches["clip.captureToggle"].firstMatch)
        let samples = [
            "Meeting moved to Thursday 3 pm, room 4B",
            "Invoice INV-2041: 12 hours at the agreed rate",
            "https://example.com/release-notes",
            "Shipping address: 18 Harbour Lane, Unit 5"
        ]
        for text in samples {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            sleep(2)
        }
        app.activate()
        Walkthrough.expect(app, "Invoice INV-2041")
        Walkthrough.expect(app, "4 of 100 items")
        Walkthrough.shot(self, app, "02-history")

        let row = app.staticTexts["Invoice INV-2041: 12 hours at the agreed rate"].firstMatch
        Walkthrough.click(row)
        Walkthrough.click(app.buttons["Pin"].firstMatch)
        Walkthrough.expect(app, "Unpin")
        Walkthrough.shot(self, app, "03-pinned")

        let search = app.textFields["Search history"].firstMatch
        Walkthrough.click(search)
        Walkthrough.type(search, "meeting")
        sleep(1)
        Walkthrough.click(app.staticTexts["Meeting moved to Thursday 3 pm, room 4B"].firstMatch)
        Walkthrough.click(app.buttons["Copy again"].firstMatch)
        sleep(1)
        XCTAssertEqual(NSPasteboard.general.string(forType: .string), samples[0])
        Walkthrough.shot(self, app, "04-search-copy")

        Walkthrough.click(app.switches["clip.captureToggle"].firstMatch)
        sleep(1)
    }
}
