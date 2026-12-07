import Foundation
import PDFKit
import CoreGraphics
import CryptoKit
import FoundryCore

public struct ExhibitScan: Sendable, Identifiable {
    public let id = UUID()
    public let name: String
    public let pages: Int
    public let possibleSensitivePages: [Int]
    public let noTextPages: [Int]
    public let sourceSHA256: String
}

public enum BatesNumber {
    public static func format(prefix: String, number: Int) -> String {
        prefix + String(format: "%06d", number)
    }
}

public enum ExhibitLabel {
    /// Spreadsheet-style labels: 0 → A, 25 → Z, 26 → AA, 27 → AB.
    public static func letters(_ index: Int) -> String {
        precondition(index >= 0)
        var value = index + 1, label = ""
        while value > 0 {
            let remainder = (value - 1) % 26
            label = String(UnicodeScalar(UInt8(65 + remainder))) + label
            value = (value - 1) / 26
        }
        return label
    }
}

/// Letters (A, B … AA) are common for one side, numbers (1, 2, 3) for the other.
public enum ExhibitLabelStyle: String, Sendable, Equatable, CaseIterable, Identifiable {
    case letters, numbers
    public var id: String { rawValue }
    public func label(_ index: Int) -> String {
        switch self {
        case .letters: ExhibitLabel.letters(index)
        case .numbers: String(index + 1)
        }
    }
}

public struct BinderOptions: Sendable, Equatable {
    public var labelExhibits: Bool
    public var includeIndex: Bool
    public var labelStyle: ExhibitLabelStyle
    public init(labelExhibits: Bool = true, includeIndex: Bool = true, labelStyle: ExhibitLabelStyle = .letters) {
        self.labelExhibits = labelExhibits
        self.includeIndex = includeIndex
        self.labelStyle = labelStyle
    }
}

/// One exhibit's place in the binder; Bates numbers cover exhibit pages only, never the index.
public struct ExhibitRange: Sendable, Equatable {
    public let label: String
    public let name: String
    public let pages: Int
    public let firstNumber: Int
    public var lastNumber: Int { firstNumber + pages - 1 }

    public func batesRange(prefix: String) -> String {
        BatesNumber.format(prefix: prefix, number: firstNumber) + " – " + BatesNumber.format(prefix: prefix, number: lastNumber)
    }

    public static func plan(names: [String], pageCounts: [Int], start: Int,
                            style: ExhibitLabelStyle = .letters) -> [ExhibitRange] {
        var next = start
        return zip(names, pageCounts).enumerated().map { index, item in
            defer { next += item.1 }
            return ExhibitRange(label: style.label(index), name: item.0, pages: item.1, firstNumber: next)
        }
    }
}

