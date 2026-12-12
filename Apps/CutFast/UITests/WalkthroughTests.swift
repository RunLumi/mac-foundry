import XCTest

/// Demo walkthrough for App Review and the store screenshots: open a synthetic 20-second MOV, set a
/// 4–12 s range and export a new clip. Fixtures: `in/Rehearsal Take 3.mov` and an empty `out/`.
final class WalkthroughTests: XCTestCase {
    @MainActor func testWalkthrough() throws {
        let fixtures = try Walkthrough.fixtures()
        let app = Walkthrough.launch(saveIn: fixtures.appendingPathComponent("out"))
        Walkthrough.shot(self, app, "01-empty")

        Walkthrough.click(app.buttons["Open video"].firstMatch)
        Walkthrough.open(app, in: fixtures.appendingPathComponent("in"), item: "Rehearsal Take 3.mov")
        Walkthrough.expect(app, "seconds")
        sleep(2)
        set(field(app, "Start seconds"), "4")
        set(field(app, "End seconds"), "12")
        Walkthrough.expect(app, "Requested length: 8")
        Walkthrough.shot(self, app, "02-range")

        Walkthrough.click(app.buttons["Export new clip…"].firstMatch)
        Walkthrough.save(app, in: fixtures.appendingPathComponent("out"), as: "Rehearsal Take 3 trimmed.mov")
        Walkthrough.expect(app, "Readback duration", timeout: 60)
        Walkthrough.shot(self, app, "03-exported")
    }

    /// The range fields expose their title only as a placeholder, so match on that.
    @MainActor private func field(_ app: XCUIApplication, _ placeholder: String) -> XCUIElement {
        app.textFields.matching(NSPredicate(format: "placeholderValue == %@", placeholder)).firstMatch
    }

    @MainActor private func set(_ field: XCUIElement, _ value: String) {
        field.doubleClick()
        Walkthrough.key(field, "a", .command)
        Walkthrough.type(field, value + "\r")
        sleep(1)
    }
}
