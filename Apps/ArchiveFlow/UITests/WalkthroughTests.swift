import XCTest

/// Demo walkthrough for App Review and the store screenshots: create a ZIP from synthetic files, save it,
/// inspect the saved archive and extract it into a new folder. Fixtures: `files/` (a few small text files)
/// and an empty `out/` folder inside `TEST_RUNNER_FOUNDRY_WALK_FIXTURES`.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }
    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let out = fixtures.appendingPathComponent("out")
        let app = Walkthrough.launch(saveIn: out)
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(app.buttons["Add files"])
        Walkthrough.open(app, in: fixtures.appendingPathComponent("files"), selectAll: true)
        Walkthrough.shot(self, app, "02-selected")

        Walkthrough.click(app.buttons["Create ZIP"])
        Walkthrough.expect(app, "archive entries")
        Walkthrough.shot(self, app, "03-manifest")

        Walkthrough.click(app.buttons["Save new ZIP…"])
        Walkthrough.save(app, in: out, as: "Project Notes.zip")
        Walkthrough.expect(app, "Reveal saved ZIP")
        XCTAssertTrue(FileManager.default.fileExists(atPath: out.appendingPathComponent("Project Notes.zip").path))

        Walkthrough.click(app.buttons["Inspect ZIP"])
        Walkthrough.open(app, in: out, item: "Project Notes.zip")
        Walkthrough.expect(app, "archive entries")
        Walkthrough.shot(self, app, "04-inspect")

        Walkthrough.click(app.buttons["Extract flat files…"])
        Walkthrough.open(app, in: fixtures, item: "out")
        Walkthrough.expect(app, "Reveal extracted folder")
        Walkthrough.shot(self, app, "05-extracted")
    }
}
