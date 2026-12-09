import AppKit
import ApplicationServices
import SwiftUI
import XCTest
import FoundryDocuments
@testable import LegalBinder

/// Renders the real views off-screen so their bodies run against real model state. Logic lives in
/// the models (tested separately); these tests assert what each state puts on screen.
@MainActor
final class ViewTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws {
        folder = try makeFolder()
        Self.enableSwiftUIAccessibility()
    }

    /// SwiftUI builds its accessibility tree only once an accessibility client has asked the app for it.
    /// Without one (no VoiceOver, no UI test runner attached), every hosted view reports no children and
    /// `texts` is empty, so these tests passed or failed depending on the Mac. Asking our own process
    /// through the AX API counts as a client and needs no Accessibility permission.
    private static func enableSwiftUIAccessibility() {
        var windows: CFTypeRef?
        _ = AXUIElementCopyAttributeValue(AXUIElementCreateApplication(getpid()), kAXWindowsAttribute as CFString,
                                          &windows)
    }

    @MainActor private struct Host<Content: View> {
        let window: NSWindow
        let view: NSHostingView<Content>

        init(_ content: Content, size: CGSize = CGSize(width: 900, height: 700)) {
            view = NSHostingView(rootView: content)
            window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: [.titled, .resizable],
                              backing: .buffered, defer: false)
            window.contentView = view
            window.isReleasedWhenClosed = false
            window.orderFrontRegardless()
            view.frame = CGRect(origin: .zero, size: size)
            pump()
        }

        func pump(_ seconds: TimeInterval = 0.3) {
            view.layoutSubtreeIfNeeded()
            RunLoop.current.run(until: Date().addingTimeInterval(seconds))
            view.layoutSubtreeIfNeeded()
        }

        /// Every accessibility label/value/title reachable in the rendered tree.
        var texts: [String] {
            var found: [String] = []
            func walk(_ element: Any?, depth: Int) {
                guard depth < 40, let object = element as? NSObject else { return }
                for key in ["accessibilityLabel", "accessibilityTitle", "accessibilityValue"] {
                    if object.responds(to: NSSelectorFromString(key)),
                       let text = object.value(forKey: key) as? String, !text.isEmpty { found.append(text) }
                }
                if object.responds(to: NSSelectorFromString("accessibilityChildren")),
                   let children = object.value(forKey: "accessibilityChildren") as? [Any] {
                    for child in children { walk(child, depth: depth + 1) }
                }
            }
            walk(view, depth: 0)
            return found
        }

        func has(_ part: String) -> Bool { texts.contains { $0.contains(part) } }

        func close() { window.contentView = nil; window.close() }
    }

    private func scannedModel() async throws -> BinderModel {
        let model = BinderModel()
        model.add([try Fixtures.write(["Clean", "Ref \(Fixtures.ssn)"], named: "Alpha.pdf", in: folder),
                   try Fixtures.write([nil], named: "Beta.pdf", in: folder)])
        model.scan()
        await settle { model.busy }
        return model
    }

    func testReviewLedgerStatesNeverClaimCompletedRedaction() async throws {
        let model = BinderModel()
        let host = Host(ReviewLedger(model: model))
        defer { host.close() }
        XCTAssertTrue(host.has("Add exhibits to begin."), "found: \(host.texts)")
        XCTAssertTrue(host.has("NOT redacted"), "found: \(host.texts)")

        model.add([try Fixtures.write(["Ref \(Fixtures.ssn)"], named: "A.pdf", in: folder)])
        host.pump()
        XCTAssertTrue(host.has("Not scanned."), "found: \(host.texts)")
        model.scan()
        await settle { model.busy }
        host.pump()
        XCTAssertTrue(host.has("1 of 1 item still to review"), "found: \(host.texts)")
        XCTAssertFalse(host.has("redaction complete") || host.has("securely redacted"))
    }

    func testReviewLedgerRendersFindingsReviewedAndPrefixError() async throws {
        let model = try await scannedModel()
        let host = Host(ReviewLedger(model: model))
        defer { host.close() }
        XCTAssertTrue(host.has("2 of 2 items still to review"), "found: \(host.texts)")
        model.toggleReviewed(model.findings[0])
        model.prefix = "bad prefix!"
        host.pump()
        XCTAssertTrue(host.has("Prefix: 1–24 letters"), "found: \(host.texts)")
        model.findings.forEach { if !model.reviewed.contains($0.id) { model.toggleReviewed($0) } }
        model.acknowledged = true
        model.prefix = "OK-"
        host.pump()
        XCTAssertTrue(host.has("OK-000001"), "found: \(host.texts)")
        XCTAssertTrue(model.canBuild)
        model.busy = true
        host.pump()
        model.busy = false
    }

    func testExhibitNavigatorEmptyAndPopulatedStates() async throws {
        let model = BinderModel()
        let host = Host(ExhibitNavigator(model: model), size: CGSize(width: 300, height: 500))
        defer { host.close() }
        XCTAssertTrue(host.has("No exhibits"), "found: \(host.texts)")
        XCTAssertTrue(host.has("Remove does not delete files"), "found: \(host.texts)")
        let scanned = try await scannedModel()
        let populated = Host(ExhibitNavigator(model: scanned), size: CGSize(width: 300, height: 500))
        defer { populated.close() }
        XCTAssertTrue(populated.has("3 pages"), "found: \(populated.texts)")
        scanned.options.labelExhibits = false
        scanned.busy = true
        populated.pump()
        scanned.busy = false
    }

    func testEvidenceCanvasEmptyAndSelectedExhibit() async throws {
        let model = BinderModel()
        let host = Host(EvidenceCanvas(model: model))
        defer { host.close() }
        XCTAssertTrue(host.has("Select an exhibit"), "found: \(host.texts)")
        let scanned = try await scannedModel()
        let canvas = Host(EvidenceCanvas(model: scanned))
        defer { canvas.close() }
        canvas.pump(0.6)
        XCTAssertTrue(canvas.has("Alpha.pdf"), "found: \(canvas.texts)")
        XCTAssertTrue(canvas.has("Page 1 of 2"), "found: \(canvas.texts)")
        scanned.jump(to: scanned.findings[0])
        canvas.pump(0.6)
        scanned.selection = scanned.exhibits[1].id
        scanned.focusedPage = 7
        canvas.pump(0.6)
        XCTAssertTrue(canvas.has("Beta.pdf"), "found: \(canvas.texts)")
    }

    func testCaseDeskAndMaskWorkspaceRender() async throws {
        let scanned = try await scannedModel()
        let desk = Host(CaseDesk(model: scanned), size: CGSize(width: 1200, height: 780))
        defer { desk.close() }
        desk.pump(0.6)
        XCTAssertTrue(desk.has("Review ledger") && desk.has("Build Exhibit PDF"), "found: \(desk.texts)")
        scanned.error = "Synthetic failure"
        desk.pump()
        scanned.error = nil
        let lab = Host(MaskWorkspace(), size: CGSize(width: 900, height: 700))
        defer { lab.close() }
        XCTAssertTrue(lab.has("Experimental image-only PDF"), "found: \(lab.texts)")
        XCTAssertTrue(lab.has("No document"), "found: \(lab.texts)")
    }

    func testMaskWorkspaceShowsLoadedPageMasksAndNeverOffersExportEarly() async throws {
        let model = MaskLabModel()
        model.load(try Fixtures.write(["Secret 123-45-6789", "Page two"], named: "Source.pdf", in: folder))
        await settle { model.busy }
        let lab = Host(MaskWorkspace(model: model), size: CGSize(width: 900, height: 700))
        defer { lab.close() }
        XCTAssertTrue(lab.has("Page 1 of 2"), "found: \(lab.texts)")
        XCTAssertTrue(lab.has("0 masks on page • 1/2 pages viewed"), "found: \(lab.texts)")
        model.addMask(from: .zero, to: CGPoint(x: 120, y: 80), width: 300, height: 400)
        lab.pump()
        XCTAssertTrue(lab.has("1 mask on page • 1/2 pages viewed"), "found: \(lab.texts)")
        XCTAssertTrue(lab.has("Experimental image-only PDF"))
        XCTAssertFalse(model.canExport, "unverified masking is never offered as a finished export")
        model.busy = true
        lab.pump()
        XCTAssertTrue(lab.has("Working locally"), "found: \(lab.texts)")
        model.busy = false
        model.error = "Synthetic failure"
        lab.pump()
        model.error = nil
        lab.pump()
    }

    func testAppCommandsAndSceneBuild() {
        let model = BinderModel()
        _ = BinderCommands(model: model).body
        _ = LegalBinderApp().body
    }
}
