import XCTest

/// Demo walkthrough for App Review and the store screenshots: fit a large synthetic photo under 500 KB and save
/// the new JPEG, then fit a heavy synthetic PDF under 2 MB as an image-only copy, review it and save it.
/// Originals are never changed. Fixtures: `inputs/Harbour Sunset.jpg` (about 4.9 MB),
/// `inputs/Site Survey.pdf` (4 pages, about 10 MB) and an empty `out/` folder inside
/// `TEST_RUNNER_FOUNDRY_WALK_FIXTURES`.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }
    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let inputs = fixtures.appendingPathComponent("inputs")
        let out = fixtures.appendingPathComponent("out")
        let photo = inputs.appendingPathComponent("Harbour Sunset.jpg")
        let photoBytes = try FileManager.default.attributesOfItem(atPath: photo.path)[.size] as? Int
        let app = Walkthrough.launch(saveIn: out)
        let window = app.windows.firstMatch
        Walkthrough.expect(app, "Make it fit")
        Walkthrough.shot(self, app, "01-empty")

        // Image: the default limit is 500 KB.
        Walkthrough.click(app.buttons["Choose image"].firstMatch)
        Walkthrough.open(app, in: inputs, item: "Harbour Sunset.jpg")
        Walkthrough.expect(app, "Harbour Sunset.jpg")
        Walkthrough.click(app.buttons["Fit to budget"].firstMatch)
        // The limit is formatted for the Mac's locale (500,000 or 500.000), so match the words around it.
        Walkthrough.expect(app, "Meets selected", timeout: 90)
        sleep(1)
        Walkthrough.shot(self, app, "02-image-fitted")

        Walkthrough.click(app.buttons["Save new JPEG…"].firstMatch)
        Walkthrough.save(app, in: out, as: "Harbour Sunset (share).jpg")
        Walkthrough.expect(app, "Reveal saved image")
        let savedPhoto = out.appendingPathComponent("Harbour Sunset (share).jpg")
        let savedBytes = try FileManager.default.attributesOfItem(atPath: savedPhoto.path)[.size] as? Int
        XCTAssertLessThanOrEqual(savedBytes ?? .max, 500_000, "The saved JPEG is over the 500 KB limit")
        XCTAssertEqual(try FileManager.default.attributesOfItem(atPath: photo.path)[.size] as? Int, photoBytes,
                       "The original photo changed")
        Walkthrough.shot(self, app, "03-image-saved")

        // PDF: the default limit is 2 MB; the image-only consent and page review gate the save.
        // Menu shortcut to the PDF tab, sent to the window to avoid Apple-menu metadata walks.
        Walkthrough.key(window, "2", .command)
        sleep(1)
        Walkthrough.click(app.buttons["Choose PDF"].firstMatch)
        Walkthrough.open(app, in: inputs, item: "Site Survey.pdf")
        Walkthrough.expect(app, "Site Survey.pdf")
        Walkthrough.click(app.checkBoxes["I accept an image-only derivative and will check every page."].firstMatch)
        Walkthrough.click(app.buttons["Compress PDF"].firstMatch)
        Walkthrough.expect(app, "within selected byte limit", timeout: 120)
        Walkthrough.click(app.checkBoxes["I reviewed every page."].firstMatch)
        sleep(1)
        Walkthrough.shot(self, app, "04-pdf-review")

        Walkthrough.click(app.buttons["Save image-only PDF…"].firstMatch)
        Walkthrough.save(app, in: out, as: "Site Survey (share).pdf")
        Walkthrough.expect(app, "Reveal saved PDF")
        let pdfBytes = try FileManager.default.attributesOfItem(
            atPath: out.appendingPathComponent("Site Survey (share).pdf").path)[.size] as? Int
        XCTAssertLessThanOrEqual(pdfBytes ?? .max, 2_000_000, "The saved PDF is over the 2 MB limit")
        Walkthrough.shot(self, app, "05-pdf-saved")
    }
}
