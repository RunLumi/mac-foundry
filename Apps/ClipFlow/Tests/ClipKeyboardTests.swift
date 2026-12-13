import AppKit
import XCTest
@testable import ClipFlow

@MainActor
private final class KeyboardTestPasteboard: ClipPasteboard {
    private(set) var changeCount = 0
    private(set) var typeNames: Set<String> = []
    private(set) var plainText: String?
    private(set) var copiedText: String?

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
        copiedText = text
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
final class ClipKeyboardTests: XCTestCase {
    /// Captures `texts` in order, so the newest (last) text is listed first.
    private func makeHistory(_ texts: [String]) -> (ClipHistory, KeyboardTestPasteboard) {
        let board = KeyboardTestPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)
        for (offset, text) in texts.enumerated() {
            board.externalWrite(text)
            history.tick(at: start.advanced(by: .seconds(offset + 1)))
        }
        history.pauseCapture()
        return (history, board)
    }

    private func clip(_ text: String, in history: ClipHistory) -> Clip? {
        history.clips.first { $0.text == text }
    }

    func testSelectNextFromNothingSelectsFirstVisibleClip() {
        let (history, _) = makeHistory(["one", "two", "three"])
        XCTAssertEqual(history.clips.map(\.text), ["three", "two", "one"])

        history.selectNext()
        XCTAssertEqual(history.selectedClip?.text, "three")
    }

    func testSelectPreviousFromNothingSelectsFirstVisibleClip() {
        let (history, _) = makeHistory(["one", "two", "three"])

        history.selectPrevious()
        XCTAssertEqual(history.selectedClip?.text, "three")
    }

    func testMovementClampsAtBothEndsWithoutWrapping() {
        let (history, _) = makeHistory(["one", "two", "three"])

        for _ in 0..<5 { history.selectNext() }
        XCTAssertEqual(history.selectedClip?.text, "one", "Moving past the last item must stay on it.")

        for _ in 0..<5 { history.selectPrevious() }
        XCTAssertEqual(history.selectedClip?.text, "three", "Moving past the first item must stay on it.")
    }

    func testMovementFollowsTheSearchFilter() {
        let (history, _) = makeHistory(["alpha one", "beta", "alpha two"])
        XCTAssertEqual(history.clips.map(\.text), ["alpha two", "beta", "alpha one"])

        history.query = "alpha"
        history.selectNext()
        XCTAssertEqual(history.selectedClip?.text, "alpha two")

        history.selectNext()
        XCTAssertEqual(history.selectedClip?.text, "alpha one")

        history.selectNext()
        XCTAssertEqual(history.selectedClip?.text, "alpha one", "The hidden item must not be reachable.")
    }

    func testMovementFollowsThePinnedOnlyFilter() {
        let (history, _) = makeHistory(["one", "two", "three"])
        history.togglePinned(clip("one", in: history)!.id)
        history.togglePinned(clip("three", in: history)!.id)

        history.pinnedOnly = true
        history.selectNext()
        XCTAssertEqual(history.selectedClip?.text, "three")

        history.selectNext()
        XCTAssertEqual(history.selectedClip?.text, "one")
    }

    func testFilterThatHidesTheSelectedClipClearsSelection() {
        let (history, _) = makeHistory(["alpha", "beta"])
        history.select(clip("beta", in: history)!.id)

        history.query = "alpha"
        XCTAssertNil(history.selectedID)
        XCTAssertFalse(history.hasSelection)
    }

    func testFilterThatKeepsTheSelectedClipKeepsSelection() {
        let (history, _) = makeHistory(["alpha", "beta"])
        let alpha = clip("alpha", in: history)!.id
        history.select(alpha)

        history.query = "alp"
        XCTAssertEqual(history.selectedID, alpha)
    }

    func testPinnedOnlyHidingTheSelectedClipClearsSelection() {
        let (history, _) = makeHistory(["alpha", "beta"])
        history.select(clip("alpha", in: history)!.id)

        history.pinnedOnly = true
        XCTAssertNil(history.selectedID)
    }

    func testUnpinningInPinnedOnlyViewClearsHiddenSelection() {
        let (history, _) = makeHistory(["alpha", "beta"])
        history.togglePinned(clip("alpha", in: history)!.id)
        history.pinnedOnly = true
        history.select(clip("alpha", in: history)!.id)

        history.togglePinSelection()
        XCTAssertNil(history.selectedID)
    }

    func testCopySelectionWritesSelectedTextToPasteboard() {
        let (history, board) = makeHistory(["alpha", "beta"])
        history.select(clip("beta", in: history)!.id)

        history.copySelection()
        XCTAssertEqual(board.copiedText, "beta")
    }

    func testCopySelectionIsNoOpWithoutSelection() {
        let (history, board) = makeHistory(["alpha"])
        let changesBefore = board.changeCount

        history.copySelection()
        XCTAssertNil(board.copiedText)
        XCTAssertEqual(board.changeCount, changesBefore)
    }

    func testTogglePinSelectionActsOnSelectedClip() {
        let (history, _) = makeHistory(["alpha", "beta"])
        history.select(clip("beta", in: history)!.id)

        history.togglePinSelection()
        XCTAssertEqual(clip("beta", in: history)?.pinned, true)
        XCTAssertEqual(clip("alpha", in: history)?.pinned, false)

        history.togglePinSelection()
        XCTAssertEqual(clip("beta", in: history)?.pinned, false)
    }

    func testTogglePinSelectionIsNoOpWithoutSelection() {
        let (history, _) = makeHistory(["alpha"])

        history.togglePinSelection()
        XCTAssertEqual(history.pinnedCount, 0)
    }

    func testRemoveSelectionRemovesSelectedClipAndClearsSelection() {
        let (history, _) = makeHistory(["alpha", "beta"])
        history.select(clip("beta", in: history)!.id)

        history.removeSelection()
        XCTAssertNil(clip("beta", in: history))
        XCTAssertFalse(history.hasSelection)
        XCTAssertTrue(history.canUndoRemove)
    }

    func testRemoveSelectionIsNoOpWithoutSelection() {
        let (history, _) = makeHistory(["alpha", "beta"])

        history.removeSelection()
        XCTAssertEqual(history.clips.count, 2)
        XCTAssertFalse(history.canUndoRemove)
    }

    func testRequestSearchFocusIncrementsToken() {
        let (history, _) = makeHistory([])
        let before = history.searchFocusToken

        history.requestSearchFocus()
        history.requestSearchFocus()
        XCTAssertEqual(history.searchFocusToken, before + 2)
    }
}
