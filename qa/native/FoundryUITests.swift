import XCTest

/// Baseline black-box native launch/precondition checks.
/// Generated QAConfig selects the real app under test; no product test hooks.
final class FoundryUITests: XCTestCase {
    @MainActor
    private func launch() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 15), "No native application window")
        return app
    }

    @MainActor
    private func element(_ label: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ OR identifier == %@", label, label)).firstMatch
    }

    @MainActor
    private func capture(_ name: String, app: XCUIApplication) {
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    @MainActor
    func testNativeLaunchAndPreconditions() {
        let app = launch()
        defer { app.terminate() }
        let control = element(QAConfig.control, in: app)
        XCTAssertTrue(control.waitForExistence(timeout: 10), "Missing primary control: \(QAConfig.control)")
        for label in QAConfig.disabled {
            let target = element(label, in: app)
            XCTAssertTrue(target.waitForExistence(timeout: 5), "Missing safety control: \(label)")
            XCTAssertFalse(target.isEnabled, "Action unexpectedly enabled before prerequisites: \(label)")
        }
        capture("native-first-launch", app: app)
    }

    @MainActor
    func testCancelFilePicker() throws {
        guard QAConfig.picker else { throw XCTSkip("No enabled file picker in the first-launch contract") }
        let app = launch()
        defer { app.terminate() }
        let button = app.buttons.matching(NSPredicate(format: "label == %@ OR identifier == %@", QAConfig.control, QAConfig.control)).firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 10))
        XCTAssertTrue(button.isEnabled)
        button.click()
        // AppKit NSOpenPanel or SwiftUI fileImporter must expose a native cancel action.
        // Failure to automate the real panel is a failed test, not a silent skip.
        let cancel = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), "Native file picker Cancel not found")
        cancel.click()
        XCTAssertTrue(element(QAConfig.control, in: app).waitForExistence(timeout: 10))
        XCTAssertFalse(cancel.exists, "File picker did not close")
        for label in QAConfig.disabled {
            let target = element(label, in: app)
            XCTAssertTrue(target.waitForExistence(timeout: 5))
            XCTAssertFalse(target.isEnabled, "Cancelled import unlocked action: \(label)")
        }
        capture("native-picker-cancelled", app: app)
    }
}
