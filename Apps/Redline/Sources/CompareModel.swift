import SwiftUI
import Observation
import PDFKit
import FoundryCompare
import FoundryCore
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
    /// Size and modification date of each slot's file, read when the file is placed.
    private(set) var originalInfo: SlipFileInfo?
    private(set) var revisedInfo: SlipFileInfo?
    var foldQuotes = true { didSet { invalidate() } }
    /// Presents the file importer while non-nil. SwiftUI clears it through the `isPresented`
    /// binding *before* delivering the chosen file, so the request is also kept in `requestedSlot`.
    var importing: Slot? { didSet { if let importing { requestedSlot = importing } } }
    private var requestedSlot: Slot?
    var selected: Int?
    /// Which kinds of change are listed and stepped through; the numbers and exports always keep every change.
    var filter: ChangeFilter = .all { didSet { dropHiddenSelection() } }
    /// Text typed in Find in changes; narrows the list together with `filter`.
    var searchText: String = "" { didSet { dropHiddenSelection() } }
    /// Incremented by Find in Changes (⌘F) so the margin notes move keyboard focus to the search field.
    var searchFocusRequest = 0
    /// Presents the Go to Change sheet while true.
    var goingToChange = false
    /// Why the last Go to Change request was refused; nil when there is nothing to say.
    var goToMessage: String?
    var slotMessage: String?
    var exportDocument: ExportDocument?
    var exporting = false
    /// The change list as CSV, handed to its own save panel while `exportingCSV` is true.
    var csvDocument: ExportDocument?
    var exportingCSV = false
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
    /// The changes the current filter and search show, in order.
    var visibleChanges: [Change] { filter.apply(to: result?.changes ?? [], query: searchText) }
    /// The selected change itself, for copying a single block.
    var selectedChange: Change? { result?.changes.first { $0.id == selected } }
    var hasChanges: Bool { !visibleChanges.isEmpty && !isBusy }
    /// True when the kind filter or Find in changes narrows the list below every change.
    var isNarrowed: Bool { filter != .all || !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    /// Copy Shown Changes is offered only while a narrowed list has something to copy.
    var canCopyShownChanges: Bool { result != nil && isNarrowed && !visibleChanges.isEmpty && !isBusy }
    var canGoToChange: Bool { !(result?.changes.isEmpty ?? true) && !isBusy }
    var canExport: Bool { result != nil && !isBusy }
    var errorMessage: String? { job.error ?? exportJob.error }

    func url(for slot: Slot) -> URL? { slot == .original ? original : revised }

    func info(for slot: Slot) -> SlipFileInfo? { slot == .original ? originalInfo : revisedInfo }

    /// True when the Original file is newer than the Revised one, so the slots may be in the wrong order.
    var showsOrderWarning: Bool {
        SlipDetails.originalIsNewer(original: originalInfo?.modified, revised: revisedInfo?.modified)
    }

    /// Reads size and modification date; a value the file system does not report is nil.
    private static func fileInfo(of url: URL) -> SlipFileInfo {
        let values = LocalFiles.withAccess(to: url) { file in
            try? file.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
        }
        return SlipFileInfo(bytes: values?.fileSize, modified: values?.contentModificationDate)
    }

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
        if slot == .original {
            original = url
            originalInfo = Self.fileInfo(of: url)
        } else {
            revised = url
            revisedInfo = Self.fileInfo(of: url)
        }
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
        let (older, newer) = secondIsOlder ? (second, first) : (first, second)
        (original, revised) = (older, newer)
        (originalInfo, revisedInfo) = (Self.fileInfo(of: older), Self.fileInfo(of: newer))
        invalidate()
        slotMessage = String(localized: "Ordered by modification date. Swap if that’s wrong.")
        return true
    }

    private func modificationDate(of url: URL) -> Date {
        (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
    }

    /// Empties a slot; drops the same-file message, since the slots can no longer hold one file twice.
    func clear(_ slot: Slot) {
        if slot == .original {
            original = nil
            originalInfo = nil
        } else {
            revised = nil
            revisedInfo = nil
        }
        invalidate()
        if slotMessage == Self.sameFileMessage { slotMessage = nil }
    }

    /// Swaps the slots; a same-file message stays, because swapping one file with itself changes nothing.
    func swap() {
        guard !isBusy else { return }
        (original, revised) = (revised, original)
        (originalInfo, revisedInfo) = (revisedInfo, originalInfo)
        invalidate()
        if sameFileInBothSlots { slotMessage = Self.sameFileMessage }
    }

    func compare() {
        guard canCompare, let original, let revised else { return }
        selected = nil
        filter = .all
        searchText = ""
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

    /// Selects the change whose number the user typed. A change hidden by the kind filter or the search is
    /// revealed first by resetting both. A refused number leaves the selection, filter and search as they were.
    @discardableResult
    func goToChange(_ input: String) -> Bool {
        let changes = result?.changes ?? []
        guard !changes.isEmpty else {
            goToMessage = String(localized: "There are no changes to go to.")
            return false
        }
        let number = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let id = Int(number), let change = changes.first(where: { $0.id == id }) else {
            goToMessage = String(localized: "Enter a change number from 1 to \(changes.count).")
            return false
        }
        if !visibleChanges.contains(where: { $0.id == change.id }) {
            filter = .all
            searchText = ""
        }
        selected = change.id
        goToMessage = nil
        return true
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

    /// Offers the change list as CSV in a save panel: every change in number order, whatever the filter or search.
    /// Nothing is read from the source files; only the location the user picks is written.
    func exportCSV() {
        guard canExport, let result else { return }
        csvDocument = ExportDocument(data: ChangeListCSV.data(for: result))
        exportingCSV = true
    }

    var csvExportName: String {
        let names = [original, revised].map { $0?.deletingPathExtension().lastPathComponent ?? "" }
        return ChangeListCSV.exportName(original: names[0], revised: names[1])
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

    /// True when the export was refused because a source changed or went missing, both slots still hold
    /// files, and the bench is idle. The refusal is matched against the messages this comparison could produce.
    var canRecompareAfterError: Bool {
        guard let message = exportJob.error, let result, original != nil, revised != nil, !isBusy else { return false }
        let refusals: [ExportGuardError] = [
            .changed(name: result.original.name), .missing(name: result.original.name),
            .changed(name: result.revised.name), .missing(name: result.revised.name),
        ]
        return refusals.contains { $0.errorDescription == message }
    }

    /// Dismisses a refused export and compares the files again, so the new result reads them as they are now.
    func recompareAfterError() {
        guard canRecompareAfterError else { return }
        dismissError()
        compare()
    }

    var exportName: String {
        let names = [original, revised].compactMap { $0?.deletingPathExtension().lastPathComponent }
        return "Redline – " + names.joined(separator: " vs ") + ".pdf"
    }

    /// Clears the selection when the change it names is no longer in the visible list.
    private func dropHiddenSelection() {
        if let selected, !visibleChanges.contains(where: { $0.id == selected }) { self.selected = nil }
    }

    private func invalidate() {
        selected = nil
        filter = .all
        searchText = ""
        goToMessage = nil
        goingToChange = false
        exportDocument = nil
        csvDocument = nil
        exportingCSV = false
        if job.busy { job.cancel() } else { job.reset() }
        exportJob.reset()
    }
}
