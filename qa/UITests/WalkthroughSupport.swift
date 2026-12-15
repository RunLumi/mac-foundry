import XCTest
import AppKit

/// Shared steps for the per-app demo walkthroughs (`Apps/<App>/UITests/WalkthroughTests.swift`).
///
/// A walkthrough drives the app's main job through the real Open and Save panels with synthetic files,
/// as a reviewer would, and attaches a window screenshot at each named step. Fixture paths come from
/// `TEST_RUNNER_FOUNDRY_WALK_*` variables (the runner sees them without the prefix).
@MainActor enum Walkthrough {
    /// Set by `WalkthroughTests.setUp` so shared steps can attach diagnostics.
    nonisolated(unsafe) static var currentTest: XCTestCase?
    /// Bundle IDs that may receive synthesized input: the studio's apps and the system Open/Save panel service.
    /// XCUITest input goes to whichever window is frontmost, so every keystroke and click checks this first.
    static let allowedFrontPrefixes = ["com.runlumi.", "com.apple.appkit.xpc.openAndSavePanelService"]

    /// Stops the run (no further input) unless one of the studio's apps is frontmost.
    static func requireFront(_ why: String) {
        let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "none"
        guard allowedFrontPrefixes.contains(where: { front.hasPrefix($0) }) else {
            print("WALKTHROUGH SAFETY STOP before \(why): frontmost app is \(front)")
            fatalError("SAFETY STOP before \(why): frontmost app is \(front), not the app under test")
        }
    }

    /// Guarded `typeText`.
    static func type(_ element: XCUIElement, _ text: String) {
        requireFront("typing")
        element.typeText(text)
    }

    /// Guarded `typeKey`.
    static func key(_ element: XCUIElement, _ key: XCUIKeyboardKey, _ flags: XCUIElement.KeyModifierFlags = []) {
        requireFront("a key press")
        element.typeKey(key, modifierFlags: flags)
    }

    /// Guarded `typeKey` for a character key.
    static func key(_ element: XCUIElement, _ key: String, _ flags: XCUIElement.KeyModifierFlags = []) {
        requireFront("key \(key)")
        element.typeKey(key, modifierFlags: flags)
    }

    /// Guarded `click`.
    static func click(_ element: XCUIElement) {
        requireFront("a click")
        element.click()
    }

    /// The fixture folder for this run, or a skip when the walkthrough was not asked for.
    static func fixtures() throws -> URL {
        guard let path = ProcessInfo.processInfo.environment["FOUNDRY_WALK_FIXTURES"] else {
            throw XCTSkip("Set TEST_RUNNER_FOUNDRY_WALK_FIXTURES to a folder of synthetic inputs")
        }
        return URL(fileURLWithPath: path)
    }

