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
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: cancel)
        XCTAssertEqual(XCTWaiter.wait(for: [gone], timeout: 10), .completed, "File picker did not close")
        for label in QAConfig.disabled {
            let target = element(label, in: app)
            XCTAssertTrue(target.waitForExistence(timeout: 5))
            XCTAssertFalse(target.isEnabled, "Cancelled import unlocked action: \(label)")
        }
        capture("native-picker-cancelled", app: app)
    }

    /// Use the actual system picker, actual scan engine and synthetic files.
    /// No launch arguments bypass production file access or processing.
    @MainActor
    func testSyntheticFolderScan() throws {
        guard ["Reclaim", "PhotoTidy"].contains(QAConfig.appName) else {
            throw XCTSkip("Synthetic folder workflow is currently implemented for Reclaim and PhotoTidy only")
        }
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("Foundry-QA-" + UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }
        let isPhoto = QAConfig.appName == "PhotoTidy"
        let first = root.appendingPathComponent(isPhoto ? "photo-01.png" : "large-qa.bin")
        let second = root.appendingPathComponent(isPhoto ? "photo-02.png" : "small-qa.txt")
        let original: Data
        let other: Data
        if isPhoto {
            original = try XCTUnwrap(Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aR2sAAAAASUVORK5CYII="))
            other = original
        } else {
            original = Data(repeating: 42, count: 32_768)
            other = Data("small fixture".utf8)
        }
        try original.write(to: first)
        try other.write(to: second)

        let app = launch()
        defer { app.terminate() }
        let scan = app.buttons.matching(NSPredicate(format: "label == %@ OR identifier == %@", QAConfig.control, QAConfig.control)).firstMatch
        XCTAssertTrue(scan.waitForExistence(timeout: 10))
        scan.click()
        XCTAssertTrue(app.buttons["Cancel"].firstMatch.waitForExistence(timeout: 10))
        app.typeKey("g", modifierFlags: [.command, .shift])
        app.typeText(root.path)
        app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [])
        // Native open panel prompt can vary between these app implementations.
        let open = app.buttons["Open"].firstMatch
        let choose = app.buttons["Choose"].firstMatch
        if open.waitForExistence(timeout: 5) && open.isEnabled { open.click() }
        else if choose.waitForExistence(timeout: 5) && choose.isEnabled { choose.click() }
        else { XCTFail("No enabled folder confirmation in native picker"); return }
        let expected = isPhoto ? "2 matching files" : "large-qa.bin"
        XCTAssertTrue(element(expected, in: app).waitForExistence(timeout: 20), "Missing expected scan result: \(expected)")
        if !isPhoto {
            XCTAssertTrue(element("small-qa.txt", in: app).waitForExistence(timeout: 5))
        }
        XCTAssertEqual(try Data(contentsOf: first), original, "Original file changed")
        XCTAssertEqual(try Data(contentsOf: second), other, "Original file changed")
        capture("native-synthetic-folder-scan", app: app)
    }
}
