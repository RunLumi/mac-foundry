import AppKit
import XCTest
@testable import ClipFlow

@MainActor
private final class AccessibilityTestPasteboard: ClipPasteboard {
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

private let startMessage = "Capturing new plain-text copies. Auto-pause is set for 15 minutes."
private let fixedDate = Date(timeIntervalSince1970: 1_800_000_000)

@MainActor
final class ClipAccessibilityTests: XCTestCase {
    // MARK: Remaining minutes

    func testRemainingMinutesIsNilWhenCaptureIsOff() {
        let history = ClipHistory(pasteboard: AccessibilityTestPasteboard())
        XCTAssertNil(history.remainingMinutes(at: ContinuousClock.now))
    }

    func testRemainingMinutesRoundsUpThroughTheSession() {
        let history = ClipHistory(pasteboard: AccessibilityTestPasteboard())
        let start = ContinuousClock.now
        history.startCapture(at: start)

        // Seconds left = 900 - elapsed; minutes = ceil(seconds left / 60).
        XCTAssertEqual(history.remainingMinutes(at: start), 15)
        XCTAssertEqual(history.remainingMinutes(at: start.advanced(by: .seconds(1))), 15)
        XCTAssertEqual(history.remainingMinutes(at: start.advanced(by: .seconds(60))), 14)
        XCTAssertEqual(history.remainingMinutes(at: start.advanced(by: .seconds(61))), 14)
        XCTAssertEqual(history.remainingMinutes(at: start.advanced(by: .milliseconds(840_500))), 1)
        XCTAssertEqual(history.remainingMinutes(at: start.advanced(by: .seconds(840))), 1)
        XCTAssertEqual(history.remainingMinutes(at: start.advanced(by: .seconds(899))), 1)
    }

    func testRemainingMinutesShowsOneAtTheDeadlineBeforeTheTickPauses() {
        let board = AccessibilityTestPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        XCTAssertEqual(history.remainingMinutes(at: start.advanced(by: .seconds(900))), 1)
        history.tick(at: start.advanced(by: .seconds(900)))
        XCTAssertNil(history.remainingMinutes(at: start.advanced(by: .seconds(900))))
    }

    func testRemainingMinutesIsNilAfterPause() {
        let history = ClipHistory(pasteboard: AccessibilityTestPasteboard())
        let start = ContinuousClock.now
        history.startCapture(at: start)
        history.pauseCapture()
        XCTAssertNil(history.remainingMinutes(at: start.advanced(by: .seconds(1))))
    }

    // MARK: Capture labels

    func testCaptureLabelDescribesOffAndRemainingTime() {
        XCTAssertEqual(ClipAccessibility.captureLabel(isCapturing: false, remainingMinutes: nil), "Capture off")
        XCTAssertEqual(ClipAccessibility.captureLabel(isCapturing: false, remainingMinutes: 5), "Capture off")
        XCTAssertEqual(ClipAccessibility.captureLabel(isCapturing: true, remainingMinutes: 1), "Capturing, 1 minute left")
        XCTAssertEqual(ClipAccessibility.captureLabel(isCapturing: true, remainingMinutes: 12), "Capturing, 12 minutes left")
        XCTAssertEqual(ClipAccessibility.captureLabel(isCapturing: true, remainingMinutes: nil), "Capturing")
    }

    func testCaptureTitleShowsTimeLeftOnlyWhileCapturing() {
        XCTAssertEqual(ClipAccessibility.captureTitle(isCapturing: false, remainingMinutes: nil), "Capture for 15 min")
        XCTAssertEqual(ClipAccessibility.captureTitle(isCapturing: true, remainingMinutes: 12), "Capturing · 12 min left")
        XCTAssertEqual(ClipAccessibility.captureTitle(isCapturing: true, remainingMinutes: 1), "Capturing · 1 min left")
        XCTAssertEqual(ClipAccessibility.captureTitle(isCapturing: true, remainingMinutes: nil), "Capturing")
    }

