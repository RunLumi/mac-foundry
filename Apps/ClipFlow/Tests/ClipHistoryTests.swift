import AppKit
import XCTest
@testable import ClipFlow

@MainActor
final class MockClipPasteboard: ClipPasteboard {
    private(set) var changeCount = 0
    private(set) var typeNames: Set<String> = []
    var onPlainTextRead: (() -> Void)?
    private var storedText: String?
    var plainText: String? {
        get { onPlainTextRead?(); return storedText }
        set { storedText = newValue }
    }
    private(set) var copiedText: String?
    private enum PendingWriteFailure {
        case noOwnerChange
        case concurrentWrite(String)
    }
    private var pendingWriteFailure: PendingWriteFailure?

    func externalWrite(_ text: String, types: Set<String> = ["public.utf8-plain-text"]) {
        plainText = text
        typeNames = types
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
        if let failure = pendingWriteFailure {
            pendingWriteFailure = nil
            if case .concurrentWrite(let replacement) = failure {
                externalWrite(replacement)
            }
            return false
        }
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

    func failNextWriteWithoutOwnershipChange() {
        pendingWriteFailure = .noOwnerChange
    }

    func failNextWriteWithConcurrentText(_ text: String) {
        pendingWriteFailure = .concurrentWrite(text)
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

    func testSystemPasteboardAdapterCapturesAndCopiesBackOnUniquePasteboard() throws {
        let board = NSPasteboard.withUniqueName()
        defer { board.releaseGlobally() }

        let adapter = SystemClipPasteboard(board: board)
        let history = ClipHistory(pasteboard: adapter)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.declareTypes([.string], owner: nil)
        XCTAssertTrue(board.setString("synthetic external copy", forType: .string))
        history.tick(at: start.advanced(by: .seconds(1)))

        let item = try XCTUnwrap(history.clips.first)
        XCTAssertEqual(item.text, "synthetic external copy")
        history.copyBack(item.id)
        XCTAssertEqual(board.string(forType: .string), "synthetic external copy")
        XCTAssertEqual(history.status, "Copied selected text back to the clipboard.")
        history.pauseCapture()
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

    func testFailedCopyBackRestoresPreviousClipboardTextIfOwnershipIsUnchanged() throws {
        let board = MockClipPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.externalWrite("recover this")
        history.tick(at: start.advanced(by: .seconds(1)))
        let item = try XCTUnwrap(history.clips.first)
        board.externalWrite("previous clipboard")
        board.failNextWriteWithoutOwnershipChange()

        history.copyBack(item.id)

        XCTAssertEqual(board.plainText, "previous clipboard")
        XCTAssertEqual(history.status, "Could not copy this item back to the clipboard.")
    }

    func testFailedCopyBackDoesNotOverwriteConcurrentClipboardOwner() throws {
        let board = MockClipPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.externalWrite("recover this")
        history.tick(at: start.advanced(by: .seconds(1)))
        let item = try XCTUnwrap(history.clips.first)
        board.externalWrite("previous clipboard")
        board.failNextWriteWithConcurrentText("new app clipboard")

        history.copyBack(item.id)

        XCTAssertEqual(board.plainText, "new app clipboard")
        XCTAssertEqual(history.status, "Could not copy this item back to the clipboard.")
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
