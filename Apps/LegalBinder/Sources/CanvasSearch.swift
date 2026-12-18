import Foundation
import Observation
import PDFKit

/// Find-in-exhibit state: the query that produced the hits, the page of each hit in document order, and the
/// hit that is current. Pure value logic so wrapping and summaries can be tested without a window.
struct CanvasSearch: Equatable {
    var query: String = ""
    /// 0-based page index for each hit, one entry per hit, in document order.
    var hitPages: [Int] = []
    var current: Int?

    /// The 0-based page of the current hit, if there is one.
    var currentPage: Int? {
        guard let current, hitPages.indices.contains(current) else { return nil }
        return hitPages[current]
    }

    /// Moves the current hit by `offset`, wrapping in both directions. Does nothing when there are no hits.
    /// From no current hit, a positive offset goes to the first hit and a negative one to the last.
    mutating func step(_ offset: Int) {
        let count = hitPages.count
        guard count > 0 else { return }
        guard let current else {
            self.current = offset >= 0 ? 0 : count - 1
            return
        }
        self.current = ((current + offset) % count + count) % count
    }

    /// User-facing status for the find bar. Empty until a non-blank query has been searched.
    var summary: String {
        guard !Self.trimmed(query).isEmpty else { return "" }
        guard !hitPages.isEmpty else { return String(localized: "No matches") }
        guard let current, let page = currentPage else { return String(localized: "\(hitPages.count) matches") }
        return String(localized: "\(current + 1) of \(hitPages.count) · page \(page + 1)")
    }

    /// Case- and diacritic-insensitive matches in the document, one selection per hit, in document order.
    /// Selections are not Sendable, so callers keep them on the main actor.
    @MainActor
    static func selections(in document: PDFDocument, query: String) -> [PDFSelection] {
        let text = trimmed(query)
        guard !text.isEmpty else { return [] }
        return document.findString(text, withOptions: [.caseInsensitive, .diacriticInsensitive])
    }

    /// The 0-based page of each selection's first page, skipping any selection without a page.
    @MainActor
    static func pages(of selections: [PDFSelection], in document: PDFDocument) -> [Int] {
        selections.compactMap { selection in
            selection.pages.first.flatMap { document.index(for: $0) }
        }
    }

    @MainActor
    static func hitPages(in document: PDFDocument, query: String) -> [Int] {
        pages(of: selections(in: document, query: query), in: document)
    }

    private static func trimmed(_ query: String) -> String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Shared find state for the Evidence Canvas. The menu commands drive it through `focusedSceneValue`; the
/// canvas renders the bar and moves the PDF to the current hit.
@MainActor @Observable final class CanvasFindController {
    /// Whether the find bar is shown.
    private(set) var isOpen = false
    /// The text in the field, which may differ from `search.query` until Return runs the search.
    var draft = ""
    private(set) var search = CanvasSearch()
    /// Selections for `search.hitPages`, in the same order.
    private(set) var hits: [PDFSelection] = []
    /// Bumps whenever the current hit moves or the hits are recomputed, so the view jumps to it.
    private(set) var revision = 0
    /// Bumps whenever the field should take keyboard focus.
    private(set) var focusRequests = 0
    /// One loaded document per exhibit URL, shared by the PDF view and the search so hits can be highlighted.
    @ObservationIgnored private var loaded: (url: URL, document: PDFDocument)?

    /// The document for `url`, loaded once and reused while the same exhibit is shown.
    func document(for url: URL) -> PDFDocument? {
        if let loaded, loaded.url == url { return loaded.document }
        guard let document = PDFDocument(url: url) else { return nil }
        loaded = (url, document)
        return document
    }

    func open() {
        isOpen = true
        focusRequests += 1
    }

    /// Closes the bar and clears the highlights. The draft text is kept for the next time the bar opens.
    func close() {
        isOpen = false
        clearResults()
    }

    /// Drops the hits, for example when another exhibit is selected. The bar stays as it is.
    func clearResults() {
        search = CanvasSearch()
        hits = []
        revision += 1
    }

    /// Return in the field. Runs the draft against `document`, or steps to the next hit when the query
    /// has not changed since the last search.
    func submit(document: PDFDocument?) {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if text == search.query, !search.hitPages.isEmpty {
            step(1)
            return
        }
        guard let document, !text.isEmpty else {
            clearResults()
            return
        }
        let found = CanvasSearch.selections(in: document, query: text)
        let pages = CanvasSearch.pages(of: found, in: document)
        search = CanvasSearch(query: text, hitPages: pages, current: pages.isEmpty ? nil : 0)
        hits = found
        revision += 1
    }

    func step(_ offset: Int) {
        guard !search.hitPages.isEmpty else { return }
        search.step(offset)
        revision += 1
    }

    func next() { step(1) }
    func previous() { step(-1) }
}