public actor ExhibitEngine {
    static let margin: CGFloat = 34
    static let indexRowsPerPage = 18

    public init() {}

    public func scan(_ urls: [URL]) throws -> [ExhibitScan] {
        try urls.map { url in
            try Task.checkCancellation()
            return try LocalFiles.withAccess(to: url) { file in
                let before = try Self.sha256(file)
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
                guard try Self.sha256(file) == before else { throw ReportError.sourceChanged }
                return ExhibitScan(name: url.lastPathComponent, pages: doc.pageCount,
                                   possibleSensitivePages: flagged, noTextPages: missing, sourceSHA256: before)
            }
        }
    }

    /// Reconstructs page graphics and adds a new bottom margin; NOT a redaction engine.
    /// Existing interactive annotations, forms, links and signatures are not preserved.
    public func build(_ urls: [URL], prefix: String, start: Int, options: BinderOptions = BinderOptions(),
                      reviewedScans: [ExhibitScan]? = nil) throws -> Data {
        guard !urls.isEmpty, (1...999_499).contains(start),
              prefix.range(of: #"^[A-Za-z0-9_-]{1,24}$"#, options: .regularExpression) != nil else { throw ReportError.invalidInput }
        let scans = try reviewedScans ?? scan(urls)
        guard scans.count == urls.count else { throw ReportError.invalidInput }
        let total = scans.reduce(0) { $0 + $1.pages }
        guard total <= 500 else { throw ReportError.tooManyPages }
        let ranges = ExhibitRange.plan(names: urls.map { $0.deletingPathExtension().lastPathComponent },
                                       pageCounts: scans.map(\.pages), start: start, style: options.labelStyle)
        let snapshot = try Self.snapshotInputs(urls, expectedSHA256: scans.map(\.sourceSHA256))
        defer { try? FileManager.default.removeItem(at: snapshot.directory) }
        let buffer = NSMutableData()
        let consumer = try PDFDrawing.consumer(buffer)
        var defaultBox = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let context = CGContext(consumer: consumer, mediaBox: &defaultBox, nil) else { throw ReportError.cannotCreate }
        let indexPages = options.includeIndex ? Self.drawIndex(ranges, prefix: prefix, labelled: options.labelExhibits, in: context) : 0
        var drawn = 0
        for (url, range) in zip(snapshot.files, ranges) {
            try Task.checkCancellation()
            drawn += try Self.drawExhibit(url, range: range, prefix: prefix, stamp: options.labelExhibits, in: context)
        }
        context.closePDF()
        guard drawn == total, let drawnDoc = PDFDocument(data: buffer as Data), drawnDoc.pageCount == total + indexPages else {
            throw ReportError.cannotCreate
        }
        // PDFKit drops an outline attached to a document opened straight from Core Graphics data when it
        // is saved; re-homing the pages in a fresh document keeps the bookmarks (verified by tests).
        let doc = PDFDocument()
        for i in 0..<drawnDoc.pageCount {
            guard let page = drawnDoc.page(at: i)?.copy() as? PDFPage else { throw ReportError.cannotCreate }
            doc.insert(page, at: i)
        }
        try Self.addOutline(to: doc, ranges: ranges, indexPages: indexPages, labelled: options.labelExhibits)
        guard let data = doc.dataRepresentation(), let saved = PDFDocument(data: data),
              saved.pageCount == total + indexPages,
              let savedOutline = saved.outlineRoot,
              savedOutline.numberOfChildren == ranges.count + (indexPages > 0 ? 1 : 0) else {
            throw ReportError.cannotCreate
        }
        if indexPages > 0 {
            guard let indexItem = savedOutline.child(at: 0), indexItem.label == "Exhibit Index",
                  let destination = indexItem.destination?.page, saved.index(for: destination) == 0 else {
                throw ReportError.cannotCreate
            }
        }
        var outlineIndex = indexPages > 0 ? 1 : 0
        var pageOffset = indexPages
        for range in ranges {
            let expectedLabel = options.labelExhibits ? "Exhibit \(range.label) — \(range.name)" : range.name
            guard let item = savedOutline.child(at: outlineIndex), item.label == expectedLabel,
                  let destination = item.destination?.page, saved.index(for: destination) == pageOffset else {
                throw ReportError.cannotCreate
            }
            for pageInExhibit in 0..<range.pages {
                let expectedBates = BatesNumber.format(prefix: prefix, number: range.firstNumber + pageInExhibit)
                let outputPage = pageOffset + pageInExhibit
                guard let page = saved.page(at: outputPage), page.string?.contains(expectedBates) == true else {
                    throw ReportError.cannotCreate
                }
            }
            outlineIndex += 1
            pageOffset += range.pages
        }
        return data
    }

    /// Draws every page of one exhibit with its Bates number; returns pages drawn.
    static func drawExhibit(_ url: URL, range: ExhibitRange, prefix: String, stamp: Bool, in context: CGContext) throws -> Int {
        try LocalFiles.withAccess(to: url) { file in
            guard let doc = PDFDocument(url: file), !doc.isLocked, doc.pageCount == range.pages else { throw ReportError.invalidInput }
            for i in 0..<doc.pageCount {
                try Task.checkCancellation()
                guard let ref = doc.page(at: i)?.pageRef else { throw ReportError.invalidInput }
                let width = try drawPage(ref, in: context)
                PDFDrawing.text(BatesNumber.format(prefix: prefix, number: range.firstNumber + i),
                                at: CGPoint(x: 14, y: 12), size: 10, in: context)
                if stamp && i == 0 {
                    let text = "EXHIBIT \(range.label)"
                    let x = width - 14 - PDFDrawing.width(text, size: 11)
                    PDFDrawing.text(text, at: CGPoint(x: x, y: 12), size: 11, in: context)
                }
                context.endPDFPage()
            }
            return doc.pageCount
        }
    }

    /// Begins a page, draws the source above a new bottom margin and returns the page width.
    /// The caller draws the margin text and ends the page.
    static func drawPage(_ ref: CGPDFPage, in context: CGContext) throws -> CGFloat {
        let source = ref.getBoxRect(.cropBox)
        guard source.width.isFinite, source.height.isFinite, source.width > 0, source.height > 0,
              source.width <= 5000, source.height <= 5000 else { throw ReportError.invalidInput }
        let rotation = ((ref.rotationAngle % 360) + 360) % 360
        let swapped = rotation == 90 || rotation == 270
        let width = swapped ? source.height : source.width
        let height = swapped ? source.width : source.height
        // Minimum width ensures the Bates number and exhibit stamp fit even for small source pages.
        let pageWidth = max(width, 300)
        var box = CGRect(x: 0, y: 0, width: pageWidth, height: height + margin)
        let boxData = Data(bytes: &box, count: MemoryLayout<CGRect>.size)
        context.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)
        context.saveGState()
        let target = CGRect(x: (pageWidth - width) / 2, y: margin, width: width, height: height)
        context.clip(to: target)
        context.concatenate(ref.getDrawingTransform(.cropBox, rect: target, rotate: 0, preserveAspectRatio: true))
        context.drawPDFPage(ref)
        context.restoreGState()
        return pageWidth
    }

    /// Draws unnumbered index pages listing each exhibit's Bates range; returns pages drawn.
    static func drawIndex(_ ranges: [ExhibitRange], prefix: String, labelled: Bool, in context: CGContext) -> Int {
        let pageCount = max(1, (ranges.count + indexRowsPerPage - 1) / indexRowsPerPage)
        for page in 0..<pageCount {
            context.beginPDFPage(nil)
            PDFDrawing.text("Exhibit Index", at: CGPoint(x: 54, y: 730), size: 20, in: context)
            for (offset, range) in ranges.dropFirst(page * indexRowsPerPage).prefix(indexRowsPerPage).enumerated() {
                let y = 690 - CGFloat(offset) * 36
                let heading = labelled ? "Exhibit \(range.label) — \(range.name)" : range.name
                PDFDrawing.text(fitted(heading, maxWidth: 504, size: 10.5),
                                at: CGPoint(x: 54, y: y), size: 10.5, in: context)

                let first = BatesNumber.format(prefix: prefix, number: range.firstNumber)
                let last = BatesNumber.format(prefix: prefix, number: range.lastNumber)
                let pages = range.pages == 1 ? "1 page" : "\(range.pages) pages"
                let detail = "\(first) – \(last) · \(pages)"
                let detailX: CGFloat = 68
                let available = 558 - detailX
                if PDFDrawing.width(detail, size: 8.5) <= available {
                    PDFDrawing.text(detail, at: CGPoint(x: detailX, y: y - 14), size: 8.5, in: context)
                } else {
                    PDFDrawing.text("\(first) –", at: CGPoint(x: detailX, y: y - 14), size: 8.5, in: context)
                    PDFDrawing.text("\(last) · \(pages)", at: CGPoint(x: detailX, y: y - 24), size: 8.5, in: context)
                }
            }
            PDFDrawing.text("Index \(page + 1) / \(pageCount) · not Bates-numbered", at: CGPoint(x: 54, y: 40), size: 9, in: context)
            context.endPDFPage()
        }
        return pageCount
    }

    private static func fitted(_ value: String, maxWidth: CGFloat, size: CGFloat) -> String {
        guard PDFDrawing.width(value, size: size) > maxWidth else { return value }
        var characters = Array(value)
        while !characters.isEmpty {
            let candidate = String(characters) + "…"
            if PDFDrawing.width(candidate, size: size) <= maxWidth { return candidate }
            characters.removeLast()
        }
        return "…"
    }

    private static func snapshotInputs(_ urls: [URL], expectedSHA256: [String]) throws -> (directory: URL, files: [URL]) {
        guard urls.count == expectedSHA256.count else { throw ReportError.invalidInput }
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("legal-binder-inputs-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        do {
            let files = try urls.enumerated().map { index, sourceURL in
                try Task.checkCancellation()
                return try LocalFiles.withAccess(to: sourceURL) { source in
                    let copy = directory.appendingPathComponent("\(index).pdf")
                    try FileManager.default.copyItem(at: source, to: copy)
                    guard try Self.sha256(copy) == expectedSHA256[index] else { throw ReportError.sourceChanged }
                    return copy
                }
            }
            return (directory, files)
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
    }

    private static func sha256(_ url: URL) throws -> String {
        let info = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        guard info.isRegularFile == true, info.isSymbolicLink != true else { throw ReportError.invalidInput }
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        var hash = SHA256()
        while let chunk = try file.read(upToCount: 1024 * 1024), !chunk.isEmpty {
            try Task.checkCancellation()
            hash.update(data: chunk)
        }
        return hash.finalize().map { String(format: "%02x", $0) }.joined()
    }

    static func addOutline(to doc: PDFDocument, ranges: [ExhibitRange], indexPages: Int, labelled: Bool) throws {
        let root = PDFOutline()
        func add(_ label: String, page index: Int) throws {
            guard let page = doc.page(at: index) else { throw ReportError.cannotCreate }
            let outline = PDFOutline()
            outline.label = label
            outline.destination = PDFDestination(page: page, at: CGPoint(x: 0, y: page.bounds(for: .mediaBox).height))
            root.insertChild(outline, at: root.numberOfChildren)
        }
        if indexPages > 0 { try add("Exhibit Index", page: 0) }
        var offset = indexPages
        for range in ranges {
            try add(labelled ? "Exhibit \(range.label) — \(range.name)" : range.name, page: offset)
            offset += range.pages
        }
        doc.outlineRoot = root
    }
}
