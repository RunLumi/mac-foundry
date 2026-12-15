import Foundation
import CoreGraphics

/// Streams flattened pages into one PDF staged in the output folder, so memory stays bounded by a
/// single row. Nothing is visible under a real name until `publish` moves the staged file.
final class CombinedWriter {
    private let stage: URL
    private let context: CGContext
    private var closed = false
    private(set) var pageCount = 0

    init(folder: URL) throws {
        stage = folder.appendingPathComponent(".formmerge-" + UUID().uuidString + ".partial")
        var fallback = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let consumer = CGDataConsumer(url: stage as CFURL),
              let context = CGContext(consumer: consumer, mediaBox: &fallback, nil) else {
            throw MergeError.cannotCreateOutput
        }
        self.context = context
    }

    deinit { discard() }

    /// Appends every page of a flattened PDF; returns the 1-based page range it occupies.
    func append(_ flattened: Data) throws -> ClosedRange<Int> {
        guard let provider = CGDataProvider(data: flattened as CFData), let doc = CGPDFDocument(provider),
              doc.numberOfPages > 0 else { throw MergeError.cannotCreateOutput }
        let first = pageCount + 1
        for number in 1...doc.numberOfPages {
            guard let page = doc.page(at: number) else { throw MergeError.cannotCreateOutput }
            draw(page)
            pageCount += 1
        }
        return first...pageCount
    }

    private func draw(_ page: CGPDFPage) {
        let source = page.getBoxRect(.cropBox)
        let quarterTurn = (((page.rotationAngle % 360) + 360) % 360) % 180 == 90
        var box = CGRect(x: 0, y: 0, width: quarterTurn ? source.height : source.width,
                         height: quarterTurn ? source.width : source.height)
        let boxData = Data(bytes: &box, count: MemoryLayout<CGRect>.size)
        context.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)
        context.saveGState()
        context.concatenate(page.getDrawingTransform(.cropBox, rect: box, rotate: 0, preserveAspectRatio: true))
        context.drawPDFPage(page)
        context.restoreGState()
        context.endPDFPage()
    }

    /// Closes the PDF, checks its page count and moves it to the first free `base`, `base (2)` … name.
    func publish(as base: String, in folder: URL) throws -> URL {
        context.closePDF()
        closed = true
        guard let check = CGPDFDocument(stage as CFURL), check.numberOfPages == pageCount else {
            throw MergeError.outputCheckFailed("the combined PDF does not reopen with \(pageCount) pages")
        }
        for attempt in 1...999 {
            let url = folder.appendingPathComponent(FileNaming.candidate(base, attempt: attempt) + ".pdf")
            if FileManager.default.fileExists(atPath: url.path) { continue }
            do {
                try FileManager.default.moveItem(at: stage, to: url)
                return url
            } catch let error as CocoaError where error.code == .fileWriteFileExists {
                continue
            }
        }
        throw MergeError.noFreeName(base)
    }

    /// Removes the staged file if it was not published.
    func discard() {
        if !closed { context.closePDF(); closed = true }
        try? FileManager.default.removeItem(at: stage)
    }
}
