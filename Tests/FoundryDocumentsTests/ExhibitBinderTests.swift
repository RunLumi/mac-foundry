import CoreGraphics
import Foundation
import PDFKit
import Testing
@testable import FoundryDocuments

@Test func exhibitAssemblyKeepsOrderBatesBookmarksAndSourceBytes() async throws {
    let folder = FileManager.default.temporaryDirectory
        .appendingPathComponent("LegalBinder-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: folder) }

    let alpha = folder.appendingPathComponent("01-Alpha.pdf")
    let blank = folder.appendingPathComponent("02-Blank.pdf")
    let beta = folder.appendingPathComponent("03-Beta.pdf")
    try ReportPDF.make(title: "Synthetic alpha exhibit", lines: ["Alpha source evidence"])
        .write(to: alpha, options: .withoutOverwriting)
    var mediaBox = CGRect(x: 0, y: 0, width: 612, height: 792)
    let context = try #require(CGContext(blank as CFURL, mediaBox: &mediaBox, nil))
    context.beginPDFPage(nil)
    context.endPDFPage()
    context.closePDF()
    try ReportPDF.make(title: "Synthetic beta exhibit", lines: ["Beta source evidence"])
        .write(to: beta, options: .withoutOverwriting)

    let urls = [alpha, blank, beta]
    let sourceBytes = try urls.map { try Data(contentsOf: $0) }
    let engine = ExhibitEngine()
    let scans = try await engine.scan(urls)

    #expect(scans.map(\.name) == ["01-Alpha.pdf", "02-Blank.pdf", "03-Beta.pdf"])
    #expect(scans.map(\.pages) == [1, 1, 1])
    #expect(scans.map(\.noTextPages) == [[], [1], []])

    let output = try await engine.build(urls, prefix: "CASE-", start: 42)
    let document = try #require(PDFDocument(data: output))
    #expect(document.pageCount == 3)

    let alphaPage = try #require(document.page(at: 0))
    let blankPage = try #require(document.page(at: 1))
    let betaPage = try #require(document.page(at: 2))
    #expect(alphaPage.string?.contains("Alpha source evidence") == true)
    #expect(alphaPage.string?.contains("CASE-000042") == true)
    #expect(blankPage.string?.contains("CASE-000043") == true)
    #expect(betaPage.string?.contains("Beta source evidence") == true)
    #expect(betaPage.string?.contains("CASE-000044") == true)

    let outline = try #require(document.outlineRoot)
    #expect(outline.numberOfChildren == 3)
    let expectedLabels = ["01-Alpha", "02-Blank", "03-Beta"]
    for index in expectedLabels.indices {
        let item = try #require(outline.child(at: index))
        #expect(item.label == expectedLabels[index])
        let destination = try #require(item.destination?.page)
        #expect(document.index(for: destination) == index)
    }

    let bytesAfter = try urls.map { try Data(contentsOf: $0) }
    #expect(bytesAfter == sourceBytes)
}

@Test func exhibitEngineRejectsMalformedPDFWithoutChangingIt() async throws {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("LegalBinder-\(UUID().uuidString).pdf")
    defer { try? FileManager.default.removeItem(at: url) }
    let sourceBytes = Data("synthetic malformed PDF".utf8)
    try sourceBytes.write(to: url, options: .withoutOverwriting)

    let engine = ExhibitEngine()
    await #expect(throws: ReportError.self) { try await engine.scan([url]) }
    await #expect(throws: ReportError.self) { try await engine.build([url], prefix: "CASE", start: 1) }
    #expect(try Data(contentsOf: url) == sourceBytes)
}
