import CoreGraphics
import CryptoKit
import Foundation
import XCTest
@testable import ShareReady

final class PDFBudgetTests: XCTestCase {
    func testImageOnlyOutputReopensWithEveryPageAndOriginalGeometry() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShareReady-PDFTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }

        let sourceURL = root.appendingPathComponent("source.pdf")
        let sourceData = try makePDF(pageSizes: [CGSize(width: 360, height: 540), CGSize(width: 612, height: 792)])
        try sourceData.write(to: sourceURL)
        let originalHash = SHA256.hash(data: sourceData)
        let maximumBytes = 1_000_000

        let result = try PDFBudget.compress(sourceURL, limit: maximumBytes)

        XCTAssertLessThanOrEqual(result.data.count, maximumBytes)
        XCTAssertEqual(result.pages, 2)
        let outputProvider = try XCTUnwrap(CGDataProvider(data: result.data as CFData))
        let outputDocument = try XCTUnwrap(CGPDFDocument(outputProvider))
        XCTAssertEqual(outputDocument.numberOfPages, 2)

        let sourceProvider = try XCTUnwrap(CGDataProvider(data: sourceData as CFData))
        let sourceDocument = try XCTUnwrap(CGPDFDocument(sourceProvider))
        for pageNumber in 1...2 {
            let sourcePage = try XCTUnwrap(sourceDocument.page(at: pageNumber))
            let outputPage = try XCTUnwrap(outputDocument.page(at: pageNumber))
            let sourceBox = sourcePage.getBoxRect(.cropBox)
            let outputBox = outputPage.getBoxRect(.mediaBox)
            XCTAssertEqual(outputBox.width, sourceBox.width, accuracy: 0.1)
            XCTAssertEqual(outputBox.height, sourceBox.height, accuracy: 0.1)
        }

        let sourceAfter = try Data(contentsOf: sourceURL)
        XCTAssertEqual(SHA256.hash(data: sourceAfter), originalHash)
    }

    /// The rasterised page must fill its page box. A drawing transform that only scales down once drew
    /// every page at half size in the middle of a white page (seen in the App Review walkthrough).
    func testRasterisedPageFillsThePageEdgeToEdge() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShareReady-PDFTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let sourceURL = root.appendingPathComponent("full.pdf")
        try makeFullBleedPDF(size: CGSize(width: 612, height: 792)).write(to: sourceURL)

        let result = try PDFBudget.compress(sourceURL, limit: 2_000_000)

        let document = try XCTUnwrap(CGPDFDocument(XCTUnwrap(CGDataProvider(data: result.data as CFData))))
        let page = try XCTUnwrap(document.page(at: 1))
        let box = page.getBoxRect(.mediaBox)
        let width = Int(box.width), height = Int(box.height)
        let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
            bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        context.setFillColor(CGColor(gray: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.drawPDFPage(page)
        let pixels = try XCTUnwrap(context.data).assumingMemoryBound(to: UInt8.self)
        for (x, y) in [(6, 6), (width - 7, 6), (6, height - 7), (width - 7, height - 7)] {
            let red = pixels[(y * width + x) * 4]
            XCTAssertLessThan(red, 80, "Corner (\(x), \(y)) should be dark; the page content was shrunk")
        }
    }

    private func makeFullBleedPDF(size: CGSize) throws -> Data {
        let output = NSMutableData()
        let consumer = try XCTUnwrap(CGDataConsumer(data: output as CFMutableData))
        let context = try XCTUnwrap(CGContext(consumer: consumer, mediaBox: nil, nil))
        var pageBox = CGRect(origin: .zero, size: size)
        let boxData = Data(bytes: &pageBox, count: MemoryLayout<CGRect>.size)
        context.beginPDFPage([kCGPDFContextMediaBox as String: boxData] as CFDictionary)
        context.setFillColor(CGColor(red: 0.05, green: 0.1, blue: 0.3, alpha: 1))
        context.fill(pageBox)
        context.endPDFPage()
        context.closePDF()
        return output as Data
    }

    func testMalformedPDFIsRejected() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShareReady-PDFTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let sourceURL = root.appendingPathComponent("bad.pdf")
        try Data("not a PDF".utf8).write(to: sourceURL)

        XCTAssertThrowsError(try PDFBudget.compress(sourceURL, limit: 1_000_000))
    }

    private func makePDF(pageSizes: [CGSize]) throws -> Data {
        let output = NSMutableData()
        let consumer = try XCTUnwrap(CGDataConsumer(data: output as CFMutableData))
        let context = try XCTUnwrap(CGContext(consumer: consumer, mediaBox: nil, nil))
        for (index, size) in pageSizes.enumerated() {
            var pageBox = CGRect(origin: .zero, size: size)
            let boxData = Data(bytes: &pageBox, count: MemoryLayout<CGRect>.size)
            context.beginPDFPage([kCGPDFContextMediaBox as String: boxData] as CFDictionary)
            context.setFillColor(CGColor(gray: 1, alpha: 1))
            context.fill(pageBox)
            context.setFillColor(CGColor(red: 0.15, green: 0.3 + CGFloat(index) * 0.25, blue: 0.7, alpha: 1))
            context.fill(CGRect(x: 24, y: 24, width: size.width / 2, height: size.height / 3))
            context.endPDFPage()
        }
        context.closePDF()
        return output as Data
    }
}
