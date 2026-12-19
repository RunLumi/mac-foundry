import AppKit
import ApplicationServices
import SwiftUI
import XCTest
@testable import PhotoTidy

/// Renders real views off-screen so their bodies run. Each test asserts what a state puts on screen, or
/// how a small component reacts to its binding and closures. Scan logic lives in tested helpers elsewhere.
@MainActor
final class ViewTests: XCTestCase {
    /// SwiftUI builds its accessibility tree only once an accessibility client asks for it. Asking our own
    /// process through the AX API counts as a client and needs no Accessibility permission.
    private static func enableSwiftUIAccessibility() {
        var windows: CFTypeRef?
        _ = AXUIElementCopyAttributeValue(AXUIElementCreateApplication(getpid()), kAXWindowsAttribute as CFString,
                                          &windows)
    }

    @MainActor private struct Host<Content: View> {
        let window: NSWindow
        let view: NSHostingView<Content>

        init(_ content: Content, size: CGSize = CGSize(width: 900, height: 700)) {
            ViewTests.enableSwiftUIAccessibility()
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

        /// Every accessibility label, title and value reachable in the rendered tree.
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

        /// Presses the first accessibility element whose label or title is exactly `name`, as VoiceOver would.
        @discardableResult func press(_ name: String) -> Bool {
            func find(_ element: Any?, depth: Int) -> NSObject? {
                guard depth < 40, let object = element as? NSObject else { return nil }
                for key in ["accessibilityLabel", "accessibilityTitle"] where object.responds(to: NSSelectorFromString(key)) {
                    if object.value(forKey: key) as? String == name { return object }
                }
                guard object.responds(to: NSSelectorFromString("accessibilityChildren")),
                      let children = object.value(forKey: "accessibilityChildren") as? [Any] else { return nil }
                for child in children { if let hit = find(child, depth: depth + 1) { return hit } }
                return nil
            }
            guard let element = find(view, depth: 0) as? NSAccessibilityElementProtocol else { return false }
            let pressed = (element as? NSAccessibilityButton)?.accessibilityPerformPress()
                ?? ((element as AnyObject).accessibilityPerformPress?() ?? false)
            pump()
            return pressed
        }

        func close() { window.contentView = nil; window.close() }
    }

    /// Stands in for the bound selection and counts Reveal Both presses, so tests observe the real closures.
    @MainActor private final class Selection {
        var value: String?
        var reveals = 0
    }

    private func pairBar(_ ids: [String], _ box: Selection) -> PairBar {
        PairBar(
            ids: ids,
            selected: Binding(get: { box.value }, set: { box.value = $0 }),
            revealBoth: { box.reveals += 1 }
        )
    }

    private func date(_ seconds: TimeInterval) -> Date { Date(timeIntervalSince1970: seconds) }

    // MARK: Desks in their empty states

    func testDuplicateDeskEmptyStateNamesTheReviewAndPromisesNoChanges() {
        let host = Host(DuplicateDesk())
        defer { host.close() }
        XCTAssertTrue(host.has("Duplicate photo review"), "found: \(host.texts)")
        XCTAssertTrue(host.has("Your images stay yours"), "found: \(host.texts)")
    }

    func testSimilarDeskEmptyStateExplainsTheScan() {
        let host = Host(SimilarDesk())
        defer { host.close() }
        XCTAssertTrue(host.has("Compare similar photos"), "found: \(host.texts)")
        XCTAssertTrue(host.has("Find visual lookalikes"), "found: \(host.texts)")
    }

    func testFolderDropHintRendersAndStaysOutOfAccessibility() {
        let size = CGSize(width: 400, height: 240)
        let host = Host(FolderDropHint(), size: size)
        defer { host.close() }
        XCTAssertGreaterThan(host.view.bounds.width, 0)
        XCTAssertFalse(host.has("Drop a folder to scan"), "the hint is accessibilityHidden: \(host.texts)")
    }

