import Foundation
import XCTest
@testable import ScreenText

final class ScreenTextPresentationTests: XCTestCase {
    func testStatsCountCharactersWordsAndLines() {
        let stats = OCRTextStats.make("Hello world\nSecond line")
        XCTAssertEqual(stats, OCRTextStats(characters: 23, words: 4, lines: 2))
    }

    func testStatsHandleEmptyAndTrailingNewlineText() {
        XCTAssertEqual(OCRTextStats.make(""), OCRTextStats(characters: 0, words: 0, lines: 0))
        XCTAssertEqual(OCRTextStats.make("a\n"), OCRTextStats(characters: 2, words: 1, lines: 2))
        XCTAssertEqual(OCRTextStats.make("  one   two  "), OCRTextStats(characters: 13, words: 2, lines: 1))
    }

    func testStatsSummaryAndCopyMessagesAreLocalizedStrings() {
        let summary = ScreenTextText.statsSummary(OCRTextStats(characters: 5, words: 2, lines: 1))
        XCTAssertEqual(summary, "5 characters · 2 words · 1 lines")
        XCTAssertEqual(ScreenTextText.copySuccess(), "Copied recognized text.")
        XCTAssertEqual(ScreenTextText.copyFailure(), "Copy failed; recognized text remains available here.")
        XCTAssertEqual(ScreenTextText.clipboardError, "No stable PNG or TIFF image under 64 MiB in clipboard.")
    }

    func testSuggestedNameDropsOnlyTheLastExtension() {
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: "Invoice March.png", isClipboard: false),
                       "Invoice March.txt")
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: "archive.tar.gz", isClipboard: false),
                       "archive.tar.txt")
    }

    func testSuggestedNameKeepsNamesWithoutExtension() {
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: "README", isClipboard: false), "README.txt")
    }

    func testSuggestedNameReplacesPathUnsafeCharacters() {
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: "a/b:c.jpg", isClipboard: false), "a-b-c.txt")
    }

    func testSuggestedNameFallsBackWhenNothingRemains() {
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: "", isClipboard: false), "ScreenText.txt")
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: ".png", isClipboard: false), "ScreenText.txt")
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: "   ", isClipboard: false), "ScreenText.txt")
    }

    func testSuggestedNameForPastedScreenshotIsClipboardText() {
        XCTAssertEqual(ScreenTextText.suggestedTextFileName(source: "Clipboard image", isClipboard: true),
                       String(localized: "Clipboard text") + ".txt")
    }
}
