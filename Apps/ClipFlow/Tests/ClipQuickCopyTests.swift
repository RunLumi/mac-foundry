import AppKit
import XCTest
@testable import ClipFlow

@MainActor
private final class QuickCopyTestPasteboard: ClipPasteboard {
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
final class ClipQuickCopyTests: XCTestCase {
    /// Captures `texts` in order, so the newest (last) text is listed first.
    private func makeHistory(_ texts: [String]) -> (ClipHistory, QuickCopyTestPasteboard) {
        let board = QuickCopyTestPasteboard()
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

    func testBadgesCoverTheFirstNineVisibleItems() {
        XCTAssertEqual(ClipQuickCopy.badge(forVisibleIndex: 0), "⌘1")
        XCTAssertEqual(ClipQuickCopy.badge(forVisibleIndex: 8), "⌘9")
        XCTAssertEqual(ClipQuickCopy.limit, 9)
    }

    func testBadgeIsNilOutsideTheFirstNine() {
        XCTAssertNil(ClipQuickCopy.badge(forVisibleIndex: 9))
        XCTAssertNil(ClipQuickCopy.badge(forVisibleIndex: -1))
    }

    func testCopyVisibleCopiesAndSelectsTheNthVisibleClip() {
        let (history, board) = makeHistory(["one", "two", "three"])
        XCTAssertEqual(history.clips.map(\.text), ["three", "two", "one"])

        history.copyVisible(at: 1)

        XCTAssertEqual(board.copiedText, "two")
        XCTAssertEqual(history.selectedClip?.text, "two")
        XCTAssertEqual(history.status, ClipCount.copiedBack(characters: 3))
    }

    func testCopyVisibleCountsOnlyItemsThatTheSearchShows() {
        let (history, board) = makeHistory(["alpha one", "beta", "alpha two"])
        history.query = "alpha"
        XCTAssertEqual(history.visibleClips.map(\.text), ["alpha two", "alpha one"])

        history.copyVisible(at: 1)

        XCTAssertEqual(board.copiedText, "alpha one")
        XCTAssertEqual(history.selectedClip?.text, "alpha one")
    }

    func testCopyVisibleCountsOnlyPinnedItemsWhenPinnedOnly() {
        let (history, board) = makeHistory(["one", "two", "three"])
        history.togglePinned(clip("one", in: history)!.id)
        history.togglePinned(clip("three", in: history)!.id)
        history.pinnedOnly = true
        XCTAssertEqual(history.visibleClips.map(\.text), ["three", "one"])

        history.copyVisible(at: 1)

        XCTAssertEqual(board.copiedText, "one")
        XCTAssertEqual(history.selectedClip?.text, "one")
    }

    func testCopyVisibleOutOfRangeDoesNothing() {
        let (history, board) = makeHistory(["alpha", "beta"])
        history.select(clip("beta", in: history)!.id)
        let changesBefore = board.changeCount
        let statusBefore = history.status
        let selectionBefore = history.selectedID

        history.copyVisible(at: 2)
        history.copyVisible(at: -1)

        XCTAssertNil(board.copiedText)
        XCTAssertEqual(board.changeCount, changesBefore)
        XCTAssertEqual(history.status, statusBefore)
        XCTAssertEqual(history.selectedID, selectionBefore)
    }

    func testCopyVisibleOnEmptyHistoryDoesNothing() {
        let (history, board) = makeHistory([])
        let changesBefore = board.changeCount

        history.copyVisible(at: 0)

        XCTAssertNil(board.copiedText)
        XCTAssertEqual(board.changeCount, changesBefore)
        XCTAssertNil(history.selectedID)
    }
}
