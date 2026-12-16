import SwiftUI
import Observation
import PDFKit
import FoundryCompare
import FoundryUI

enum Slot: String, Identifiable {
    case original, revised
    var id: String { rawValue }
    var title: String { self == .original ? String(localized: "Original") : String(localized: "Revised") }
}

/// One comparison bench per window. Changing either file or an option makes the result stale and
/// discards it; a cancelled job never publishes a result (UtilityJob guarantees that).
@MainActor @Observable
final class CompareModel {
    private(set) var original: URL?
    private(set) var revised: URL?
    var foldQuotes = true { didSet { invalidate() } }
    /// Presents the file importer while non-nil. SwiftUI clears it through the `isPresented`
    /// binding *before* delivering the chosen file, so the request is also kept in `requestedSlot`.
    var importing: Slot? { didSet { if let importing { requestedSlot = importing } } }
    private var requestedSlot: Slot?
    var selected: Int?
    /// Which kinds of change are listed and stepped through; the numbers and exports always keep every change.
    var filter: ChangeFilter = .all {
        didSet {
            if let selected, !visibleChanges.contains(where: { $0.id == selected }) { self.selected = nil }
        }
    }
    var slotMessage: String?
    var exportDocument: ExportDocument?
    var exporting = false
    /// Presents the two-file importer while true; the view forwards its answer to `finishPairImport`.
    var importingPair = false
    let job = UtilityJob<CompareResult>()
    let exportJob = UtilityJob<Data>()

    /// Shown when both slots hold the same file; Compare stays off until one slot changes.
    static let sameFileMessage = String(localized: "Both slips hold the same file. Choose the other version for one of them.")

    var result: CompareResult? { job.result }
    var isBusy: Bool { job.busy || exportJob.busy }
    /// True when both slots are filled and hold the same file (two different files with equal text are not the same).
    var sameFileInBothSlots: Bool {
        guard let original, let revised else { return false }
        return Self.isSameFile(original, revised)
    }
    var canCompare: Bool { original != nil && revised != nil && !isBusy && !sameFileInBothSlots }
    /// The changes the current filter shows, in order.
    var visibleChanges: [Change] { filter.apply(to: result?.changes ?? []) }
    var hasChanges: Bool { !visibleChanges.isEmpty && !isBusy }
    var canExport: Bool { result != nil && !isBusy }
    var errorMessage: String? { job.error ?? exportJob.error }

    func url(for slot: Slot) -> URL? { slot == .original ? original : revised }

    /// Handles the file importer's answer for the slot that requested it; a result is used once.
    func finishImport(_ outcome: Result<URL, Error>) {
        guard let slot = requestedSlot else { return }
        requestedSlot = nil
        importing = nil
        switch outcome {
        case .success(let url): place(url, in: slot)
        case .failure(let failure): slotMessage = failure.localizedDescription
        }
    }

    /// Accepts a file for a slot if its type is supported; the file itself is only read on Compare.
    @discardableResult
    func place(_ url: URL, in slot: Slot) -> Bool {
        guard SourceFormat.detect(pathExtension: url.pathExtension) != nil else {
            slotMessage = String(localized: "“\(url.lastPathComponent)” is not a PDF, Word, RTF or text file.")
            return false
        }
        slotMessage = nil
        if slot == .original { original = url } else { revised = url }
        invalidate()
        if sameFileInBothSlots { slotMessage = Self.sameFileMessage }
        return true
    }

    /// Two URLs name the same file when their standardized, symlink-resolved paths match.
    private static func isSameFile(_ a: URL, _ b: URL) -> Bool {
        canonicalPath(a) == canonicalPath(b)
    }

    private static func canonicalPath(_ url: URL) -> String {
        url.standardizedFileURL.resolvingSymlinksInPath().path
    }

    /// Fills the original slot first, then the revised slot; when both are full, replaces the revised file.
    @discardableResult
    func placeInFirstEmptySlot(_ url: URL) -> Bool {
        place(url, in: original == nil ? .original : .revised)
    }

    /// Handles the two-file importer's answer. Any failure is reported in the status line.
    func finishPairImport(_ outcome: Result<[URL], Error>) {
        switch outcome {
        case .success(let urls): placePair(urls)
        case .failure(let failure): slotMessage = failure.localizedDescription
        }
    }

