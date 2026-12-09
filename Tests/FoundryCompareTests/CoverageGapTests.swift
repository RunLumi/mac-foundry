import Testing
import Foundation
import AppKit
import CoreText
import CoreGraphics
import PDFKit
@testable import FoundryCompare

// MARK: Messages and small value types

@Test func everyCompareErrorNamesTheFileAndSaysWhatToDo() {
    let name = "draft.docx"
    let cases: [(CompareError, String)] = [
        (.unsupportedType(name: name), "is not a supported file"),
        (.unreadable(name: name), "could not be read"),
        (.empty(name: name), "contains no text to compare"),
        (.lockedPDF(name: name), "password-protected"),
        (.noTextLayer(name: name), "needs OCR"),
        (.tooManyPages(name: name, limit: 7), "more than 7 pages"),
        (.tooManyCharacters(name: name, limit: 9), "more than 9 characters"),
        (.fileTooLarge(name: name, limitMB: 3), "larger than 3 MB"),
        (.notUTF8(name: name), "not UTF-8"),
    ]
    for (error, fragment) in cases {
        let message = error.errorDescription ?? ""
        #expect(message.contains(fragment), "\(message)")
        #expect(message.contains(name), "\(message)")
    }
    #expect(CompareError.cannotRenderPDF.errorDescription == "The redline PDF could not be created. Nothing was saved.")
}

