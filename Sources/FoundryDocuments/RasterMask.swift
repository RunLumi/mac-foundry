import Foundation
import CoreGraphics
import PDFKit
import ImageIO
import UniformTypeIdentifiers
import FoundryCore

/// Coordinates are normalized to the displayed, rotated crop image; origin at top left.
public struct MaskRegion: Identifiable, Sendable, Equatable {
    public let id = UUID()
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x; self.y = y; self.width = width; self.height = height
    }
    public var valid: Bool {
        [x,y,width,height].allSatisfy(\.isFinite) && x >= 0 && y >= 0 &&
        width > 0 && height > 0 && x + width <= 1.0000001 && y + height <= 1.0000001
    }
}

enum PageRaster {
    static func bitmap(_ page: CGPDFPage, maximum: CGFloat) throws -> CGContext {
        let box = page.getBoxRect(.cropBox)
        guard box.width.isFinite, box.height.isFinite, box.width > 0, box.height > 0 else { throw ReportError.invalidInput }
        let rotation = ((page.rotationAngle % 360) + 360) % 360
        let swapped = rotation == 90 || rotation == 270
        let w = swapped ? box.height : box.width, h = swapped ? box.width : box.height
        let scale = min(maximum / w, maximum / h, 3)
        let width = max(1, Int(w * scale)), height = max(1, Int(h * scale))
        guard let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { throw ReportError.cannotCreate }
        let bounds = CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height))
        ctx.setFillColor(CGColor(gray: 1, alpha: 1)); ctx.fill(bounds)
        ctx.saveGState()
        ctx.concatenate(page.getDrawingTransform(.cropBox, rect: bounds, rotate: 0, preserveAspectRatio: true))
        ctx.drawPDFPage(page)
        ctx.restoreGState()
        return ctx
    }
    static func mask(_ regions: [MaskRegion], in ctx: CGContext) throws {
        guard regions.allSatisfy(\.valid) else { throw ReportError.invalidInput }
        let w = CGFloat(ctx.width), h = CGFloat(ctx.height)
        ctx.setFillColor(CGColor(gray: 0, alpha: 1))
        ctx.setShouldAntialias(false)
        for m in regions {
            // Expand outward to full pixel boundaries. No underlying image is exported.
            let x0 = floor(m.x * w), x1 = ceil((m.x + m.width) * w)
            let y0 = floor((1 - m.y - m.height) * h), y1 = ceil((1 - m.y) * h)
            ctx.fill(CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0))
        }
    }
    static func png(_ image: CGImage) throws -> Data {
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(data as CFMutableData, UTType.png.identifier as CFString, 1, nil) else { throw ReportError.cannotCreate }
        CGImageDestinationAddImage(dest, image, nil)
        guard CGImageDestinationFinalize(dest) else { throw ReportError.cannotCreate }
        return data as Data
    }
}

/// Experimental visual-only masking. Uses a fixed in-memory source snapshot.
/// The new PDF embeds only newly rendered images, not the original PDF streams.
public actor RasterMaskEngine {
    private var source: PDFDocument?
    public init() {}
    public func open(_ url: URL) throws -> Int {
        source = nil
        let data = try LocalFiles.withAccess(to: url) { file in
            let size = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            guard size > 0, size <= 80_000_000 else { throw ReportError.invalidInput }
            let data = try Data(contentsOf: file)
            guard data.count <= 80_000_000 else { throw ReportError.invalidInput }
            return data
        }
        guard let doc = PDFDocument(data: data), !doc.isLocked, (1...100).contains(doc.pageCount) else { throw ReportError.invalidInput }
        source = doc
        return doc.pageCount
    }
    public func preview(page index: Int) throws -> Data {
        try Task.checkCancellation()
        guard let source, (0..<source.pageCount).contains(index),
              let page = source.page(at: index)?.pageRef else { throw ReportError.invalidInput }
        let ctx = try PageRaster.bitmap(page, maximum: 2200)
        guard let image = ctx.makeImage() else { throw ReportError.cannotCreate }
        return try PageRaster.png(image)
    }
    public func export(masks: [Int: [MaskRegion]]) throws -> Data {
        guard let source, !masks.values.flatMap({ $0 }).isEmpty,
              masks.keys.allSatisfy({ (0..<source.pageCount).contains($0) }),
              masks.values.flatMap({ $0 }).allSatisfy(\.valid) else { throw ReportError.invalidInput }
        let result = NSMutableData()
        let consumer = try PDFDrawing.consumer(result)
        var fallback = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let pdf = CGContext(consumer: consumer, mediaBox: &fallback, nil) else { throw ReportError.cannotCreate }
        for index in 0..<source.pageCount {
            try Task.checkCancellation()
            try autoreleasepool {
                guard let page = source.page(at: index)?.pageRef else { throw ReportError.invalidInput }
                let bitmap = try PageRaster.bitmap(page, maximum: 2200)
                try PageRaster.mask(masks[index] ?? [], in: bitmap)
                guard let image = bitmap.makeImage() else { throw ReportError.cannotCreate }
                let crop = page.getBoxRect(.cropBox)
                let rotation = ((page.rotationAngle % 360) + 360) % 360
                let swapped = rotation == 90 || rotation == 270
                var box = CGRect(x: 0, y: 0, width: swapped ? crop.height : crop.width, height: swapped ? crop.width : crop.height)
                let boxData = Data(bytes: &box, count: MemoryLayout<CGRect>.size)
                pdf.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)
                pdf.draw(image, in: box)
                pdf.endPDFPage()
            }
            guard result.length <= 200_000_000 else { throw ReportError.invalidInput }
        }
        pdf.closePDF()
        guard result.length <= 200_000_000,
              let check = PDFDocument(data: result as Data), check.pageCount == source.pageCount else { throw ReportError.cannotCreate }
        for index in 0..<check.pageCount {
            guard let page = check.page(at: index), page.annotations.isEmpty,
                  (page.string ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw ReportError.cannotCreate }
        }
        return result as Data
    }
}