    /// Places exactly two supported files at once. The older one (by modification date) becomes the
    /// original; a missing date counts as oldest, and ties keep the given order. Nothing is placed on failure.
    @discardableResult
    func placePair(_ urls: [URL]) -> Bool {
        guard urls.count == 2 else {
            slotMessage = String(localized: "Drop one file on a slip, or two files to fill both.")
            return false
        }
        if let unsupported = urls.first(where: { SourceFormat.detect(pathExtension: $0.pathExtension) == nil }) {
            slotMessage = String(localized: "“\(unsupported.lastPathComponent)” is not a PDF, Word, RTF or text file.")
            return false
        }
        let (first, second) = (urls[0], urls[1])
        if Self.isSameFile(first, second) {
            slotMessage = Self.sameFileMessage
            return false
        }
        let secondIsOlder = modificationDate(of: second) < modificationDate(of: first)
        (original, revised) = secondIsOlder ? (second, first) : (first, second)
        invalidate()
        slotMessage = String(localized: "Ordered by modification date. Swap if that’s wrong.")
        return true
    }

    private func modificationDate(of url: URL) -> Date {
        (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
    }

    /// Empties a slot; drops the same-file message, since the slots can no longer hold one file twice.
    func clear(_ slot: Slot) {
        if slot == .original { original = nil } else { revised = nil }
        invalidate()
        if slotMessage == Self.sameFileMessage { slotMessage = nil }
    }

    /// Swaps the slots; a same-file message stays, because swapping one file with itself changes nothing.
    func swap() {
        guard !isBusy else { return }
        (original, revised) = (revised, original)
        invalidate()
        if sameFileInBothSlots { slotMessage = Self.sameFileMessage }
    }

    func compare() {
        guard canCompare, let original, let revised else { return }
        selected = nil
        filter = .all
        let options = CompareOptions(normalization: NormalizationOptions(foldQuotes: foldQuotes))
        job.run(String(localized: "Comparing locally on this Mac…")) {
            try DocumentComparer(options: options).compare(originalURL: original, revisedURL: revised)
        }
    }

    func cancel() {
        job.cancel()
        exportJob.cancel()
    }

    /// Moves through the visible changes only. Without a selection, Next takes the first and Previous the last.
    func step(_ delta: Int) {
        let visible = visibleChanges
        guard let first = visible.first, let last = visible.last else { return }
        guard let selected, let index = visible.firstIndex(where: { $0.id == selected }) else {
            self.selected = (delta > 0 ? first : last).id
            return
        }
        let target = min(max(index + delta, 0), visible.count - 1)
        self.selected = visible[target].id
    }

    /// Re-checks both sources against the compared bytes before rendering; a changed or missing file
    /// refuses the export. The rendered PDF must open with at least one page before it is offered.
    func export() {
        guard canExport, let result else { return }
        let originalURL = original, revisedURL = revised
        let limit = CompareLimits().maxFileBytes
        exportJob.run(String(localized: "Checking both drafts, then rendering redline PDF…")) {
            try SourceFingerprint.verify(originalURL, matches: result.original, limit: limit)
            try SourceFingerprint.verify(revisedURL, matches: result.revised, limit: limit)
            let data = try RedlinePDF.render(result)
            guard let rendered = PDFDocument(data: data), rendered.pageCount > 0 else {
                throw ExportGuardError.unreadableOutput
            }
            return data
        }
    }

    /// Called when the export job publishes; hands the bytes to the save panel.
    func exportReady(_ data: Data?) {
        guard let data else { return }
        exportDocument = ExportDocument(data: data)
        exporting = true
    }

    func dismissError() {
        job.error = nil
        exportJob.error = nil
    }

    var exportName: String {
        let names = [original, revised].compactMap { $0?.deletingPathExtension().lastPathComponent }
        return "Redline – " + names.joined(separator: " vs ") + ".pdf"
    }

    private func invalidate() {
        selected = nil
        filter = .all
        exportDocument = nil
        if job.busy { job.cancel() } else { job.reset() }
        exportJob.reset()
    }
}
