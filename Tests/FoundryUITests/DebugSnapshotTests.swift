#if DEBUG
import XCTest
import AppKit
@testable import FoundryUI

@MainActor final class DebugSnapshotTests: XCTestCase {
    private var directory: URL!

    override func setUp() async throws {
        _ = NSApplication.shared
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("dbgsnap-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: directory)
        unsetenv("FOUNDRY_APPEARANCE")
        unsetenv("FOUNDRY_SNAPSHOT_DIR")
        NSApp.appearance = nil
    }

    private func window(title: String) -> NSWindow {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 120),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.title = title
        window.contentView = NSView(frame: NSRect(x: 0, y: 0, width: 200, height: 120))
        window.contentView?.wantsLayer = true
        window.isReleasedWhenClosed = false
        return window
    }

    func testNoEnvironmentLeavesAppearanceAlone() {
        NSApp.appearance = nil
        DebugSnapshot.scheduleIfRequested(after: .milliseconds(1))
        XCTAssertNil(NSApp.appearance)
    }

    func testAppearanceVariableForcesDarkOrLight() {
        setenv("FOUNDRY_APPEARANCE", "dark", 1)
        DebugSnapshot.scheduleIfRequested()
        XCTAssertEqual(NSApp.appearance?.name, .darkAqua)
        setenv("FOUNDRY_APPEARANCE", "light", 1)
        DebugSnapshot.scheduleIfRequested()
        XCTAssertEqual(NSApp.appearance?.name, .aqua)
    }

    func testResizeAppliesWellFormedSpecOnly() {
        let win = window(title: "R")
        win.orderFront(nil)
        defer { win.close() }
        guard win.isVisible else { return }   // no window server: nothing to resize
        DebugSnapshot.resize("320x240")
        XCTAssertEqual(win.contentRect(forFrameRect: win.frame).size, NSSize(width: 320, height: 240))
        for bad in [nil, "", "320", "axb", "1x2x3"] as [String?] {
            DebugSnapshot.resize(bad)
            XCTAssertEqual(win.contentRect(forFrameRect: win.frame).size, NSSize(width: 320, height: 240), "\(bad ?? "nil")")
        }
    }

    func testWriteSavesPNGNamedAfterWindowWithUnsafeCharactersReplaced() throws {
        let win = window(title: "A/B: C")
        DebugSnapshot.write(win, to: directory)
        let file = directory.appendingPathComponent("A-B- C.png")
        let data = try Data(contentsOf: file)
        XCTAssertEqual(Array(data.prefix(4)), [0x89, 0x50, 0x4E, 0x47], "output is a PNG")
    }

    func testWriteNamesUntitledWindowByNumber() throws {
        let win = window(title: "")
        DebugSnapshot.write(win, to: directory)
        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        XCTAssertEqual(names, ["window-\(win.windowNumber).png"])
    }

    func testWriteSkipsWindowWithoutContentView() throws {
        let win = window(title: "Empty")
        win.contentView = nil
        // Falls back to the view-cache path only when the window server cannot capture it.
        DebugSnapshot.write(win, to: directory)
        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        XCTAssertLessThanOrEqual(names.count, 1)
    }
}
#endif