    // MARK: PairBar

    func testPairBarShowsPositionAndControlsForTheSelectedPair() {
        let box = Selection()
        box.value = "b"
        let bar = pairBar(["a", "b", "c"], box)
        let host = Host(bar, size: CGSize(width: 700, height: 120))
        defer { host.close() }
        XCTAssertTrue(host.has("Pair 2 of 3"), "found: \(host.texts)")
        XCTAssertTrue(host.has("Previous Pair"), "found: \(host.texts)")
        XCTAssertTrue(host.has("Next Pair"), "found: \(host.texts)")
        XCTAssertTrue(host.has("Reveal Both in Finder"), "found: \(host.texts)")
    }

    func testPairBarStepsThroughThePairsAndStopsAtTheEnds() {
        let box = Selection()
        box.value = "b"
        let bar = pairBar(["a", "b", "c"], box)
        let host = Host(bar, size: CGSize(width: 700, height: 120))
        defer { host.close() }

        bar.next()
        XCTAssertEqual(box.value, "c")
        bar.previous()
        bar.previous()
        XCTAssertEqual(box.value, "a")
        bar.previous()
        XCTAssertEqual(box.value, "a", "the first pair has no earlier pair")
    }

    func testPairBarButtonsDriveSelectionAndRevealBoth() {
        let box = Selection()
        box.value = "b"
        let host = Host(pairBar(["a", "b", "c"], box), size: CGSize(width: 700, height: 120))
        defer { host.close() }

        XCTAssertTrue(host.press("Next Pair"), "found: \(host.texts)")
        XCTAssertEqual(box.value, "c")
        XCTAssertTrue(host.press("Reveal Both in Finder"), "found: \(host.texts)")
        XCTAssertEqual(box.reveals, 1, "Reveal Both calls the closure once and opens nothing itself")
    }

    func testPairBarWithoutSelectionHidesThePositionAndStartsAtTheFirstPair() {
        let box = Selection()
        let bar = pairBar(["a", "b", "c"], box)
        let host = Host(bar, size: CGSize(width: 700, height: 120))
        defer { host.close() }
        XCTAssertFalse(host.has(" of 3"), "no position is shown without a selection: \(host.texts)")

        bar.next()
        XCTAssertEqual(box.value, "a", "with no selection, stepping forward selects the first pair")
    }

    // MARK: CopyDateLine

    func testCopyDateLineShowsTheCreatedCaptionAndOldestMarker() throws {
        let dates = CopyDates(created: date(1_700_000_000), modified: nil)
        let caption = try XCTUnwrap(CopyFacts.caption(dates))
        let host = Host(CopyDateLine(dates: dates, isOldest: true), size: CGSize(width: 500, height: 80))
        defer { host.close() }
        XCTAssertTrue(host.has(caption), "found: \(host.texts)")
        XCTAssertTrue(host.has("Oldest copy"), "found: \(host.texts)")
    }

    func testCopyDateLineFallsBackToTheModifiedCaption() throws {
        let dates = CopyDates(created: nil, modified: date(1_700_000_000))
        let caption = try XCTUnwrap(CopyFacts.caption(dates))
        let host = Host(CopyDateLine(dates: dates, isOldest: false), size: CGSize(width: 500, height: 80))
        defer { host.close() }
        XCTAssertTrue(host.has(caption), "found: \(host.texts)")
        XCTAssertFalse(host.has("Oldest copy"), "found: \(host.texts)")
    }

    func testCopyDateLineWithNoDatesAndNotOldestShowsNothing() {
        let host = Host(CopyDateLine(dates: nil, isOldest: false), size: CGSize(width: 500, height: 80))
        defer { host.close() }
        XCTAssertFalse(host.has("Created"), "found: \(host.texts)")
        XCTAssertFalse(host.has("Modified"), "found: \(host.texts)")
        XCTAssertFalse(host.has("Oldest copy"), "found: \(host.texts)")
    }
}