@Test func sourceFormatsNameAndDetectEveryExtension() {
    #expect(SourceFormat.allCases.map(\.displayName) == ["PDF", "Word (.docx)", "Word (.doc)", "RTF", "Plain text"])
    let expected: [String: SourceFormat] = ["PDF": .pdf, "docx": .docx, "Doc": .doc, "rtf": .rtf, "txt": .plainText,
                                            "text": .plainText, "md": .plainText, "markdown": .plainText]
    for (ext, format) in expected { #expect(SourceFormat.detect(pathExtension: ext) == format, "\(ext)") }
    #expect(SourceFormat.detect(pathExtension: "exe") == nil)
    #expect(SourceFormat.detect(pathExtension: "") == nil)
    for ext in SourceFormat.supportedExtensions { #expect(SourceFormat.detect(pathExtension: ext) != nil) }
}

private func makeChange(original: DocumentLocation?, revised: DocumentLocation?) -> Change {
    Change(id: 1, kind: .replacement, deletedText: "a", insertedText: "b", movedText: "", original: original,
           revised: revised, contextBefore: "", contextAfter: "", wordsRemoved: 1, wordsAdded: 1, redlineParagraph: 0)
}

@Test func locationLabelCoversEveryCombination() {
    let a = DocumentLocation(paragraph: 2, page: 1), b = DocumentLocation(paragraph: 3, page: nil)
    #expect(makeChange(original: a, revised: a).locationLabel == "¶2, p. 1")
    #expect(makeChange(original: a, revised: b).locationLabel == "original ¶2, p. 1 → revised ¶3")
    #expect(makeChange(original: a, revised: nil).locationLabel == "original ¶2, p. 1")
    #expect(makeChange(original: nil, revised: b).locationLabel == "revised ¶3")
    #expect(makeChange(original: nil, revised: nil).locationLabel == "")
}

@Test func changeLookupIsOneBasedAndBoundsChecked() throws {
    let result = try DocumentComparer().compare(SyntheticContract.document(SyntheticContract.original),
                                                SyntheticContract.document(SyntheticContract.revised))
    #expect(result.changes.count >= 2)
    #expect(result.change(1)?.id == 1)
    #expect(result.change(result.changes.count)?.id == result.changes.count)
    #expect(result.change(0) == nil)
    #expect(result.change(-1) == nil)
    #expect(result.change(result.changes.count + 1) == nil)
}

// MARK: Operations

private func token(_ text: String, word: Bool = true, paragraph: Int) -> DiffToken {
    DiffToken(id: 0, text: text, isWord: word, leadingSpace: false, paragraph: paragraph)
}

@Test func operationsReportTheirSourceParagraphs() {
    let t = token("x", paragraph: 4)
    #expect(RedlineOp.same(old: 1, new: 2).oldParagraph == 1)
    #expect(RedlineOp.same(old: 1, new: 2).newParagraph == 2)
    #expect(RedlineOp.moveSource(old: 3, new: 5).oldParagraph == 3)
    #expect(RedlineOp.moveSource(old: 3, new: 5).newParagraph == nil)
    #expect(RedlineOp.moveTarget(old: 3, new: 5).oldParagraph == nil)
    #expect(RedlineOp.moveTarget(old: 3, new: 5).newParagraph == 5)
    #expect(RedlineOp.equal(t, token("y", paragraph: 9)).oldParagraph == 4)
    #expect(RedlineOp.equal(t, token("y", paragraph: 9)).newParagraph == 9)
    #expect(RedlineOp.delete(t).oldParagraph == 4)
    #expect(RedlineOp.delete(t).newParagraph == nil)
    #expect(RedlineOp.insert(t).oldParagraph == nil)
    #expect(RedlineOp.insert(t).newParagraph == 4)
}

@Test func interleaveInsertsMarkersBeforeTheFirstLaterParagraph() {
    let ops: [RedlineOp] = [.same(old: 0, new: 0), .same(old: 2, new: 2), .same(old: 4, new: 4)]
    let early = RedlineOp.moveSource(old: 1, new: 9), late = RedlineOp.moveSource(old: 99, new: 9)
    let merged = DocumentComparer.interleave([(key: 1, op: early), (key: 99, op: late)], into: ops, key: \.oldParagraph)
    #expect(merged.map(\.oldParagraph) == [0, 1, 2, 4, 99], "marker 1 goes before ¶2; marker 99 trails")
    let unchanged = DocumentComparer.interleave([], into: ops, key: \.oldParagraph)
    #expect(unchanged.map(\.oldParagraph) == [0, 2, 4])
    // Operations without a paragraph on this side never trigger insertion.
    let inserts: [RedlineOp] = [.insert(token("n", paragraph: 0))]
    let kept = DocumentComparer.interleave([(key: 0, op: early)], into: inserts, key: \.oldParagraph)
    #expect(kept.count == 2 && kept.last?.oldParagraph == 1)
}

// MARK: Comparer behaviours

@Test func punctuationOnlyGapsBetweenEditsMergeIntoOneChange() throws {
    let result = try DocumentComparer().compare(SyntheticContract.document(["Pay alpha, beta today."]),
                                                SyntheticContract.document(["Pay gamma, delta today."]))
    #expect(result.changes.count == 1, "the comma between two replaced words does not split the change")
    #expect(result.changes.first?.kind == .replacement)
    #expect(result.changes.first?.deletedText == "alpha, beta")
    #expect(result.changes.first?.insertedText == "gamma, delta")
}

@Test func wordsBetweenEditsKeepThemSeparate() throws {
    let result = try DocumentComparer().compare(SyntheticContract.document(["Pay alpha now and beta later."]),
                                                SyntheticContract.document(["Pay gamma now and delta later."]))
    #expect(result.changes.count == 2)
}

@Test func zeroContextWordsYieldsEmptyContext() throws {
    let options = CompareOptions(contextWords: 0)
    #expect(options.contextWords == 0)
    let result = try DocumentComparer(options: options).compare(
        SyntheticContract.document(["one two three four five"], options: options),
        SyntheticContract.document(["one two THREE four five"], options: options))
    let change = try #require(result.changes.first)
    #expect(change.contextBefore.isEmpty && change.contextAfter.isEmpty)
    #expect(CompareOptions(contextWords: -3).contextWords == 0, "negative context is clamped")
}

// MARK: Extraction limits and failures

@Test func dataOverTheFileLimitIsRejectedWithItsLimitInMegabytes() {
    let tight = CompareOptions(limits: CompareLimits(maxFileBytes: 4 * 1_048_576))
    let big = Data(repeating: 0x41, count: 4 * 1_048_576 + 1)
    #expect(throws: CompareError.fileTooLarge(name: "big.txt", limitMB: 4)) {
        try DocumentExtractor.extract(data: big, name: "big.txt", format: .plainText, options: tight)
    }
}

@Test func fileOnDiskOverTheLimitDirectoriesAndUnreadableFilesAreRefused() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let tight = CompareOptions(limits: CompareLimits(maxFileBytes: 10))
    let big = folder.appendingPathComponent("big.txt")
    try Data(repeating: 0x41, count: 11).write(to: big)
    #expect(throws: CompareError.fileTooLarge(name: "big.txt", limitMB: 0)) { try DocumentExtractor.extract(from: big, options: tight) }

    let directory = folder.appendingPathComponent("looks-like.txt", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    #expect(throws: CompareError.unsupportedType(name: "looks-like.txt")) { try DocumentExtractor.extract(from: directory) }

    let locked = folder.appendingPathComponent("locked.txt")
    try Data("secret".utf8).write(to: locked)
    try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: locked.path)
    defer { try? FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: locked.path) }
    if (try? Data(contentsOf: locked)) == nil {
        #expect(throws: CompareError.unreadable(name: "locked.txt")) { try DocumentExtractor.extract(from: locked) }
    }
    let missing = folder.appendingPathComponent("missing.txt")
    #expect(throws: CompareError.unreadable(name: "missing.txt")) { try DocumentExtractor.extract(from: missing) }
}

