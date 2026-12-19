import XCTest

/// Launch check for the first-run state: the empty state, the Import Markers button, and the Edit Credits sheet
/// opened from the keyboard. Keystrokes go through `Walkthrough`, which stops if another app is frontmost.
final class CueSheetUITests: XCTestCase {
    @MainActor func testEmptyStateAndCreditsSheetOpenWithCommandK() throws {
        let app = Walkthrough.launch()

        XCTAssertTrue(app.descendants(matching: .any)["emptyState"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["importMarkers"].exists)

        Walkthrough.key(app, "k", .command)
        let sheet = app.sheets.firstMatch
        XCTAssertTrue(sheet.waitForExistence(timeout: 10), "Edit Credits did not open a sheet")

        Walkthrough.key(sheet, .escape)
        XCTAssertTrue(sheet.waitForNonExistence(timeout: 10), "The credits sheet did not close")
    }
}
