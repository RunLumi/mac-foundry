import Testing
import Foundation
import PDFKit
@testable import FoundryCompare

private let fixedDate = Date(timeIntervalSince1970: 1_796_000_000)

private func pdfText(_ data: Data) throws -> (PDFDocument, String) {
    let doc = try #require(PDFDocument(data: data))
    let text = (0..<doc.pageCount).compactMap { doc.page(at: $0)?.string }.joined(separator: "\n")
    return (doc, text)
}

@Test func redlinePDFOpensAndCarriesChangesCountsAndHashes() throws {
    let result = try DocumentComparer().compare(SyntheticContract.document(SyntheticContract.original, name: "MSA v1.txt"),
                                                SyntheticContract.document(SyntheticContract.revised, name: "MSA v2.txt"))
    let (doc, text) = try pdfText(try RedlinePDF.render(result, generatedAt: fixedDate))
    #expect(doc.pageCount >= 2, "change list starts on its own page")
    for expected in ["Redline comparison", "MSA v1.txt", "MSA v2.txt", result.original.sha256, result.revised.sha256,
                     "4 changes", "forty-five", "thirty", "and use it only for this Agreement", "5A. Insurance",
                     "Moved from original", "Legend", "Text comparison only", "Change list (4)", "Page 1 of"] {
        #expect(text.contains(expected), "missing \(expected)")
    }
    let last = try #require(doc.page(at: doc.pageCount - 1)?.string)
    #expect(last.contains("Page \(doc.pageCount) of \(doc.pageCount)"))
}

@Test func identicalRedlineSaysSoWithoutClaimingMore() throws {
    let doc = try SyntheticContract.document(SyntheticContract.original)
    let result = try DocumentComparer().compare(doc, doc)
    let (_, text) = try pdfText(try RedlinePDF.render(result, generatedAt: fixedDate))
    #expect(text.contains("0 changes"))
    #expect(text.contains("No differences were found in the compared text"))
    #expect(text.contains("Formatting, tables, images and tracked changes"))
}

@Test func longRedlinePaginatesAcrossManyPages() throws {
    let base = LongContract.paragraphs(words: 6_000)
    let result = try DocumentComparer().compare(SyntheticContract.document(base),
                                                SyntheticContract.document(LongContract.edited(base, count: 10, stride: 11)))
    #expect(result.summary.replacements == 10)
    let (doc, text) = try pdfText(try RedlinePDF.render(result, generatedAt: fixedDate))
    #expect(doc.pageCount > 5)
    #expect(text.contains("amended9") && text.contains("Clause 120."))
}

@Test func redlineRenderingIsCancellable() async throws {
    let doc = try SyntheticContract.document(SyntheticContract.original)
    let result = try DocumentComparer().compare(doc, doc)
    let task = Task { () throws -> Data in
        while !Task.isCancelled { await Task.yield() }
        return try RedlinePDF.render(result)
    }
    task.cancel()
    await #expect(throws: CancellationError.self) { _ = try await task.value }
}

/// Writes the synthetic pair and its redline for the Stage C demo when FOUNDRY_DEMO_OUTPUT is set:
/// `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoRedline`.
@Test func demoRedline() throws {
    let folder = try SyntheticContract.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let original = folder.appendingPathComponent("MSA v1 (synthetic).pdf")
    let revised = folder.appendingPathComponent("MSA v2 (synthetic).docx")
    try FixtureFiles.pdf(SyntheticContract.original, to: original, page: CGSize(width: 612, height: 792))
    try FixtureFiles.docx(SyntheticContract.revised, to: revised)
    let result = try DocumentComparer().compare(originalURL: original, revisedURL: revised)
    let data = try RedlinePDF.render(result)
    #expect(result.summary.totalChanges == 4)
    guard let out = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_OUTPUT"] else { return }
    let destination = URL(fileURLWithPath: out)
    try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
    for url in [original, revised] {
        try? FileManager.default.copyItem(at: url, to: destination.appendingPathComponent(url.lastPathComponent))
    }
    try data.write(to: destination.appendingPathComponent("Redline MSA v1 vs v2 (synthetic).pdf"))
}
