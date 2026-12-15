import AppKit
import SwiftUI
import XCTest
@testable import Draw

/// Renders the real window view, offscreen, to PNG files for design review. It does nothing unless
/// `TEST_RUNNER_FOUNDRY_SNAPSHOT_DIR` is set. The window is borderless and parked far off-screen, so nothing
/// appears on the display, takes focus or receives input. It shows the SwiftUI content only: no toolbar or
/// title bar, which exist only in a real window.
@MainActor final class SnapshotTests: XCTestCase {
    private func render(_ job: Job, size: CGSize, dark: Bool, name: String) throws {
        guard let path = ProcessInfo.processInfo.environment["FOUNDRY_SNAPSHOT_DIR"] else { throw XCTSkip("FOUNDRY_SNAPSHOT_DIR is not set") }
        let appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        // A real window paints its own background; an offscreen content view needs it supplied.
        let view = JobWindow(document: DrawDocument(job: job)).tint(DrawStyle.accent)
            .background(Color(nsColor: .windowBackgroundColor))
        let host = NSHostingView(rootView: view)
        host.appearance = appearance
        let window = NSWindow(contentRect: CGRect(origin: CGPoint(x: -30_000, y: -30_000), size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = appearance
        window.contentView = host
        host.frame = CGRect(origin: .zero, size: size)
        window.orderBack(nil)
        for _ in 0..<8 {
            host.layoutSubtreeIfNeeded()
            RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        }
        let rep = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: rep)
        let png = try XCTUnwrap(rep.representation(using: .png, properties: [:]))
        let url = URL(fileURLWithPath: path).appendingPathComponent("\(name)-\(dark ? "dark" : "light").png")
        try png.write(to: url)
        window.orderOut(nil)
        XCTAssertGreaterThan(png.count, 20_000, "\(name) rendered something")
    }

    private var twoApplications: Job { var job = SampleJob.make(); job.applications.removeLast(); return job }

    func testRenderStates() throws {
        let wide = CGSize(width: 1240, height: 740)
        for dark in [false, true] {
            try render(Job(), size: wide, dark: dark, name: "empty")
            try render(twoApplications, size: wide, dark: dark, name: "working")
            try render(SampleJob.make(), size: wide, dark: dark, name: "problems")
            try render(SampleJob.make(), size: CGSize(width: 1180, height: 540), dark: dark, name: "minimum")
        }
        var fixed = SampleJob.make()
        fixed = try XCTUnwrap(fixed.settingWork(.amount(0), line: fixed.lines[0].id, applicationIndex: 2))
        fixed.lines[13].approved = true
        try render(fixed, size: wide, dark: false, name: "result")
    }
}
