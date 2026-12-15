import Foundation
import PDFKit
import Vision
import CoreGraphics
import FoundryCore

public enum DocumentError: Error, LocalizedError, Sendable {
    case invalidPDF, lockedPDF, missingPage, renderFailed
    public var errorDescription: String? {
        switch self {
        case .invalidPDF: "The file could not be opened as a PDF."
        case .lockedPDF: "The PDF is locked."
        case .missingPage: "The requested page does not exist."
        case .renderFailed: "The page could not be rendered."
        }
    }
}

public struct PDFSummary: Sendable, Equatable {
    public let pageCount: Int
}

public actor PDFInspection {
    public init() {}
    public func summary(for url: URL) throws -> PDFSummary {
        try LocalFiles.withAccess(to: url) { file in
            guard let document = PDFDocument(url: file) else { throw DocumentError.invalidPDF }
            guard !document.isLocked else { throw DocumentError.lockedPDF }
            return PDFSummary(pageCount: document.pageCount)
        }
    }

    /// OCR one page at a bounded raster size. This is NOT secure redaction or PDF preflight.
    public func recognizeFirstPage(at url: URL) throws -> [String] {
        try Task.checkCancellation()
        return try LocalFiles.withAccess(to: url) { file in
            guard let document = PDFDocument(url: file) else { throw DocumentError.invalidPDF }
            guard !document.isLocked else { throw DocumentError.lockedPDF }
            guard let page = document.page(at: 0), let ref = page.pageRef else { throw DocumentError.missingPage }
            let bounds = ref.getBoxRect(.cropBox)
            guard bounds.width > 0, bounds.height > 0, bounds.width.isFinite, bounds.height.isFinite else {
                throw DocumentError.renderFailed
            }
            let scale = min(2400 / bounds.width, 2400 / bounds.height, 3)
            let width = max(1, Int(bounds.width * scale))
            let height = max(1, Int(bounds.height * scale))
            guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { throw DocumentError.renderFailed }
            let rect = CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height))
            context.setFillColor(CGColor(gray: 1, alpha: 1))
            context.fill(rect)
            // getDrawingTransform only scales down: fit the page to its size in points, scaled up for OCR.
            context.scaleBy(x: CGFloat(width) / bounds.width, y: CGFloat(height) / bounds.height)
            context.concatenate(ref.getDrawingTransform(.cropBox, rect: CGRect(origin: .zero, size: bounds.size),
                                                        rotate: 0, preserveAspectRatio: true))
            context.drawPDFPage(ref)
            guard let image = context.makeImage() else { throw DocumentError.renderFailed }
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            try VNImageRequestHandler(cgImage: image).perform([request])
            try Task.checkCancellation()
            return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        }
    }
}
