import XCTest
@testable import ClipFlow

@MainActor
private final class FactsTestPasteboard: ClipPasteboard {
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

final class ClipFactsTests: XCTestCase {
    func testLinkIsRecognisedOnlyForHTTPAndHTTPSWithAHost() {
        XCTAssertEqual(ClipFacts(text: "https://example.com/release-notes").kind, .link)
        XCTAssertEqual(ClipFacts(text: "  https://example.com  \n").kind, .link, "Surrounding whitespace is trimmed before classification.")
        XCTAssertEqual(ClipFacts(text: "ftp://example.com").kind, .text)
        XCTAssertEqual(ClipFacts(text: "https://").kind, .text)
    }

    func testEmailAddressAndNumbersAreClassified() {
        XCTAssertEqual(ClipFacts(text: "name@example.com").kind, .emailAddress)
        XCTAssertEqual(ClipFacts(text: "12,500.75").kind, .number)
        XCTAssertEqual(ClipFacts(text: "-42").kind, .number)
    }

    func testMultilineTextCountsLinesAcrossCRLF() {
        let facts = ClipFacts(text: "line one\r\nline two")
        XCTAssertEqual(facts.kind, .multiline)
        XCTAssertEqual(facts.lines, 2)
    }

    func testPlainSentenceCountsWordsAndIsText() {
        let facts = ClipFacts(text: "Meeting moved to Thursday")
        XCTAssertEqual(facts.kind, .text)
        XCTAssertEqual(facts.words, 4)
        XCTAssertEqual(facts.lines, 1)
    }

    func testTrailingLineBreakDoesNotAddALine() {
        let trailing = ClipFacts(text: "a\n")
        XCTAssertEqual(trailing.lines, 1)
        XCTAssertEqual(trailing.edgeWhitespaceNote, "Ends with a line break.")
        XCTAssertEqual(ClipFacts(text: "a\nb").lines, 2)
    }

    func testEdgeWhitespaceNotes() {
        XCTAssertEqual(ClipFacts(text: "a  ").edgeWhitespaceNote, "Ends with spaces.")
        XCTAssertEqual(ClipFacts(text: " a").edgeWhitespaceNote, "Starts with spaces or a line break.")
        XCTAssertNil(ClipFacts(text: "a").edgeWhitespaceNote)
    }

    func testCharactersAreUserPerceivedCharacters() {
        let facts = ClipFacts(text: "👍🏽 ok")
        XCTAssertEqual(facts.characters, 4)
    }

    func testSummaryUsesSingularForms() {
        XCTAssertEqual(ClipFacts(text: "a").summary, "1 character · 1 word · 1 line")
    }

    func testSummaryUsesPluralForms() {
        XCTAssertEqual(ClipFacts(text: "one two\nthree").summary, "13 characters · 3 words · 2 lines")
    }
}

@MainActor
final class ClipFactsCaptureTests: XCTestCase {
    func testRecopyingTextIncrementsCopyCountAndKeepsPinState() {
        let board = FactsTestPasteboard()
        let history = ClipHistory(pasteboard: board)
        let start = ContinuousClock.now
        history.startCapture(at: start)

        board.externalWrite("alpha")
        history.tick(at: start.advanced(by: .seconds(1)))
        let alphaID = history.clips[0].id
        history.togglePinned(alphaID)

        board.externalWrite("beta")
        history.tick(at: start.advanced(by: .seconds(2)))

        board.externalWrite("alpha")
        history.tick(at: start.advanced(by: .seconds(3)))
        history.pauseCapture()

        XCTAssertEqual(history.clips.map(\.text), ["alpha", "beta"])
        XCTAssertEqual(history.clips[0].copyCount, 2)
        XCTAssertEqual(history.clips[1].copyCount, 1)
        XCTAssertTrue(history.clips[0].pinned, "Re-copying must keep the pin state.")
    }
}