    /// Launches with saved window state ignored and a forced light appearance.
    /// `saveIn` starts every Save panel in that folder (`NSNavLastRootDirectory`), so a walkthrough never has
    /// to type a path into the panel's Go to Folder sheet.
    static func launch(_ app: XCUIApplication = XCUIApplication(), dark: Bool = false, saveIn: URL? = nil) -> XCUIApplication {
        app.launchEnvironment["FOUNDRY_APPEARANCE"] = dark ? "dark" : "light"
        app.launchEnvironment["FOUNDRY_WINDOW_CENTER"] = "1"
        if let saveIn { app.launchArguments += ["-NSNavLastRootDirectory", saveIn.path] }
        for (key, value) in ProcessInfo.processInfo.environment where key == "FOUNDRY_STORE_DIR" {
            app.launchEnvironment[key] = value
        }
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        // Store listings are en-US: pin language and number/date formats so captures don't follow this Mac's region.
        app.launchArguments += ["-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
        app.launch()
        app.activate()
        sleep(1)
        requireFront("starting the walkthrough")
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 20), "No window appeared")
        sleep(2)
        return app
    }

    /// The Open or Save panel the app is showing.
    static func panel(_ app: XCUIApplication) -> XCUIElement {
        let sheet = app.sheets.firstMatch
        if sheet.waitForExistence(timeout: 3) { return sheet }
        let dialog = app.dialogs.firstMatch
        XCTAssertTrue(dialog.waitForExistence(timeout: 10), "No Open or Save panel appeared")
        return dialog
    }

    /// Goes to `folder` in an Open panel, selects `item` (or every item with `selectAll`) and opens it.
    /// The full path goes into Go to Folder (typing "/" opens it), which selects a file or enters a folder;
    /// Return then opens the file, or chooses the folder in a folder-choosing panel.
    static func open(_ app: XCUIApplication, in folder: URL, item: String? = nil, selectAll: Bool = false) {
        let panel = panel(app)
        sleep(1)
        let target = item.map { folder.appendingPathComponent($0).path } ?? folder.path
        type(panel, target)
        sleep(2)
        let goTo = app.descendants(matching: .any).matching(identifier: "GoToWindow").firstMatch
        // The field's path completion can take the first Return; press again while it is still open.
        for _ in 0..<3 where goTo.exists {
            key(panel, .return)
            sleep(2)
        }
        // Sometimes the field shows the path with no completion and ignores Return: retype it once.
        if goTo.exists {
            key(panel, "a", .command)
            type(panel, target)
            sleep(3)
            for _ in 0..<2 where goTo.exists {
                key(panel, .return)
                sleep(2)
            }
        }
        if selectAll {
            key(panel, "a", .command)
            sleep(1)
        }
        key(panel, .return)
        XCTAssertTrue(panel.waitForNonExistence(timeout: 10), "The Open panel did not close")
        sleep(1)
    }

    /// Names the file in a Save panel and saves it into `folder`, where `launch(saveIn:)` started the panel.
    static func save(_ app: XCUIApplication, in folder: URL, as name: String) {
        let panel = panel(app)
        sleep(1)
        // Go to Folder (⌘⇧G) moves the panel to `folder`; the panel may not honour NSNavLastRootDirectory.
        key(app, "g", [.command, .shift])
        sleep(1)
        type(app, folder.path)
        sleep(1)
        key(app, .return)
        sleep(2)
        let field = panel.textFields["saveAsNameTextField"]
        if field.exists { click(field) }
        key(app, "a", .command)
        type(app, name)
        sleep(1)
        key(app, .return)
        XCTAssertTrue(panel.waitForNonExistence(timeout: 10), "The Save panel did not close")
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.appendingPathComponent(name).path),
                      "\(name) was not saved in \(folder.path)")
        sleep(1)
    }

    /// Attaches the whole main screen (for diagnosing panels, which are separate windows).
    static func screen(_ test: XCTestCase, _ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        test.add(attachment)
    }

    /// Waits until an element whose label contains `text` appears.
    @discardableResult
    static func expect(_ app: XCUIApplication, _ text: String, timeout: TimeInterval = 30) -> XCUIElement {
        let match = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS[c] %@ OR value CONTAINS[c] %@", text, text)).firstMatch
        XCTAssertTrue(match.waitForExistence(timeout: timeout), "'\(text)' did not appear")
        return match
    }

    /// Attaches a screenshot of the app's front window, named for the store screenshot it becomes.
    /// `XCUIElement.screenshot()` fails with "Image creation failed" for SwiftUI windows, so this captures the
    /// main screen and crops it to the window's frame (screen points, scaled to the capture's pixels).
    static func shot(_ test: XCTestCase, _ app: XCUIApplication, _ name: String) {
        shot(test, window: app.windows.firstMatch, name)
    }

    /// Crop to one window (a second window such as a monitor), so no other app's content is captured.
    static func shot(_ test: XCTestCase, window: XCUIElement, _ name: String) {
        let screen = XCUIScreen.main.screenshot().image
        var image = screen
        if window.exists, let cg = screen.cgImage(forProposedRect: nil, context: nil, hints: nil),
           let screenWidth = NSScreen.screens.first?.frame.width, screenWidth > 0 {
            let scale = CGFloat(cg.width) / screenWidth
            let frame = window.frame
            let crop = CGRect(x: frame.minX * scale, y: frame.minY * scale,
                              width: frame.width * scale, height: frame.height * scale).integral
            if let cropped = cg.cropping(to: crop) {
                image = NSImage(cgImage: cropped, size: frame.size)
            }
            print("WALKTHROUGH FRAME \(name) \(frame) scale=\(scale)")
        }
        let attachment = XCTAttachment(image: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        test.add(attachment)
        print("WALKTHROUGH SHOT \(name)")
    }
}
