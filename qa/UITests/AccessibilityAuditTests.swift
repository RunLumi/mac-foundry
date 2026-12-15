import XCTest
import AppKit

/// Launches the app with the Debug demo hooks and runs Xcode's automated accessibility audit
/// (contrast, element description, hit region, clipped text, Dynamic Type, traits).
///
/// Demo inputs are passed from xcodebuild as `TEST_RUNNER_FOUNDRY_*` variables; every `FOUNDRY_*`
/// variable the runner sees is forwarded to the app. See docs/APP-STORE-SUBMISSION.md.
final class AccessibilityAuditTests: XCTestCase {
    /// The demo workspace in light appearance.
    @MainActor func testAccessibilityAudit() throws { try audit(dark: false, demo: true) }
    /// The demo workspace in dark appearance.
    @MainActor func testAccessibilityAuditDark() throws { try audit(dark: true, demo: true) }
    /// The first-launch empty state, which a reviewer and every new user sees first.
    @MainActor func testAccessibilityAuditEmptyState() throws { try audit(dark: false, demo: false) }

    @MainActor private func audit(dark: Bool, demo: Bool) throws {
        let app = XCUIApplication()
        let env = ProcessInfo.processInfo.environment
        for (key, value) in env where key.hasPrefix("FOUNDRY_") {
            // The store folder is kept even for the empty state, so the user's real data is never touched.
            if demo || key == "FOUNDRY_STORE_DIR" { app.launchEnvironment[key] = value }
        }
        if !demo, let store = env["FOUNDRY_STORE_DIR"] {
            app.launchEnvironment["FOUNDRY_STORE_DIR"] = store + "-empty-" + UUID().uuidString
        }
        // Force the appearance either way (Debug hook in FoundryUI.DebugSnapshot): otherwise the "light" runs
        // follow the Mac's system appearance and may silently render dark.
        app.launchEnvironment["FOUNDRY_APPEARANCE"] = dark ? "dark" : "light"
        // Ignore saved window state: an app last quit with no window open would otherwise relaunch with none,
        // and the audit would depend on whatever an earlier run left behind.
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 20), "No window appeared")
        // Let the demo import/scan/compare settle before auditing.
        sleep(UInt32(env["FOUNDRY_AUDIT_SETTLE"].flatMap(UInt32.init) ?? 10))
        // An inactive window draws dimmed text, which would fail every contrast check.
        app.activate()
        sleep(1)

        let window = app.windows.firstMatch
        // Capture the main screen, not the window: XCUIElement.screenshot() fails with "Image creation
        // failed" for some SwiftUI windows. The printed frame is the captured area in screen points.
        let variant = "\(dark ? "dark" : "light")-\(demo ? "demo" : "empty")"
        let screenFrame = NSScreen.screens.first?.frame ?? .zero
        print("AUDIT APP WINDOW {\(variant)} frame=\(window.frame)")
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        print("AUDIT WINDOW {\(variant)} frame=\(screenFrame)")
        shot.name = "audited-window-\(dark ? "dark" : "light")-\(demo ? "demo" : "empty")"
        shot.lifetime = .keepAlways
        add(shot)
        var issues: [String] = [], contrast: [String] = []
        try app.performAccessibilityAudit { issue in
            if Self.isFrameworkNoise(issue) { return true }
            let element = issue.element.map { "\($0.elementType.rawValue) '\($0.label)' id='\($0.identifier)' frame=\($0.frame)" } ?? "-"
            let line = "[\(issue.auditType)] \(issue.compactDescription) | \(issue.detailedDescription) | \(element)"
            // On macOS the contrast audit fails plain black-on-white text, so contrast is reported, not
            // gated: measure the flagged texts with scripts/measure_contrast.swift and the attached screenshot.
            if issue.auditType == .contrast { contrast.append("{\(dark ? "dark" : "light")-\(demo ? "demo" : "empty")} " + line) } else { issues.append(line) }
            return true // collect everything, fail once below
        }
        print(contrast.map { "AUDIT ISSUE " + $0 }.joined(separator: "\n"))
        let report = issues.isEmpty ? "AUDIT CLEAN" : issues.map { "AUDIT ISSUE " + $0 }.joined(separator: "\n")
        print(report)
        XCTAssertTrue(issues.isEmpty, "\(issues.count) accessibility issue(s):\n" + report)
    }

    /// Findings on elements SwiftUI, AppKit or PDFKit create, which the apps cannot label:
    /// layout groups, tables and outlines; SwiftUI menu pickers (they do open with VoiceOver's
    /// VO-Space); slider thumbs; PDF form widgets drawn by PDFView; the system Touch Bar strip that
    /// some test hosts expose (CI, Xcode 16.4); parent/child bookkeeping.
    static func isFrameworkNoise(_ issue: XCUIAccessibilityAuditIssue) -> Bool {
        // XCUIElement properties are main-actor isolated in some SDKs; the audit handler runs on the main thread.
        nonisolated(unsafe) let issue = issue
        return MainActor.assumeIsolated {
            if issue.auditType == .parentChild { return true }
            guard let element = issue.element else { return false }
            let type = element.elementType
            // Controls inside the system Touch Bar strip (for example "emoji & symbols") belong to macOS.
            let touchBar = XCUIApplication().touchBars.firstMatch
            if touchBar.exists, touchBar.frame.insetBy(dx: -4, dy: -4).contains(element.frame) { return true }
            switch issue.auditType {
            case .sufficientElementDescription:
                if [.group, .outline, .table, .scrollView, .valueIndicator, .touchBar].contains(type) { return true }
                // PDFKit form widgets inside a rendered page have fractional frames.
                return element.frame.origin.x.rounded() != element.frame.origin.x
            case .action:
                return type == .popUpButton
            default:
                return false
            }
        }
    }
}
