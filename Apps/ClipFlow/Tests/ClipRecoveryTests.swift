import AppKit
import XCTest
@testable import ClipFlow

@MainActor
private final class RecoveryTestPasteboard: ClipPasteboard {
    private(set) var changeCount = 0
    private(set) var typeNames: Set<String> = []
    private(set) var plainText: String?

    func externalWrite(_ text: String) {
        plainText = text
        typeNames = ["public.utf8-plain-text"]
        changeCount += 1
    }

    func prepareForStringWrite() -> Int {
        plainText = nil
        typeNames = []
        changeCount += 1
        return changeCount
    }

    @discardableResult
    func setPlainText(_ text: String) -> Bool {
        plainText = text
        typeNames = ["public.utf8-plain-text"]
        changeCount += 1
        return true
    }

    @discardableResult
    func copy(_ text: String) -> Bool {
        ClipPasteboardCopy.replaceText(text, on: self)
    }
}

@MainActor
final class ClipRecoveryTests: XCTestCase {
    private var board: RecoveryTestPasteboard!
    private var history: ClipHistory!
    private var start: ContinuousClock.Instant!
    private var step = 0

    /// Called first in every test. No setUp/tearDown override: their isolation differs between Xcode 16 and 27.
    private func prepare() {
        board = RecoveryTestPasteboard()
        history = ClipHistory(pasteboard: board)
        start = ContinuousClock.now
        step = 0
        history.startCapture(at: start)
    }

    /// Captures one synthetic copy, advancing the synthetic clock by one second per call.
    private func capture(_ text: String) {
        step += 1
        board.externalWrite(text)
        history.tick(at: start.advanced(by: .seconds(step)))
    }

    private func id(of text: String) -> UUID? {
        history.clips.first { $0.text == text }?.id
    }

    private var texts: [String] { history.clips.map(\.text) }

    func testUndoRestoresRemovedClipAtOriginalIndexWithPinAndCopyCount() {
        prepare()
        capture("a")
        capture("b")
        capture("b")
        capture("c")
        // Order is now c, b (copied twice), a.
        history.togglePinned(id(of: "b")!)
        history.select(id(of: "b"))
        history.remove(id(of: "b")!)
        XCTAssertEqual(texts, ["c", "a"])
        XCTAssertNil(history.selectedID)
        XCTAssertTrue(history.canUndoRemove)

        history.undoRemove()

        XCTAssertEqual(texts, ["c", "b", "a"])
        XCTAssertEqual(history.clips[1].copyCount, 2)
        XCTAssertTrue(history.clips[1].pinned)
        XCTAssertEqual(history.selectedID, history.clips[1].id, "A clip that was selected when removed is reselected.")
        XCTAssertFalse(history.canUndoRemove)
        XCTAssertEqual(history.status, "Restored the removed item.")
    }

    func testUndoDoesNotReselectWhenClipWasNotSelected() {
        prepare()
        capture("a")
        capture("b")
        history.select(id(of: "a"))
        history.remove(id(of: "b")!)
        history.undoRemove()
        XCTAssertEqual(texts, ["b", "a"])
        XCTAssertEqual(history.selectedID, id(of: "a"))
    }

    func testUndoAfterClearHistoryDoesNothingAndClipStaysGone() {
        prepare()
        capture("secret one")
        capture("secret two")
        history.remove(id(of: "secret one")!)
        XCTAssertTrue(history.canUndoRemove)

        history.clearHistory()
        XCTAssertFalse(history.canUndoRemove)
        history.undoRemove()

        XCTAssertTrue(history.clips.isEmpty)
        XCTAssertFalse(history.canUndoRemove)
    }

    func testClearUnpinnedDropsUndoBuffer() {
        prepare()
        capture("a")
        capture("b")
        history.remove(id(of: "a")!)
        history.clearUnpinned()
        XCTAssertFalse(history.canUndoRemove)
        history.undoRemove()
        XCTAssertTrue(history.clips.isEmpty)
    }

    func testPauseCaptureDropsUndoBuffer() {
        prepare()
        capture("a")
        capture("b")
        history.remove(id(of: "a")!)
        history.pauseCapture()
        XCTAssertFalse(history.canUndoRemove)
        history.startCapture(at: start.advanced(by: .seconds(100)))
        history.undoRemove()
        XCTAssertEqual(texts, ["b"])
    }

    func testAutoPauseDropsUndoBuffer() {
        prepare()
        capture("a")
        capture("b")
        history.remove(id(of: "a")!)
        history.tick(at: start.advanced(by: .seconds(900)))
        XCTAssertFalse(history.isCapturing)
        XCTAssertFalse(history.canUndoRemove)
        history.undoRemove()
        XCTAssertEqual(texts, ["b"])
    }

    func testNextCaptureDropsUndoBuffer() {
        prepare()
        capture("a")
        capture("b")
        history.remove(id(of: "a")!)
        capture("c")
        XCTAssertFalse(history.canUndoRemove)
        history.undoRemove()
        XCTAssertEqual(texts, ["c", "b"])
    }

    func testSecondRemoveReplacesUndoBuffer() {
        prepare()
        capture("a")
        capture("b")
        capture("c")
        history.remove(id(of: "a")!)
        history.remove(id(of: "c")!)
        history.undoRemove()
        XCTAssertEqual(texts, ["c", "b"], "Only the second removal is restored.")
        XCTAssertFalse(history.canUndoRemove)
    }

    func testClearUnpinnedKeepsPinnedClipsInOrderWithPluralStatus() {
        prepare()
        capture("a")
        capture("b")
        capture("c")
        capture("d")
        capture("e")
        history.togglePinned(id(of: "d")!)
        history.togglePinned(id(of: "b")!)
        history.query = "keep query"

        history.clearUnpinned()

        XCTAssertEqual(texts, ["d", "b"])
        XCTAssertEqual(history.query, "keep query")
        XCTAssertEqual(history.status, "Cleared 3 unpinned items. Pinned items kept.")
    }

    func testClearUnpinnedUsesSingularStatusAndClearsSelectionOfRemovedClip() {
        prepare()
        capture("a")
        capture("b")
        capture("c")
        capture("d")
        history.togglePinned(id(of: "d")!)
        history.togglePinned(id(of: "c")!)
        history.togglePinned(id(of: "b")!)
        history.select(id(of: "a"))

        history.clearUnpinned()

        XCTAssertEqual(texts, ["d", "c", "b"])
        XCTAssertNil(history.selectedID)
        XCTAssertEqual(history.status, "Cleared 1 unpinned item. Pinned items kept.")
    }

    func testClearUnpinnedKeepsSelectionOfPinnedClip() {
        prepare()
        capture("a")
        capture("b")
        history.togglePinned(id(of: "a")!)
        history.select(id(of: "a"))
        history.clearUnpinned()
        XCTAssertEqual(history.selectedID, id(of: "a"))
    }

    func testPinnedAndUnpinnedCounts() {
        prepare()
        XCTAssertEqual(history.pinnedCount, 0)
        XCTAssertEqual(history.unpinnedCount, 0)
        capture("a")
        capture("b")
        capture("c")
        history.togglePinned(id(of: "a")!)
        XCTAssertEqual(history.pinnedCount, 1)
        XCTAssertEqual(history.unpinnedCount, 2)
    }
}