    // MARK: Row labels

    func testRowLabelMarksPinnedItemsAndSingleCopies() {
        let time = fixedDate.formatted(date: .omitted, time: .shortened)
        let clip = Clip(text: "Invoice INV-2041", date: fixedDate, pinned: true, copyCount: 1)
        XCTAssertEqual(ClipAccessibility.rowLabel(for: clip), "Pinned. Invoice INV-2041. Copied at \(time).")
    }

    func testRowLabelReportsRepeatedCopies() {
        let time = fixedDate.formatted(date: .omitted, time: .shortened)
        let clip = Clip(text: "Meeting link", date: fixedDate, pinned: false, copyCount: 3)
        XCTAssertEqual(ClipAccessibility.rowLabel(for: clip), "Meeting link. Copied 3 times, last at \(time).")
    }

    func testSpokenTextKeepsTextOfExactlyTheLimit() {
        let text = String(repeating: "y", count: ClipAccessibility.spokenCharacterLimit)
        XCTAssertEqual(ClipAccessibility.spokenText(text), text)
    }

    func testSpokenTextTruncatesAtEightyWholeCharacters() {
        let text = String(repeating: "x", count: 80) + "TAIL"
        XCTAssertEqual(ClipAccessibility.spokenText(text), String(repeating: "x", count: 80) + "…")

        let emoji = String(repeating: "👍🏽", count: 81)
        XCTAssertEqual(ClipAccessibility.spokenText(emoji), String(repeating: "👍🏽", count: 80) + "…")
    }

    func testSpokenTextReplacesLineBreaksWithSpaces() {
        XCTAssertEqual(ClipAccessibility.spokenText("Line one\nLine two\r\nLine three"), "Line one Line two Line three")
    }

    func testRowLabelUsesShortenedAndFlattenedText() {
        let time = fixedDate.formatted(date: .omitted, time: .shortened)
        let clip = Clip(text: "a\nb", date: fixedDate)
        XCTAssertEqual(ClipAccessibility.rowLabel(for: clip), "a b. Copied at \(time).")
    }

    // MARK: Announcements

    func testAnnouncesCaptureStartAndPauseOnlyOnStateChange() {
        let board = AccessibilityTestPasteboard()
        let history = ClipHistory(pasteboard: board)
        var messages: [String] = []
        history.announce = { messages.append($0) }
        let start = ContinuousClock.now

        history.startCapture(at: start)
        XCTAssertEqual(messages, [startMessage])

        board.externalWrite("captured")
        history.tick(at: start.advanced(by: .seconds(1)))
        XCTAssertEqual(history.clips.map(\.text), ["captured"])
        XCTAssertEqual(messages.count, 1, "Capture ticks must not announce.")

        history.pauseCapture()
        XCTAssertEqual(messages.count, 2)
        XCTAssertEqual(messages.last, "Capture paused. History remains in memory until cleared or ClipFlow quits.")

        history.pauseCapture()
        XCTAssertEqual(messages.count, 2, "Pausing while capture is already off must not announce.")
    }

    func testAnnouncesAutoPauseOnce() {
        let board = AccessibilityTestPasteboard()
        let history = ClipHistory(pasteboard: board)
        var messages: [String] = []
        history.announce = { messages.append($0) }
        let start = ContinuousClock.now
        history.startCapture(at: start)

        history.tick(at: start.advanced(by: .seconds(899)))
        XCTAssertEqual(messages.count, 1, "No announcement before the 15 minutes end.")

        history.tick(at: start.advanced(by: .seconds(900)))
        XCTAssertFalse(history.isCapturing)
        XCTAssertEqual(messages, [startMessage, "Capture paused after 15 minutes."])

        history.tick(at: start.advanced(by: .seconds(901)))
        XCTAssertEqual(messages.count, 2, "Ticks after auto-pause must not announce.")
    }
}
