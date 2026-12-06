import Testing
import Foundation
import PDFKit
import CoreGraphics
@testable import FoundryDocuments

@Test func maskRejectsOutOfBounds() {
    #expect(MaskRegion(x: 0, y: 0, width: 1, height: 1).valid)
    #expect(!MaskRegion(x: 0.9, y: 0, width: 0.2, height: 1).valid)
    #expect(!MaskRegion(x: .nan, y: 0, width: 1, height: 1).valid)
}
@Test func imageOnlyMaskRemovesSearchableText() async throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
    defer { try? FileManager.default.removeItem(at: url) }
    try ReportPDF.make(title: "Synthetic secret 123456789", lines: ["Synthetic body"]).write(to: url)
    let engine = RasterMaskEngine()
    let count = try await engine.open(url)
    #expect(count == 1)
    let preview = try await engine.preview(page: 0)
    #expect(!preview.isEmpty)
    let output = try await engine.export(masks: [0: [MaskRegion(x: 0, y: 0, width: 1, height: 1)]])
    let doc = try #require(PDFDocument(data: output))
    #expect(doc.pageCount == 1)
    #expect((doc.page(at: 0)?.string ?? "").isEmpty)
    #expect(doc.page(at: 0)?.annotations.isEmpty == true)
}
