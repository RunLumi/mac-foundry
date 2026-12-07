import Testing
import Foundation
@testable import FoundryCompare

@Test func normalizerRemovesProductionArtefacts() {
    let raw = "The \u{FB01}nal \u{201C}Agreement\u{201D} isn\u{2019}t\u{00A0}  bind\u{00AD}ing\r\n\tsigned\u{200B} here  \u{2028}now"
    #expect(TextNormalizer.normalize(raw) == "The final \"Agreement\" isn't binding\nsigned here\nnow")
}

@Test func quoteFoldingIsOnByDefaultAndCanBeDisabled() {
    let raw = "\u{2018}a\u{2019} \u{201C}b\u{201D}"
    #expect(TextNormalizer.normalize(raw) == "'a' \"b\"")
    #expect(TextNormalizer.normalize(raw, options: NormalizationOptions(foldQuotes: false)) == raw)
}

@Test func normalizerKeepsBlankLinesAsParagraphBreaks() {
    #expect(TextNormalizer.normalize("one\r\n\r\ntwo\rthree") == "one\n\ntwo\nthree")
}

@Test func tokenizerSplitsWordsWhitespaceAndPunctuation() {
    let tokens = Tokenizer.tokenize("The Supplier's fee is $10,000.00, payable in 30-day terms.")
    let visible = tokens.filter { $0.kind != .whitespace }
    #expect(visible.map(\.text) == ["The", "Supplier's", "fee", "is", "$", "10,000.00", ",", "payable", "in",
                                    "30-day", "terms", "."])
    #expect(visible.filter { $0.kind == .punctuation }.map(\.text) == ["$", ",", "."])
    #expect(tokens.filter { $0.kind == .whitespace }.count == 8)
    #expect(tokens.map(\.text).joined() == "The Supplier's fee is $10,000.00, payable in 30-day terms.")
}

@Test func tokenizerSeparatesTrailingHyphensAndClauseNumbers() {
    let words = Tokenizer.tokenize("12.3 (a) pre- and post-closing").filter { $0.kind != .whitespace }.map(\.text)
    #expect(words == ["12.3", "(", "a", ")", "pre", "-", "and", "post-closing"])
}

@Test func plainTextUsesBlankLinesAsParagraphsWhenPresent() throws {
    let wrapped = "1. Fees. The Client shall pay\nwithin thirty days.\n\n2. Term. Twelve months."
    let doc = try DocumentExtractor.extract(data: Data(wrapped.utf8), name: "a.md", format: .plainText)
    #expect(doc.paragraphs.map(\.text) == ["1. Fees. The Client shall pay within thirty days.", "2. Term. Twelve months."])
    #expect(doc.paragraphs.allSatisfy { $0.page == nil })
}

@Test func pdfParagraphHeuristicSplitsAtClausesAndDropsFolios() {
    let lines: [Substring] = ["Page 2 of 9", "1. Services. The Supplier shall provide the survey services in", "Schedule A.",
                              "(a) maps;", "2.1 Fees are", "payable monthly.", "", "- 2 -"]
    let paragraphs = PDFParagraphs.paragraphs(lines: lines, page: 2).map(\.text)
    #expect(paragraphs == ["1. Services. The Supplier shall provide the survey services in Schedule A.",
                           "(a) maps;", "2.1 Fees are payable monthly."])
}

@Test func onlyTheMatchingPageNumberIsDroppedAtPageEdges() {
    let lines: [Substring] = ["Fees are payable within", "30"]
    #expect(PDFParagraphs.dropPageNumbers(lines, page: 3) == lines)
    #expect(PDFParagraphs.dropPageNumbers(["Body text.", "3"], page: 3) == ["Body text."])
    #expect(PDFParagraphs.dropPageNumbers(["Page 2 of 9", "Body text."], page: 3) == ["Body text."])
    #expect(PDFParagraphs.dropPageNumbers(["Body text.", "2"], page: 3) == ["Body text.", "2"])
}
