import XCTest
@testable import ScreenText

final class OCRTextCleanupTests: XCTestCase {
    func testWrappedLinesJoinIntoOneLine() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("The quick brown\nfox jumps over"), "The quick brown fox jumps over")
    }

    func testParagraphsSeparatedByBlankLinesKeepExactlyOneBlankLine() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("Alpha one\nalpha two\n\nBeta"), "Alpha one alpha two\n\nBeta")
    }

    func testSeveralBlankAndWhitespaceOnlyLinesCountAsOneParagraphBreak() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("Alpha\n\n\n   \n\t\nBeta"), "Alpha\n\nBeta")
    }

    func testHyphenBeforeLowercaseIsRemovedAndWordsJoin() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("This is an exam-\nple"), "This is an example")
    }

    func testHyphenBeforeUppercaseOrDigitIsKeptWithoutSpace() {
        // A capital or digit after the break suggests a compound term, so the hyphen stays.
        XCTAssertEqual(OCRTextCleanup.joinedLines("Caused by COVID-\n19"), "Caused by COVID-19")
        XCTAssertEqual(OCRTextCleanup.joinedLines("well-\nKnown"), "well-Known")
    }

    func testHyphenAfterNonLetterJoinsWithSpace() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("Total 5 -\n2 items"), "Total 5 - 2 items")
    }

    func testJapaneseLinesJoinWithoutSpaces() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("日本語の\nテキスト"), "日本語のテキスト")
    }

    func testCJKNextToLatinJoinsWithSpace() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("日本語の\nabc"), "日本語の abc")
    }

    func testTabsAndRepeatedSpacesCollapseAndEdgesTrim() {
        XCTAssertEqual(OCRTextCleanup.joinedLines("  a\t\tb   c  \n\t d  "), "a b c d")
    }

    func testJoiningIsIdempotent() {
        let messy = "  Title   line\n\n\nexam-\nple of wrap\n   \n日本語の\nテキスト\n\nCOVID-\n19  "
        let once = OCRTextCleanup.joinedLines(messy)
        XCTAssertEqual(OCRTextCleanup.joinedLines(once), once)
        XCTAssertEqual(once, "Title line\n\nexample of wrap\n\n日本語のテキスト\n\nCOVID-19")
    }

    func testEmptyAndWhitespaceOnlyTextBecomeEmpty() {
        XCTAssertEqual(OCRTextCleanup.joinedLines(""), "")
        XCTAssertEqual(OCRTextCleanup.joinedLines(" \n\t\n  "), "")
    }
}
