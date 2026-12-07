import Foundation
import CoreGraphics
import CoreText
import PDFKit

/// Renders a comparison as a paginated redline PDF with Core Text: a cover block (files, SHA-256,
/// date, counts, legend), the redlined body, then a numbered change list starting on a new page.
/// Deletions are red and struck through, insertions blue and double underlined, so the marks stay
/// distinguishable in greyscale.
public enum RedlinePDF {
    static let pageSize = CGSize(width: 612, height: 792)
    static let margin: CGFloat = 56
    static let footerHeight: CGFloat = 28
    static let maxPages = 6_000

    public static func render(_ result: CompareResult, generatedAt date: Date = Date()) throws -> Data {
        let style = RedlineStyle()
        let main = RedlineContent.cover(result, date: date, style: style)
        try RedlineContent.body(result, into: main, style: style)
        let list = try RedlineContent.changeList(result, style: style)
        let frames = try paginate(main) + paginate(list)
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: pageSize)
        let info = [kCGPDFContextTitle: "Redline comparison", kCGPDFContextCreator: "Redline"] as CFDictionary
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, info) else { throw CompareError.cannotRenderPDF }
        let footer = footerTitle(result)
        for (index, frame) in frames.enumerated() {
            try Task.checkCancellation()
            context.beginPDFPage(nil)
            CTFrameDraw(frame, context)
            decorate(frame, origin: bodyRect.origin, style: style, in: context)
            drawFooter("\(footer) · Page \(index + 1) of \(frames.count)", style: style, in: context)
            context.endPDFPage()
        }
        context.closePDF()
        guard let check = PDFDocument(data: data as Data), check.pageCount == frames.count else {
            throw CompareError.cannotRenderPDF
        }
        return data as Data
    }

    static var bodyRect: CGRect {
        CGRect(x: margin, y: margin + footerHeight, width: pageSize.width - margin * 2,
               height: pageSize.height - margin * 2 - footerHeight)
    }

    static func paginate(_ text: NSAttributedString) throws -> [CTFrame] {
        let framesetter = CTFramesetterCreateWithAttributedString(text as CFAttributedString)
        let path = CGPath(rect: bodyRect, transform: nil)
        var frames: [CTFrame] = []
        var start = 0
        while start < text.length {
            try Task.checkCancellation()
            let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: start, length: 0), path, nil)
            let visible = CTFrameGetVisibleStringRange(frame)
            guard visible.length > 0, frames.count < maxPages else { throw CompareError.cannotRenderPDF }
            frames.append(frame)
            start += visible.length
        }
        return frames
    }

    /// Core Text does not draw strikethrough, so both marks are drawn here from the run geometry.
    static func decorate(_ frame: CTFrame, origin: CGPoint, style: RedlineStyle, in context: CGContext) {
        guard let lines = CTFrameGetLines(frame) as? [CTLine], !lines.isEmpty else { return }
        var origins = [CGPoint](repeating: .zero, count: lines.count)
        CTFrameGetLineOrigins(frame, CFRange(location: 0, length: 0), &origins)
        let xHeight = CTFontGetXHeight(style.body)
        context.saveGState()
        context.setLineWidth(0.7)
        for (line, lineOrigin) in zip(lines, origins) {
            let trailing = CGFloat(CTLineGetTrailingWhitespaceWidth(line))
            let lineEnd = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)) - trailing
            for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
                let attributes = CTRunGetAttributes(run) as NSDictionary
                guard let mark = attributes[RedlineStyle.markKey.rawValue] as? Int else { continue }
                let range = CTRunGetStringRange(run)
                let start = CTLineGetOffsetForStringIndex(line, range.location, nil)
                let end = min(CTLineGetOffsetForStringIndex(line, range.location + range.length, nil), lineEnd)
                guard end > start else { continue }
                let x0 = origin.x + lineOrigin.x + start, x1 = origin.x + lineOrigin.x + end
                let baseline = origin.y + lineOrigin.y
                if mark == RedlineStyle.deletedMark {
                    stroke(from: x0, to: x1, y: baseline + xHeight * 0.55, color: style.deleted, in: context)
                } else {
                    stroke(from: x0, to: x1, y: baseline - 1.6, color: style.inserted, in: context)
                    stroke(from: x0, to: x1, y: baseline - 3.4, color: style.inserted, in: context)
                }
            }
        }
        context.restoreGState()
    }

    static func stroke(from x0: CGFloat, to x1: CGFloat, y: CGFloat, color: CGColor, in context: CGContext) {
        context.setStrokeColor(color)
        context.move(to: CGPoint(x: x0, y: y))
        context.addLine(to: CGPoint(x: x1, y: y))
        context.strokePath()
    }

    static func footerTitle(_ result: CompareResult) -> String {
        func short(_ name: String) -> String { name.count <= 36 ? name : String(name.prefix(35)) + "…" }
        return "Redline: \(short(result.original.name)) → \(short(result.revised.name))"
    }

    static func drawFooter(_ text: String, style: RedlineStyle, in context: CGContext) {
        let attributes = style.attributes(style.small, style.muted) as CFDictionary
        let line = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, text as CFString, attributes))
        context.textMatrix = .identity
        context.textPosition = CGPoint(x: margin, y: margin - 8)
        CTLineDraw(line, context)
    }
}
