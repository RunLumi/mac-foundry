import XCTest

/// Demo walkthrough for App Review and the store screenshots: scan a folder of synthetic images for exact
/// duplicates, open the Move to Trash confirmation and cancel it (nothing is moved), then scan the same
/// folder for similar photos. Fixture: `Trip Photos/` with one exact copy and one re-encoded, resized copy.
final class WalkthroughTests: XCTestCase {
    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let app = Walkthrough.launch()
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(app.buttons["Scan folder"].firstMatch)
        Walkthrough.open(app, in: fixtures, item: "Trip Photos")
        Walkthrough.click(Walkthrough.expect(app, "2 matching files"))
        Walkthrough.expect(app, "Identical file bytes")
        Walkthrough.shot(self, app, "02-exact")

        Walkthrough.click(app.buttons["Move IMG_1022 copy.jpg to Finder Trash"].firstMatch)
        Walkthrough.expect(app, "Only this chosen file will move")
        Walkthrough.shot(self, app, "03-confirm")
        Walkthrough.click(app.buttons["Cancel"].firstMatch)
        sleep(1)
        let folder = fixtures.appendingPathComponent("Trip Photos")
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.appendingPathComponent("IMG_1022 copy.jpg").path))

        Walkthrough.click(app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Similar photos'")).firstMatch)
        sleep(1)
        Walkthrough.click(app.buttons["Scan images"].firstMatch)
        Walkthrough.open(app, in: fixtures, item: "Trip Photos")
        Walkthrough.expect(app, "candidate pairs")
        Walkthrough.click(Walkthrough.expect(app, "IMG_1044-edit.jpg"))
        sleep(2)
        Walkthrough.shot(self, app, "04-similar")
    }
}