@Test func textLongerThanFourBytesPerAllowedCharacterIsRejectedBeforeDecoding() {
    let tight = CompareOptions(limits: CompareLimits(maxCharacters: 10))
    #expect(throws: CompareError.tooManyCharacters(name: "a.txt", limit: 10)) {
        try DocumentExtractor.extract(data: Data(repeating: 0x41, count: 41), name: "a.txt", format: .plainText, options: tight)
    }
}

@Test func damagedWordFilesAndOversizedRichTextAreRejected() throws {
    #expect(throws: CompareError.unreadable(name: "a.doc")) {
        try DocumentExtractor.extract(data: Data("not a word file".utf8), name: "a.doc", format: .doc)
    }
    let rtf = try NSAttributedString(string: String(repeating: "word ", count: 20)).data(
        from: NSRange(location: 0, length: 100), documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf])
    let tight = CompareOptions(limits: CompareLimits(maxCharacters: 10))
    #expect(throws: CompareError.tooManyCharacters(name: "a.rtf", limit: 10)) {
        try DocumentExtractor.extract(data: rtf, name: "a.rtf", format: .rtf, options: tight)
    }
}

@Test func pdfTextBeyondTwiceTheCharacterLimitIsRejectedWhilePaging() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let pdf = folder.appendingPathComponent("long.pdf")
    try FixtureFiles.pdf(["This page carries a good deal more than ten characters of text."], to: pdf)
    let tight = CompareOptions(limits: CompareLimits(maxCharacters: 10))
    #expect(throws: CompareError.tooManyCharacters(name: "long.pdf", limit: 10)) {
        try DocumentExtractor.extract(from: pdf, options: tight)
    }
}

@Test func pdfWithoutPagesIsNotComparable() throws {
    let data = NSMutableData()
    var box = CGRect(x: 0, y: 0, width: 100, height: 100)
    let consumer = try #require(CGDataConsumer(data: data as CFMutableData))
    let context = try #require(CGContext(consumer: consumer, mediaBox: &box, nil))
    context.closePDF()
    #expect(throws: CompareError.self) {
        try DocumentExtractor.extract(data: data as Data, name: "none.pdf", format: .pdf)
    }
}

@Test func pageNumbersAfterLeadingBlankLinesAreStillDropped() {
    let lines: [Substring] = ["", "1", "Body text here", "", ""]
    #expect(PDFParagraphs.dropPageNumbers(lines, page: 1) == ["Body text here"])
    #expect(PDFParagraphs.dropPageNumbers(["Body", "30"], page: 3) == ["Body", "30"], "a real value is kept")
}

// MARK: Normalisation, tokenising, alignment

@Test func nonBreakingHyphenFoldsToHyphenAndWhitespaceRunsAreOneToken() {
    #expect(TextNormalizer.normalize("non\u{2011}compete") == "non-compete")
    let tokens = Tokenizer.tokenize("a \t\n  b")
    #expect(tokens.map(\.kind) == [.word, .whitespace, .word])
    #expect(tokens[1].text == " \t\n  ")
}

