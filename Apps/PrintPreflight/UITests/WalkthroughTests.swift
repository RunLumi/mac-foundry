import XCTest

/// Demo walkthrough for App Review and the store screenshots: choose a folder of synthetic PDFs, set a 3 mm
/// minimum bleed and an A4 target trim, inspect the effective page boxes, and export the review PDF.
/// Fixtures inside `TEST_RUNNER_FOUNDRY_WALK_FIXTURES`: `Job 2041/` (an A4 flyer with 3.5 mm bleed, an A4
/// flyer with no page boxes and an A6 postcard) and an empty `out/` folder. Nothing in the source PDFs changes.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }

    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let out = fixtures.appendingPathComponent("out")
        let app = Walkthrough.launch(saveIn: out)
        Walkthrough.expect(app, "No findings yet")
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(app.buttons["Choose PDFs or folders"].firstMatch)
        Walkthrough.open(app, in: fixtures.appendingPathComponent("Job 2041"), selectAll: true)
        Walkthrough.expect(app, "3 selected")

        // Job specification: A4 trim. Changing a criterion clears findings, so set it before inspecting.
        replace(app.textFields["Target trim width in millimetres"].firstMatch, with: "210")
        replace(app.textFields["Target trim height in millimetres"].firstMatch, with: "297")
        let reference = app.textFields["Client or job reference, optional"].firstMatch
        Walkthrough.click(reference)
        Walkthrough.type(reference, "Job 2041 (synthetic demo)")
        Walkthrough.shot(self, app, "02-selected")

        Walkthrough.click(app.buttons["Inspect"].firstMatch)
        Walkthrough.expect(app, "Effective bleed box does not extend")
        Walkthrough.expect(app, "differs from target")
        Walkthrough.expect(app, "NOT CHECKED")
        Walkthrough.shot(self, app, "03-findings")

        Walkthrough.click(app.checkBoxes["Hide informational results"].firstMatch)
        sleep(1)
        Walkthrough.shot(self, app, "04-warnings")

        Walkthrough.click(app.buttons["Export review PDF"].firstMatch)
        Walkthrough.save(app, in: out, as: "Preflight-Review.pdf")
        Walkthrough.shot(self, app, "05-exported")
        for name in ["Flyer A4 with bleed.pdf", "Flyer A4 no bleed.pdf", "Postcard A6.pdf"] {
            let source = fixtures.appendingPathComponent("Job 2041").appendingPathComponent(name)
            XCTAssertTrue(FileManager.default.fileExists(atPath: source.path), "\(name) should be left in place")
        }
    }

    /// Replaces a numeric field's value and commits it with Return.
    @MainActor private func replace(_ field: XCUIElement, with text: String) {
        XCTAssertTrue(field.waitForExistence(timeout: 5), "Field not found")
        Walkthrough.click(field)
        Walkthrough.key(field, "a", .command)
        Walkthrough.type(field, text)
        Walkthrough.key(field, .return)
        sleep(1)
    }
}
