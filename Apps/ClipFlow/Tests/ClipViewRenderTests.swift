import AppKit
import SwiftUI
import XCTest
@testable import ClipFlow

/// Renders the real views offscreen against a synthetic pasteboard so view bodies execute
/// for every state: empty, populated, selected, pinned, capturing and filtered-out.
@MainActor
final class ClipViewRenderTests: XCTestCase {
    private func render<V: View>(_ view: V, size: CGSize) {
        let host = NSHostingView(rootView: view)
        host.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        host.layoutSubtreeIfNeeded()
        XCTAssertGreaterThan(host.fittingSize.width, 0)
        window.contentView = nil
    }

    private func history(capturing: Bool) -> (ClipHistory, MockClipPasteboard, ContinuousClock.Instant) {
        let board = MockClipPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        if capturing { history.startCapture(at: start) }
        return (history, board, start)
    }

    func testDeskRendersEmptyAndPopulatedStates() {
        let (history, board, start) = history(capturing: true)
        render(ClipDesk(history: history), size: CGSize(width: 820, height: 550))

        board.externalWrite("first clip")
        history.tick(at: start.advanced(by: .seconds(1)))
        board.externalWrite("second clip")
        history.tick(at: start.advanced(by: .seconds(2)))
        history.togglePinned(history.clips[0].id)
        history.select(history.clips[0].id)
        render(ClipDesk(history: history), size: CGSize(width: 820, height: 550))

        history.select(history.clips[1].id)
        render(ClipDesk(history: history), size: CGSize(width: 820, height: 550))
        history.pauseCapture()
        render(ClipDesk(history: history), size: CGSize(width: 820, height: 550))
    }

    func testMenuBarViewRendersEmptyPopulatedAndPinnedStates() {
        let (history, board, start) = history(capturing: false)
        render(ClipMenuBarView(history: history), size: CGSize(width: 400, height: 500))
        history.startCapture(at: start)
        render(ClipMenuBarView(history: history), size: CGSize(width: 400, height: 500))

        board.externalWrite("menu clip")
        history.tick(at: start.advanced(by: .seconds(1)))
        board.externalWrite("pinned clip")
        history.tick(at: start.advanced(by: .seconds(2)))
        history.togglePinned(history.clips[0].id)
        render(ClipMenuBarView(history: history), size: CGSize(width: 400, height: 500))
        history.query = "no match"
        render(ClipMenuBarView(history: history), size: CGSize(width: 400, height: 500))
        history.pauseCapture()
    }
}