@Test func longestIncreasingPicksTheLongestRisingRun() {
    func pairs(_ bs: [Int]) -> [Match] { bs.enumerated().map { Match(a: $0.offset, b: $0.element) } }
    #expect(SequenceAligner.longestIncreasing([]).isEmpty)
    #expect(SequenceAligner.longestIncreasing(pairs([0, 1, 2, 3])).map(\.b) == [0, 1, 2, 3])
    #expect(SequenceAligner.longestIncreasing(pairs([3, 2, 1, 0])).count == 1)
    #expect(SequenceAligner.longestIncreasing(pairs([2, 5, 3, 7, 4, 8, 1])).map(\.b) == [2, 3, 4, 8])
    #expect(SequenceAligner.longestIncreasing(pairs([5, 1, 2, 0, 3])).map(\.b) == [1, 2, 3])
}

@Test func largeRegionsWithoutUniqueAnchorsMatchNothing() throws {
    let a = (0..<800).map { $0 % 2 == 0 ? 1 : 2 }, b = (0..<800).map { $0 % 2 == 0 ? 2 : 1 }
    #expect(a.count + b.count > SequenceAligner.directLimit)
    #expect(try SequenceAligner.matches(a, b).isEmpty, "no anchor means no safe alignment, not a wrong one")
}

// MARK: Redline rendering helpers

@Test func clipTruncatesOnlyOverTheLimit() {
    #expect(RedlineContent.clip("short") == "short")
    #expect(RedlineContent.clip(String(repeating: "x", count: 280)).count == 280)
    let clipped = RedlineContent.clip(String(repeating: "x", count: 281))
    #expect(clipped.count == 281 && clipped.hasSuffix("…"))
}

@Test func documentDescriptionPluralisesPages() {
    func info(pages: Int?) -> DocumentInfo {
        DocumentInfo(name: "a", format: .pdf, sha256: "", pageCount: pages, paragraphCount: 2, wordCount: 5)
    }
    #expect(RedlineContent.describe(info(pages: 1)) == "PDF · 1 page · 2 paragraphs · 5 words")
    #expect(RedlineContent.describe(info(pages: 3)) == "PDF · 3 pages · 2 paragraphs · 5 words")
    #expect(RedlineContent.describe(info(pages: nil)) == "PDF · 2 paragraphs · 5 words")
}

@Test func footerNamesAreShortenedPastThirtySixCharacters() throws {
    let long = String(repeating: "n", count: 40) + ".txt"
    let a = try SyntheticContract.document(["one"], name: long), b = try SyntheticContract.document(["two"], name: "b.txt")
    let result = try DocumentComparer().compare(a, b)
    let title = RedlinePDF.footerTitle(result)
    #expect(title == "Redline: " + String(repeating: "n", count: 35) + "… → b.txt")
}

@Test func decoratingAFrameWithNoLinesDrawsNothing() throws {
    let empty = NSAttributedString(string: "")
    let framesetter = CTFramesetterCreateWithAttributedString(empty as CFAttributedString)
    let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: 0, length: 0), CGPath(rect: RedlinePDF.bodyRect, transform: nil), nil)
    let data = NSMutableData()
    var box = CGRect(origin: .zero, size: RedlinePDF.pageSize)
    let consumer = try #require(CGDataConsumer(data: data as CFMutableData))
    let context = try #require(CGContext(consumer: consumer, mediaBox: &box, nil))
    context.beginPDFPage(nil)
    RedlinePDF.decorate(frame, origin: .zero, style: RedlineStyle(), in: context)
    context.endPDFPage()
    context.closePDF()
    #expect(PDFDocument(data: data as Data)?.pageCount == 1)
}

@Test func bridgeAndSplitOnlyTreatUnchangedPunctuationAsBridgeable() {
    let punctuation = token(",", word: false, paragraph: 0), word = token("and", paragraph: 0)
    #expect(DocumentComparer.isBridge([.equal(punctuation, punctuation)]))
    #expect(!DocumentComparer.isBridge([.equal(word, word)]), "a word between edits keeps them apart")
    #expect(!DocumentComparer.isBridge([.delete(punctuation)]), "only unchanged tokens can bridge")
    #expect(!DocumentComparer.isBridge(Array(repeating: .equal(punctuation, punctuation), count: DocumentComparer.bridgeLimit + 1)))
    #expect(DocumentComparer.split(.equal(punctuation, punctuation)).count == 2)
    #expect(DocumentComparer.split(.delete(word)).count == 1, "non-equal operations pass through unchanged")
}
