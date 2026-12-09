import Testing
import Foundation
@testable import FoundryCompare

@Test func pdfExtractionKeepsPageNumbersAcrossPages() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = folder.appendingPathComponent("MSA v1.pdf")
    try FixtureFiles.pdf(SyntheticContract.original, to: url, page: CGSize(width: 320, height: 180))
    let doc = try DocumentExtractor.extract(from: url)
    let pages = try #require(doc.pageCount)
    #expect(doc.format == .pdf && pages >= 2)
    let first = try #require(doc.paragraphs.first)
    #expect(first.page == 1 && first.text.hasPrefix("MASTER SERVICES AGREEMENT"))
    let last = try #require(doc.paragraphs.last)
    #expect(pages >= 3 && last.text.contains("Governing law") && (last.page ?? 0) >= 2)
    #expect(doc.paragraphs.count == SyntheticContract.original.count - 1, "title joins the first sentence; nothing else")
    #expect(doc.paragraphs.map { $0.page ?? 0 } == doc.paragraphs.map { $0.page ?? 0 }.sorted())
    #expect(!doc.paragraphs.contains { $0.text.hasPrefix("- ") }, "page folios are not text to compare")
}

@Test func pdfAgainstPlainTextOfSameContractHasNoChanges() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let pdf = folder.appendingPathComponent("MSA v1.pdf"), txt = folder.appendingPathComponent("MSA v1.txt")
    try FixtureFiles.pdf(SyntheticContract.original, to: pdf)
    try FixtureFiles.text(SyntheticContract.original, to: txt)
    let result = try DocumentComparer().compare(originalURL: pdf, revisedURL: txt)
    #expect(result.isIdentical, "reflowed PDF lines must not show up as changes")
}

@Test func pdfToWordRevisionReportsPagesAndOriginalsStayUntouched() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let pdf = folder.appendingPathComponent("MSA v1.pdf"), docx = folder.appendingPathComponent("MSA v2.docx")
    try FixtureFiles.pdf(SyntheticContract.original, to: pdf)
    try FixtureFiles.docx(SyntheticContract.revised, to: docx)
    let before = try [pdf, docx].map(SyntheticContract.digest)
    let result = try DocumentComparer().compare(originalURL: pdf, revisedURL: docx)
    #expect(result.changes.map(\.kind) == [.replacement, .deletion, .insertion, .move])
    #expect(result.changes[0].original?.page != nil && result.changes[0].revised?.page == nil)
    #expect(result.original.sha256 == before[0] && result.revised.sha256 == before[1])
    #expect(try [pdf, docx].map(SyntheticContract.digest) == before, "originals must be untouched")
}

@Test func docxRoundTripsThroughOfficeOpenXML() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = folder.appendingPathComponent("MSA v2.docx")
    try FixtureFiles.docx(SyntheticContract.revised, to: url)
    let doc = try DocumentExtractor.extract(from: url)
    #expect(doc.format == .docx && doc.pageCount == nil)
    #expect(doc.paragraphs.map(\.text) == SyntheticContract.revised)
    let text = try DocumentComparer().compare(SyntheticContract.document(SyntheticContract.revised), doc)
    #expect(text.isIdentical)
}

@Test func rtfIsReadThroughTheTextSystem() throws {
    let rtf = Data(#"{\rtf1\ansi {\b 1. Fees.} The Client shall pay.\par 2. Term. Twelve months.\par}"#.utf8)
    let doc = try DocumentExtractor.extract(data: rtf, name: "a.rtf", format: .rtf)
    #expect(doc.paragraphs.map(\.text) == ["1. Fees. The Client shall pay.", "2. Term. Twelve months."])
}

@Test func emptyFileIsRejected() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = folder.appendingPathComponent("empty.txt")
    try Data().write(to: url)
    #expect(throws: CompareError.empty(name: "empty.txt")) { try DocumentExtractor.extract(from: url) }
    let blank = folder.appendingPathComponent("blank.txt")
    try Data(" \n\t\n".utf8).write(to: blank)
    #expect(throws: CompareError.empty(name: "blank.txt")) { try DocumentExtractor.extract(from: blank) }
}

@Test func unsupportedTypeIsRejectedBeforeReading() {
    let url = URL(fileURLWithPath: "/nonexistent/Contract.pages")
    #expect(throws: CompareError.unsupportedType(name: "Contract.pages")) { try DocumentExtractor.extract(from: url) }
}

@Test func textlessPDFAsksForOCR() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = folder.appendingPathComponent("scan.pdf")
    try FixtureFiles.imageOnlyPDF(to: url)
    #expect(throws: CompareError.noTextLayer(name: "scan.pdf")) { try DocumentExtractor.extract(from: url) }
    #expect(CompareError.noTextLayer(name: "scan.pdf").errorDescription?.contains("needs OCR") == true)
}

@Test func lockedPDFIsRejected() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = folder.appendingPathComponent("locked.pdf")
    let lock = UUID().uuidString  // random per run; the test only needs a locked PDF
    try FixtureFiles.imageOnlyPDF(to: url, password: lock)
    #expect(throws: CompareError.lockedPDF(name: "locked.pdf")) { try DocumentExtractor.extract(from: url) }
}

@Test func limitsRejectOversizedInputs() throws {
    let tight = CompareOptions(limits: CompareLimits(maxPages: 1, maxCharacters: 40, maxFileBytes: 1_048_576))
    let long = Data(String(repeating: "Clause text. ", count: 10).utf8)
    #expect(throws: CompareError.tooManyCharacters(name: "a.txt", limit: 40)) {
        try DocumentExtractor.extract(data: long, name: "a.txt", format: .plainText, options: tight)
    }
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let pdf = folder.appendingPathComponent("long.pdf")
    try FixtureFiles.pdf(SyntheticContract.original, to: pdf)
    #expect(throws: CompareError.tooManyPages(name: "long.pdf", limit: 1)) {
        try DocumentExtractor.extract(from: pdf, options: tight)
    }
}

@Test func invalidUTF8AndDamagedFilesAreRejected() {
    #expect(throws: CompareError.notUTF8(name: "a.txt")) {
        try DocumentExtractor.extract(data: Data([0x41, 0xFF, 0xFE, 0xC0]), name: "a.txt", format: .plainText)
    }
    #expect(throws: CompareError.unreadable(name: "a.pdf")) {
        try DocumentExtractor.extract(data: Data("not a pdf".utf8), name: "a.pdf", format: .pdf)
    }
    #expect(throws: CompareError.unreadable(name: "a.docx")) {
        try DocumentExtractor.extract(data: Data("not a zip".utf8), name: "a.docx", format: .docx)
    }
}
