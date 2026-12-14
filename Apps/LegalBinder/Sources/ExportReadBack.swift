import Foundation
import FoundryCore
import PDFKit

/// What the read-back of one saved binder found. Describes the file on disk, not a redaction or legal review.
struct ExportRecord: Equatable {
    let fileName: String
    let url: URL
    let pages: Int
    let bookmarks: Int
    let matches: Bool
    let problem: String?

    /// One status line for the review ledger. Never claims redaction, verification or compliance.
    var summary: String {
        if matches {
            let pageText = LocalizedCount.pages(pages)
            let bookmarkText = LocalizedCount.bookmarks(bookmarks)
            return String(localized: "Saved \(fileName) · \(pageText) · \(bookmarkText) · read back: matches the built binder")
        }
        let problemText = problem ?? String(localized: "the saved file could not be checked")
        return String(localized: "Saved \(fileName) · check failed: \(problemText)")
    }
}

/// Reads a saved binder back from disk and compares it with the bytes that were built.
enum ExportReadBack {
    /// Reads `url` and compares it with `built`. Only the file read touches disk.
    static func check(saved url: URL, built: Data) -> ExportRecord {
        let fileName = url.lastPathComponent
        func failure(_ problem: String, pages: Int = 0, bookmarks: Int = 0) -> ExportRecord {
            ExportRecord(fileName: fileName, url: url, pages: pages, bookmarks: bookmarks, matches: false, problem: problem)
        }
        let savedData: Data
        do {
            savedData = try Data(contentsOf: url)
        } catch {
            return failure(String(localized: "The saved file could not be read back: \(error.localizedDescription)"))
        }
        guard let saved = PDFDocument(data: savedData) else {
            return failure(String(localized: "The saved file is not a readable PDF."))
        }
        let pages = saved.pageCount
        let bookmarks = saved.outlineRoot?.numberOfChildren ?? 0
        let differs = String(localized: "The saved file differs from the binder Legal Binder built. Build and save again.")
        guard savedData == built, let expected = PDFDocument(data: built),
              expected.pageCount == pages, (expected.outlineRoot?.numberOfChildren ?? 0) == bookmarks else {
            return failure(differs, pages: pages, bookmarks: bookmarks)
        }
        return ExportRecord(fileName: fileName, url: url, pages: pages, bookmarks: bookmarks, matches: true, problem: nil)
    }
}
