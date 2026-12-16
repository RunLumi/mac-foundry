import AppKit
import XCTest
@testable import ClipFlow

@MainActor
private final class EmptyStateTestPasteboard: ClipPasteboard {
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
final class ClipEmptyStateTests: XCTestCase {
    private func makeHistory(_ texts: [String]) -> ClipHistory {
        let board = EmptyStateTestPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)
        for (offset, text) in texts.enumerated() {
            board.externalWrite(text)
            history.tick(at: start.advanced(by: .seconds(offset + 1)))
        }
        history.pauseCapture()
        return history
    }

    // MARK: resolve

    func testNoClipsWithCaptureOffIsCaptureOff() {
        XCTAssertEqual(
            ClipEmptyState.resolve(clipCount: 0, visibleCount: 0, isCapturing: false, hasSelection: false),
            .captureOff
        )
    }

    func testNoClipsWithCaptureOnIsWaitingForCopies() {
        XCTAssertEqual(
            ClipEmptyState.resolve(clipCount: 0, visibleCount: 0, isCapturing: true, hasSelection: false),
            .waitingForCopies
        )
    }

    func testClipsHiddenByFilterIsNoMatchesWhetherOrNotSomethingIsSelected() {
        XCTAssertEqual(
            ClipEmptyState.resolve(clipCount: 3, visibleCount: 0, isCapturing: true, hasSelection: false),
            .noMatches
        )
        XCTAssertEqual(
            ClipEmptyState.resolve(clipCount: 3, visibleCount: 0, isCapturing: false, hasSelection: true),
            .noMatches
        )
    }

    func testVisibleClipsWithoutSelectionIsNothingSelected() {
        XCTAssertEqual(
            ClipEmptyState.resolve(clipCount: 3, visibleCount: 2, isCapturing: true, hasSelection: false),
            .nothingSelected
        )
    }

    func testVisibleClipsWithSelectionHasNoEmptyState() {
        XCTAssertNil(ClipEmptyState.resolve(clipCount: 3, visibleCount: 2, isCapturing: true, hasSelection: true))
        XCTAssertNil(ClipEmptyState.resolve(clipCount: 3, visibleCount: 2, isCapturing: false, hasSelection: true))
    }

    // MARK: copy and actions

    func testEveryStateHasATitleSymbolAndDetail() {
        let states: [ClipEmptyState] = [.captureOff, .waitingForCopies, .noMatches, .nothingSelected]
        for state in states {
            XCTAssertFalse(state.title.isEmpty, "\(state) title")
            XCTAssertFalse(state.systemImage.isEmpty, "\(state) symbol")
            XCTAssertFalse(state.detail.isEmpty, "\(state) detail")
        }
    }

    func testOnlyCaptureOffAndNoMatchesOfferAnAction() {
        XCTAssertEqual(ClipEmptyState.captureOff.action, .startCapture)
        XCTAssertNotNil(ClipEmptyState.captureOff.actionTitle)
        XCTAssertEqual(ClipEmptyState.noMatches.action, .clearFilters)
        XCTAssertNotNil(ClipEmptyState.noMatches.actionTitle)

        XCTAssertNil(ClipEmptyState.waitingForCopies.action)
        XCTAssertNil(ClipEmptyState.waitingForCopies.actionTitle)
        XCTAssertNil(ClipEmptyState.nothingSelected.action)
        XCTAssertNil(ClipEmptyState.nothingSelected.actionTitle)
    }

    // MARK: clearFilters

    func testClearFiltersResetsSearchAndPinnedOnly() {
        let history = makeHistory(["alpha", "beta"])
        history.query = "zzz"
        history.pinnedOnly = true
        XCTAssertTrue(history.visibleClips.isEmpty)

        history.clearFilters()

        XCTAssertEqual(history.query, "")
        XCTAssertFalse(history.pinnedOnly)
        XCTAssertEqual(history.visibleClips.map(\.text), ["beta", "alpha"])
    }

    func testClearFiltersMovesNoMatchesToNothingSelected() {
        let history = makeHistory(["alpha", "beta"])
        history.query = "zzz"
        XCTAssertEqual(
            ClipEmptyState.resolve(
                clipCount: history.clips.count,
                visibleCount: history.visibleClips.count,
                isCapturing: history.isCapturing,
                hasSelection: history.hasSelection
            ),
            .noMatches
        )

        history.clearFilters()

        XCTAssertEqual(
            ClipEmptyState.resolve(
                clipCount: history.clips.count,
                visibleCount: history.visibleClips.count,
                isCapturing: history.isCapturing,
                hasSelection: history.hasSelection
            ),
            .nothingSelected
        )
    }
}
