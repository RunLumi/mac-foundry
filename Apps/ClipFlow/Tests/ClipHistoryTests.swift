import XCTest
@testable import ClipFlow

@MainActor
private final class MockClipPasteboard: ClipPasteboard {
    private(set) var changeCount = 0
    private(set) var typeNames: Set<String> = []
    private(set) var plainText: String?
    private(set) var copiedText: String?
    var copySucceeds = true

    func externalWrite(_ text: String, types: Set<String> = ["public.utf8-plain-text"]) {
        plainText = text
        typeNames = types
        changeCount += 1
    }

    @discardableResult
    func copy(_ text: String) -> Bool {
        guard copySucceeds else { return false }
        copiedText = text
        plainText = text
        typeNames = ["public.utf8-plain-text"]
        changeCount += 1
        return true
    }
}

@MainActor
final class ClipHistoryTests: XCTestCase {
    func testCaptureRequiresExplicitStartAndPauseStopsCollection() {
        let board = MockClipPasteboard()
        board.externalWrite("pre-existing clipboard")
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now

        history.tick(at: start)
        XCTAssertTrue(history.clips.isEmpty)
        history.startCapture(at: start)
        history.tick(at: start)
        XCTAssertTrue(history.clips.isEmpty, "Starting capture must not import existing clipboard contents.")

        board.externalWrite("first copy")
        history.tick(at: start.advanced(by: .seconds(1)))
        XCTAssertEqual(history.clips.map(\.text), ["first copy"])

        history.pauseCapture()
        board.externalWrite("copy after pause")
        history.tick(at: start.advanced(by: .seconds(2)))
        XCTAssertEqual(history.clips.map(\.text), ["first copy"])
    }

    func testWindowCloseKeepsMenuBarSessionAndAutoPauseStopsIt() {
        let board = MockClipPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.externalWrite("before close")
        history.tick(at: start.advanced(by: .seconds(1)))
        history.mainWindowDidClose()
        XCTAssertTrue(history.isCapturing)
        XCTAssertEqual(history.clips.map(\.text), ["before close"])

        board.externalWrite("after close")
        history.tick(at: start.advanced(by: .seconds(2)))
        XCTAssertEqual(history.clips.map(\.text), ["after close", "before close"])

        history.tick(at: start.advanced(by: .seconds(900)))
        XCTAssertFalse(history.isCapturing)
        board.externalWrite("after auto-pause")
        history.tick(at: start.advanced(by: .seconds(901)))
        XCTAssertEqual(history.clips.map(\.text), ["after close", "before close"])
    }

    func testClearRemovesHistoryWithoutSilentlyPausingCapture() {
        let board = MockClipPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.externalWrite("first")
        history.tick(at: start.advanced(by: .seconds(1)))
        history.clearHistory()
        XCTAssertTrue(history.clips.isEmpty)
        XCTAssertTrue(history.isCapturing)

        board.externalWrite("second")
        history.tick(at: start.advanced(by: .seconds(2)))
        XCTAssertEqual(history.clips.map(\.text), ["second"])
    }

    func testCopyBackDoesNotCaptureItsOwnPasteboardWrite() throws {
        let board = MockClipPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.externalWrite("recover this")
        history.tick(at: start.advanced(by: .seconds(1)))
        let item = try XCTUnwrap(history.clips.first)
        history.copyBack(item.id)
        XCTAssertEqual(board.copiedText, "recover this")

        history.tick(at: start.advanced(by: .seconds(2)))
        XCTAssertEqual(history.clips.count, 1)
        XCTAssertEqual(history.clips.first?.id, item.id)
    }

    func testSearchAndPinnedFilterShareTheSameHistory() {
        let board = MockClipPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.externalWrite("alpha note")
        history.tick(at: start.advanced(by: .seconds(1)))
        guard let alpha = history.clips.first else { return XCTFail("Missing alpha fixture") }
        board.externalWrite("beta note")
        history.tick(at: start.advanced(by: .seconds(2)))
        history.togglePinned(alpha.id)

        history.query = "alpha"
        XCTAssertEqual(history.visibleClips.map(\.text), ["alpha note"])
        history.pinnedOnly = true
        XCTAssertEqual(history.visibleClips.map(\.text), ["alpha note"])
        history.query = "beta"
        XCTAssertTrue(history.visibleClips.isEmpty)
    }
}
