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
    let page = try #require(doc.page(at: 0))
    let extractedText = page.string ?? ""
    let hasNoExtractableText = extractedText.isEmpty
    #expect(hasNoExtractableText == true)
    #expect(page.annotations.isEmpty == true)
}

@Test func maskActuallyReplacesSelectedPixels() throws {
    let ctx = try #require(CGContext(data: nil, width: 10, height: 10, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
    ctx.setFillColor(CGColor(gray: 1, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
    try PageRaster.mask([MaskRegion(x: 0.2, y: 0.2, width: 0.6, height: 0.6)], in: ctx)
    let pointer = try #require(ctx.data).assumingMemoryBound(to: UInt8.self)
    let center = 5 * ctx.bytesPerRow + 5 * 4
    #expect(pointer[center] == 0)
    #expect(pointer[center + 1] == 0)
    #expect(pointer[center + 2] == 0)
    #expect(pointer[0] == 255)
    #expect(pointer[1] == 255)
    #expect(pointer[2] == 255)
}

/// The page raster must fill its bitmap. getDrawingTransform only scales down, so a bitmap larger than
/// the page in points once got the page at 1× in the middle of white space (preview and export alike).
@Test func pageRasterFillsTheBitmapEdgeToEdge() throws {
    let data = NSMutableData()
    let consumer = try #require(CGDataConsumer(data: data as CFMutableData))
    var box = CGRect(x: 0, y: 0, width: 612, height: 792)
    let pdf = try #require(CGContext(consumer: consumer, mediaBox: &box, nil))
    pdf.beginPDFPage(nil)
    pdf.setFillColor(CGColor(red: 0.05, green: 0.1, blue: 0.3, alpha: 1))
    pdf.fill(box)
    pdf.endPDFPage()
    pdf.closePDF()
    let provider = try #require(CGDataProvider(data: data as CFData))
    let page = try #require(CGPDFDocument(provider)?.page(at: 1))
    let ctx = try PageRaster.bitmap(page, maximum: 2200)
    #expect(ctx.width > 612)
    let pixels = try #require(ctx.data).assumingMemoryBound(to: UInt8.self)
    let w = ctx.width, h = ctx.height, row = ctx.bytesPerRow
    for (x, y) in [(4, 4), (w - 5, 4), (4, h - 5), (w - 5, h - 5)] {
        #expect(pixels[y * row + x * 4] < 80, "corner (\(x), \(y)) should be page content, not white margin")
    }
}
