import AppKit
import XCTest
@testable import ClipFlow

@MainActor
private final class CopyBackTestPasteboard: ClipPasteboard {
    private(set) var changeCount = 0
    private(set) var typeNames: Set<String> = []
    private(set) var plainText: String?
    private(set) var copiedText: String?
    /// When true, every string write fails and leaves the pasteboard untouched.
    var failWrites = false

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
        guard !failWrites else { return false }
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
final class ClipCopyBackTests: XCTestCase {
    private struct Fixture {
        let history: ClipHistory
        let board: CopyBackTestPasteboard
        let start: ContinuousClock.Instant
    }

    /// Starts capture, then captures each text once through the synthetic pasteboard. Capture stays on.
    private func makeFixture(_ texts: [String]) -> Fixture {
        let board = CopyBackTestPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)
        for (offset, text) in texts.enumerated() {
            board.externalWrite(text)
            history.tick(at: start.advanced(by: .seconds(offset + 1)))
        }
        return Fixture(history: history, board: board, start: start)
    }

    /// Records every announcement made after this call.
    private func recordAnnouncements(_ history: ClipHistory) -> () -> [String] {
        var messages: [String] = []
        history.announce = { messages.append($0) }
        return { messages }
    }

    private func clip(_ text: String, in history: ClipHistory) -> Clip? {
        history.clips.first { $0.text == text }
    }

    func testCopyBackStatusNamesTheCharacterCountAndIsAnnounced() {
        let fixture = makeFixture(["hello world"])
        let announced = recordAnnouncements(fixture.history)
        let item = clip("hello world", in: fixture.history)!

        fixture.history.copyBack(item.id)

        XCTAssertEqual(fixture.history.status, "Copied 11 characters back to the clipboard.")
        XCTAssertEqual(announced(), [fixture.history.status])
    }

    func testCopyBackStatusUsesSingularForOneCharacter() {
        let fixture = makeFixture(["x"])
        let item = clip("x", in: fixture.history)!

        fixture.history.copyBack(item.id)

        XCTAssertEqual(fixture.history.status, "Copied 1 character back to the clipboard.")
        XCTAssertEqual(ClipCount.copiedTrimmed(characters: 1), "Copied trimmed text, 1 character.")
    }

    func testTrimmedCopyWritesTrimmedTextAndLeavesClipsUnchanged() {
        let fixture = makeFixture(["  spaced out\n"])
        let history = fixture.history
        let clipsBefore = history.clips
        let item = clip("  spaced out\n", in: history)!

        history.copyBack(item.id, trimmed: true)

        XCTAssertEqual(fixture.board.copiedText, "spaced out")
        XCTAssertEqual(history.clips, clipsBefore)
        XCTAssertEqual(history.status, "Copied trimmed text, 10 characters.")
    }

    func testTrimmedCopyWithNothingToTrimWritesNothing() {
        let fixture = makeFixture(["plain"])
        let history = fixture.history
        let announced = recordAnnouncements(history)
        let statusBefore = history.status
        let changesBefore = fixture.board.changeCount
        let item = clip("plain", in: history)!

        history.copyBack(item.id, trimmed: true)

        XCTAssertNil(fixture.board.copiedText)
        XCTAssertEqual(fixture.board.changeCount, changesBefore)
        XCTAssertEqual(history.status, statusBefore)
        XCTAssertEqual(announced(), [])
    }

    func testCanCopyTrimmedSelectionFollowsTheSelectedClip() {
        let fixture = makeFixture(["  padded ", "clean"])
        let history = fixture.history

        XCTAssertFalse(history.canCopyTrimmedSelection, "Nothing selected.")

        history.select(clip("  padded ", in: history)!.id)
        XCTAssertTrue(history.canCopyTrimmedSelection)

        history.select(clip("clean", in: history)!.id)
        XCTAssertFalse(history.canCopyTrimmedSelection)
    }

    func testCopyTrimmedSelectionWritesTrimmedSelectedText() {
        let fixture = makeFixture(["alpha", "\tbeta\n"])
        let history = fixture.history
        history.select(clip("\tbeta\n", in: history)!.id)

        history.copyTrimmedSelection()

        XCTAssertEqual(fixture.board.copiedText, "beta")
        XCTAssertEqual(history.status, "Copied trimmed text, 4 characters.")
    }

    func testFailedCopyKeepsFailureStatusAndAnnouncesIt() {
        let fixture = makeFixture(["alpha"])
        let history = fixture.history
        let announced = recordAnnouncements(history)
        fixture.board.failWrites = true
        let item = clip("alpha", in: history)!

        history.copyBack(item.id)

        XCTAssertEqual(history.status, "Could not copy this item back to the clipboard.")
        XCTAssertEqual(announced(), ["Could not copy this item back to the clipboard."])
    }

    func testFailedTrimmedCopyAnnouncesFailure() {
        let fixture = makeFixture(["  alpha  "])
        let history = fixture.history
        let announced = recordAnnouncements(history)
        fixture.board.failWrites = true
        let item = clip("  alpha  ", in: history)!

        history.copyBack(item.id, trimmed: true)

        XCTAssertEqual(history.status, "Could not copy this item back to the clipboard.")
        XCTAssertEqual(announced(), ["Could not copy this item back to the clipboard."])
    }

    func testTrimmedCopyIsNotCapturedBackAsANewClip() {
        let fixture = makeFixture(["  padded  "])
        let history = fixture.history
        history.select(clip("  padded  ", in: history)!.id)
        XCTAssertEqual(history.clips.count, 1)

        history.copyTrimmedSelection()
        history.tick(at: fixture.start.advanced(by: .seconds(10)))

        XCTAssertEqual(history.clips.count, 1, "The text written by Copy Trimmed must not become a new clip.")
        XCTAssertEqual(fixture.board.copiedText, "padded")
    }
}
