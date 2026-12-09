import Foundation
import CoreGraphics
import CoreText

public enum ReportError: Error, LocalizedError, Equatable {
    case cannotCreate, invalidInput, tooManyPages, sourceChanged
    public var errorDescription: String? {
        switch self {
        case .cannotCreate: "Could not create PDF."
        case .invalidInput: "Invalid or unsupported input."
        case .tooManyPages: "This preview supports at most 500 pages."
        case .sourceChanged: "A source PDF changed after review. Scan it again before building."
        }
    }
}

enum PDFDrawing {
    static func text(_ text: String, at point: CGPoint, size: CGFloat, in context: CGContext) {
        let font = CTFontCreateWithName("Helvetica" as CFString, size, nil)
        let attributes = [
            kCTFontAttributeName: font,
            kCTForegroundColorAttributeName: CGColor(gray: 0, alpha: 1)
        ] as CFDictionary
        let line = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, text as CFString, attributes))
        context.textMatrix = .identity
        context.textPosition = point
        CTLineDraw(line, context)
    }
    static func width(_ text: String, size: CGFloat) -> CGFloat {
        let font = CTFontCreateWithName("Helvetica" as CFString, size, nil)
        let attributes = [kCTFontAttributeName: font] as CFDictionary
        let line = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, text as CFString, attributes))
        return CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
    }
    static func consumer(_ data: NSMutableData) throws -> CGDataConsumer {
        guard let consumer = CGDataConsumer(data: data as CFMutableData) else { throw ReportError.cannotCreate }
        return consumer
    }
}

public enum ReportPDF {
    public static func make(title: String, lines: [String]) throws -> Data {
        let data = NSMutableData()
        let consumer = try PDFDrawing.consumer(data)
        var box = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { throw ReportError.cannotCreate }
        // Wrap conservatively; avoid truncating long filenames or findings.
        let rows = lines.flatMap { line -> [String] in
            let chars = Array(line)
            if chars.isEmpty { return [""] }
            return stride(from: 0, to: chars.count, by: 68).map { String(chars[$0..<min($0 + 68, chars.count)]) }
        }
        let pages = max(1, (rows.count + 42) / 43)
        for page in 0..<pages {
            context.beginPDFPage(nil)
            PDFDrawing.text(title, at: CGPoint(x: 44, y: 742), size: 19, in: context)
            for (index, line) in rows.dropFirst(page * 43).prefix(43).enumerated() {
                PDFDrawing.text(line, at: CGPoint(x: 44, y: 706 - CGFloat(index) * 15), size: 10, in: context)
            }
            PDFDrawing.text("Page \(page + 1) / \(pages)", at: CGPoint(x: 44, y: 42), size: 10, in: context)
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }
}
