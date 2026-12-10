import SwiftUI
import Observation
import FoundryCompare
import FoundryUI

enum Slot: String, Identifiable {
    case original, revised
    var id: String { rawValue }
    var title: String { self == .original ? "Original" : "Revised" }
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
    var slotMessage: String?
    var exportDocument: ExportDocument?
    var exporting = false
    let job = UtilityJob<CompareResult>()
    let exportJob = UtilityJob<Data>()

    var result: CompareResult? { job.result }
    var isBusy: Bool { job.busy || exportJob.busy }
    var canCompare: Bool { original != nil && revised != nil && !isBusy }
    var hasChanges: Bool { !(result?.changes.isEmpty ?? true) && !isBusy }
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
            slotMessage = "“\(url.lastPathComponent)” is not a PDF, Word, RTF or text file."
            return false
        }
        slotMessage = nil
        if slot == .original { original = url } else { revised = url }
        invalidate()
        return true
    }

    func clear(_ slot: Slot) {
        if slot == .original { original = nil } else { revised = nil }
        invalidate()
    }

    func swap() {
        guard !isBusy else { return }
        (original, revised) = (revised, original)
        invalidate()
    }

    func compare() {
        guard canCompare, let original, let revised else { return }
        selected = nil
        let options = CompareOptions(normalization: NormalizationOptions(foldQuotes: foldQuotes))
        job.run("Comparing locally on this Mac…") {
            try DocumentComparer(options: options).compare(originalURL: original, revisedURL: revised)
        }
    }

    func cancel() {
        job.cancel()
        exportJob.cancel()
    }

    func step(_ delta: Int) {
        guard let count = result?.changes.count, count > 0 else { return }
        let current = selected ?? (delta > 0 ? 0 : count + 1)
        selected = min(max(current + delta, 1), count)
    }

    func export() {
        guard canExport, let result else { return }
        exportJob.run("Rendering redline PDF…") { try RedlinePDF.render(result) }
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
        exportDocument = nil
        if job.busy { job.cancel() } else { job.reset() }
        exportJob.reset()
    }
}
