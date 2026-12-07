import Foundation
import PDFKit
import CoreGraphics
import FoundryCore

public struct ExhibitScan: Sendable, Identifiable {
    public let id = UUID()
    public let name: String
    public let pages: Int
    public let possibleSensitivePages: [Int]
    public let noTextPages: [Int]
}

public enum BatesNumber {
    public static func format(prefix: String, number: Int) -> String {
        prefix + String(format: "%06d", number)
    }
}

public actor ExhibitEngine {
    public init() {}
    public func scan(_ urls: [URL]) throws -> [ExhibitScan] {
        try urls.map { url in
            try Task.checkCancellation()
            return try LocalFiles.withAccess(to: url) { file in
                guard let doc = PDFDocument(url: file), !doc.isLocked, doc.pageCount > 0 else { throw ReportError.invalidInput }
                var flagged: [Int] = [], missing: [Int] = []
                for i in 0..<doc.pageCount {
                    try Task.checkCancellation()
                    guard let text = doc.page(at: i)?.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                        missing.append(i + 1); continue
                    }
                    if text.range(of: #"\b(?:\d{3}-\d{2}-\d{4}|\d{9,19})\b"#, options: .regularExpression) != nil {
                        flagged.append(i + 1)
                    }
                }
                return ExhibitScan(name: url.lastPathComponent, pages: doc.pageCount, possibleSensitivePages: flagged, noTextPages: missing)
            }
        }
    }

    /// Reconstructs page graphics and adds a new bottom margin; NOT a redaction engine.
    /// Existing interactive annotations, forms, links and signatures are not preserved.
    public func build(_ urls: [URL], prefix: String, start: Int) throws -> Data {
        guard !urls.isEmpty, (1...999_499).contains(start),
              prefix.range(of: #"^[A-Za-z0-9_-]{1,24}$"#, options: .regularExpression) != nil else { throw ReportError.invalidInput }
        let scans = try scan(urls)
        let total = scans.reduce(0) { $0 + $1.pages }
        guard total <= 500 else { throw ReportError.tooManyPages }
        let buffer = NSMutableData()
        let consumer = try PDFDrawing.consumer(buffer)
        var defaultBox = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let context = CGContext(consumer: consumer, mediaBox: &defaultBox, nil) else { throw ReportError.cannotCreate }
        var starts: [(String, Int)] = []
        var index = 0
        for url in urls {
            try Task.checkCancellation()
            starts.append((url.deletingPathExtension().lastPathComponent, index))
            try LocalFiles.withAccess(to: url) { file in
                guard let doc = PDFDocument(url: file), !doc.isLocked, doc.pageCount > 0 else { throw ReportError.invalidInput }
                for i in 0..<doc.pageCount {
                    try Task.checkCancellation()
                    guard index < total, let ref = doc.page(at: i)?.pageRef else { throw ReportError.invalidInput }
                    let source = ref.getBoxRect(.cropBox)
                    guard source.width.isFinite, source.height.isFinite, source.width > 0, source.height > 0,
                          source.width <= 5000, source.height <= 5000 else { throw ReportError.invalidInput }
                    let rotation = ((ref.rotationAngle % 360) + 360) % 360
                    let swapped = rotation == 90 || rotation == 270
                    let width = swapped ? source.height : source.width
                    let height = swapped ? source.width : source.height
                    // Minimum width ensures the stamp fits even for small source pages.
                    let pageWidth = max(width, 300)
                    var box = CGRect(x: 0, y: 0, width: pageWidth, height: height + 34)
                    let boxData = Data(bytes: &box, count: MemoryLayout<CGRect>.size)
                    context.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)
                    context.saveGState()
                    let target = CGRect(x: (pageWidth - width) / 2, y: 34, width: width, height: height)
                    context.clip(to: target)
                    context.concatenate(ref.getDrawingTransform(.cropBox, rect: target, rotate: 0, preserveAspectRatio: true))
                    context.drawPDFPage(ref)
                    context.restoreGState()
                    PDFDrawing.text(BatesNumber.format(prefix: prefix, number: start + index),
                                    at: CGPoint(x: 14, y: 12), size: 10, in: context)
                    context.endPDFPage()
                    index += 1
                }
            }
        }
        context.closePDF()
        guard index == total, let rendered = PDFDocument(data: buffer as Data), rendered.pageCount == total else { throw ReportError.cannotCreate }
        // Re-home pages in a fresh PDFDocument before adding outlines. PDFKit may
        // drop outlineRoot changes when serializing the document loaded from data.
        let doc = PDFDocument()
        for pageIndex in 0..<total {
            guard let page = rendered.page(at: pageIndex) else { throw ReportError.cannotCreate }
            doc.insert(page, at: pageIndex)
        }
        let root = PDFOutline()
        for (name, offset) in starts {
            guard let page = doc.page(at: offset) else { throw ReportError.cannotCreate }
            let outline = PDFOutline()
            outline.label = name
            outline.destination = PDFDestination(page: page, at: CGPoint(x: 0, y: page.bounds(for: .mediaBox).height))
            root.insertChild(outline, at: root.numberOfChildren)
        }
        doc.outlineRoot = root
        guard let data = doc.dataRepresentation(),
              let check = PDFDocument(data: data), check.pageCount == total,
              let checkOutline = check.outlineRoot,
              checkOutline.numberOfChildren == starts.count else { throw ReportError.cannotCreate }
        for (outlineIndex, (name, offset)) in starts.enumerated() {
            guard let item = checkOutline.child(at: outlineIndex), item.label == name,
                  let destination = item.destination?.page, check.index(for: destination) == offset else {
                throw ReportError.cannotCreate
            }
        }
        for pageIndex in 0..<total {
            let expectedBates = BatesNumber.format(prefix: prefix, number: start + pageIndex)
            guard let page = check.page(at: pageIndex), page.string?.contains(expectedBates) == true else {
                throw ReportError.cannotCreate
            }
        }
        return data
    }
}
