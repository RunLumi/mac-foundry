import XCTest

/// Demo walkthrough for App Review and the store screenshots: scan a synthetic project folder, rank its files
/// by logical size, narrow the list to one file type, clear the filters from the keyboard, select the largest
/// file and export the filtered list as CSV with the menu shortcut. Reclaim never deletes files, so no
/// destructive step exists. Fixtures inside `TEST_RUNNER_FOUNDRY_WALK_FIXTURES`: `Studio Projects/` (synthetic
/// files of mixed types and sizes, including an APFS clone and at least two `.mov` files) and an empty `out/`
/// folder outside the scanned scope.
final class WalkthroughTests: XCTestCase {
    override func setUp() { Walkthrough.currentTest = self }
    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let out = fixtures.appendingPathComponent("out")
        let app = Walkthrough.launch(saveIn: out)
        let window = app.windows.firstMatch
        Walkthrough.expect(app, "Inspect storage safely")
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(app.buttons["Scan folder"].firstMatch)
        Walkthrough.open(app, in: fixtures, item: "Studio Projects")
        Walkthrough.expect(app, "files in scan scope", timeout: 60)
        Walkthrough.expect(app, "Rehearsal Final.mov")
        sleep(1)
        Walkthrough.shot(self, app, "02-ranked")

        Walkthrough.click(app.links["mov"].firstMatch)
        Walkthrough.expect(app, "2 matches")
        sleep(1)
        Walkthrough.shot(self, app, "03-filtered")

        // Menu shortcut Clear Filters (⇧⌘K) restores the full table; send keys to the window so the query
        // does not walk Apple-menu Recent Items metadata on this Mac.
        Walkthrough.key(window, "k", [.command, .shift])
        Walkthrough.expect(app, "brief.txt")
        Walkthrough.expect(app, "5 matches")
        Walkthrough.click(app.links["mov"].firstMatch)
        Walkthrough.expect(app, "2 matches")

        Walkthrough.click(Walkthrough.expect(app, "Rehearsal Final.mov"))
        Walkthrough.expect(app, "Studio Projects/Video/Rehearsal Final.mov")
        Walkthrough.key(window, "e", .command)
        Walkthrough.save(app, in: out, as: "Studio Projects video.csv")
        sleep(1)
        Walkthrough.shot(self, app, "04-selected-exported")

        let csv = try String(contentsOf: out.appendingPathComponent("Studio Projects video.csv"), encoding: .utf8)
        XCTAssertTrue(csv.hasPrefix("path,logical_bytes,file_allocated_bytes"))
        XCTAssertTrue(csv.contains("Rehearsal Final.mov"))
    }
}
