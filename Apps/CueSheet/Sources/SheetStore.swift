import Foundation
import Observation

/// The open cue sheet and the state the window, menus and tests read and change.
/// Every change assigns a new `CueSheet` value. The imported marker file is only read, never written.
@MainActor
@Observable
final class SheetStore {
    private(set) var sheet: CueSheet
    /// Text of the last successful import. A frame-rate change re-reads it.
    private(set) var sourceText: String?
    /// Describes rows the last import skipped, or nil when none were skipped.
    private(set) var importNote: String?
    /// A plain sentence for the alert. Set on import or export failure, cleared by the alert.
    var errorMessage: String?
    var selection: Cue.ID?
    /// The file the sheet was last saved to or opened from. Nil until the first save or open.
    private(set) var projectURL: URL?
    /// The sheet as it was at the last save or open. Compared with `sheet` to show unsaved changes.
    private(set) var savedSheet: CueSheet
    /// The Open Recent list. Nil in tests and previews; the app supplies one so opened and saved files are remembered.
    let recentProjects: RecentProjectsStore?
    /// Undo and redo for edits, imports and frame-rate changes. Cleared when a project is opened.
    private(set) var history = EditHistory()

    init(sheet: CueSheet = CueSheet(), recentProjects: RecentProjectsStore? = nil) {
        self.sheet = sheet
        self.savedSheet = sheet
        self.recentProjects = recentProjects
    }

    // MARK: - Projects

    /// Records that the sheet was written to `url` and adds the file to Open Recent.
    func markSaved(to url: URL) {
        projectURL = url
        savedSheet = sheet
        recentProjects?.note(url)
    }

    /// Replaces the open sheet with a saved one. On success the marker text, selection and notes of the previous sheet are cleared.
    func openProject(_ project: CueSheetProject, from url: URL) {
        history.clear()
        sheet = project.sheet
        sourceText = project.sourceText
        savedSheet = project.sheet
        projectURL = url
        importNote = nil
        selection = nil
        errorMessage = nil
    }

    // MARK: - Derived state

    var cueIssues: [CueIssue] { CueSheetValidator.cueIssues(sheet) }

    var sheetIssues: [SheetIssue] { CueSheetValidator.sheetIssues(sheet) }

    var issueCount: Int { cueIssues.count + sheetIssues.count }

    func issues(for id: Cue.ID) -> [CueIssue] {
        cueIssues.filter { $0.cueID == id }
    }

    var cueCountText: String {
        let count = sheet.cues.count
        return count == 1 ? String(localized: "1 cue") : String(localized: "\(count) cues")
    }

    var summaryText: String {
        String(localized: "\(cueCountText) · \(Timecode.minutesAndSeconds(sheet.totalMusicSeconds)) of music")
    }

    /// One sentence for the status bar. An empty sheet asks for a file first; otherwise issues come before readiness.
    var statusText: String {
        guard !sheet.cues.isEmpty else {
            return String(localized: "Import a marker file to start a cue sheet.")
        }
        let cueList = cueIssues
        let sheetList = sheetIssues
        let total = cueList.count + sheetList.count
        if total > 0 {
            let first = sheetList.first?.message ?? cueList.first?.message ?? ""
            let countText = total == 1 ? String(localized: "1 issue") : String(localized: "\(total) issues")
            return String(localized: "\(countText) · \(first)")
        }
        return String(localized: "Ready to export: \(cueCountText), \(Timecode.minutesAndSeconds(sheet.totalMusicSeconds)) of music.")
    }

    /// Basis points of the shares held by one role, summed across all parties of that role.
    func shareTotal(for role: PartyRole) -> Int {
        sheet.parties.filter { $0.role == role }.reduce(0) { $0 + $1.shareBasisPoints }
    }

    /// "Composers 90% of 100%" while shares are unsettled, "Publishers 100%" once they add up exactly.
    func meterText(for role: PartyRole) -> String {
        let label = Self.label(for: role)
        let total = shareTotal(for: role)
        if total == Party.fullShare {
            return String(localized: "\(label) 100%")
        }
        return String(localized: "\(label) \(Party.formatPercent(total))% of 100%")
    }

    private static func label(for role: PartyRole) -> String {
        switch role {
        case .composer: String(localized: "Composers")
        case .publisher: String(localized: "Publishers")
        }
    }

    // MARK: - Importing

    /// Parses marker text at the sheet's frame rate. On failure the sheet, its source text and its note stay as they were.
    func importText(_ text: String) {
        do {
            let result = try MarkerImporter.importMarkers(text: text, rate: sheet.rate)
            var updated = sheet
            updated.cues = MarkerImporter.cues(from: result)
            recordUndo()
            sheet = updated
            sourceText = text
            importNote = Self.skipNote(for: result.skippedLines)
            selection = nil
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Reads a marker file off the main actor, then applies it on the main actor unless the import was cancelled.
    func importFile(at url: URL) async {
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped { url.stopAccessingSecurityScopedResource() }
        }
        do {
            let text = try await Task.detached(priority: .userInitiated) {
                try SheetFileReader.readText(at: url)
            }.value
            guard !Task.isCancelled else { return }
            importText(text)
        } catch let error as MarkerImportError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = String(localized: "CueSheet could not read this file.")
        }
    }

    /// Changes the frame rate. Re-imports the last file at the new rate. When the cue count is unchanged,
    /// each cue keeps its number, title and usage by position.
    func setRate(_ rate: FrameRate) {
        guard rate != sheet.rate else { return }
        guard let text = sourceText else {
            edit { $0.rate = rate }
            return
        }
        do {
            let result = try MarkerImporter.importMarkers(text: text, rate: rate)
            let fresh = MarkerImporter.cues(from: result)
            var updated = sheet
            updated.rate = rate
            updated.cues = Self.reconciled(fresh, previous: sheet.cues)
            recordUndo()
            sheet = updated
            importNote = Self.skipNote(for: result.skippedLines)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    static func reconciled(_ fresh: [Cue], previous: [Cue]) -> [Cue] {
        guard fresh.count == previous.count else { return fresh }
        return zip(fresh, previous).map { new, old in
            Cue(id: old.id, number: old.number, title: old.title, start: new.start, end: new.end, usage: old.usage, partiesOverride: old.partiesOverride)
        }
    }

    static func skipNote(for lines: [Int]) -> String? {
        guard !lines.isEmpty else { return nil }
        let list = lines.map(String.init).joined(separator: ", ")
        if lines.count == 1 {
            return String(localized: "Skipped 1 row that had no name or start time (line \(list)).")
        }
        return String(localized: "Skipped \(lines.count) rows that had no name or start time (lines \(list)).")
    }

    // MARK: - Selection

    /// Moves selection to the next cue after the current one that has an issue, wrapping to the top.
    /// Does nothing when no cue has an issue.
    func selectNextIssue() {
        let issueCueIDs = Set(cueIssues.map(\.cueID))
        let cues = sheet.cues
        guard !issueCueIDs.isEmpty, !cues.isEmpty else { return }
        let current = selection.flatMap { id in cues.firstIndex { $0.id == id } } ?? -1
        for step in 1...cues.count {
            let index = (current + step) % cues.count
            if issueCueIDs.contains(cues[index].id) {
                selection = cues[index].id
                return
            }
        }
    }

    var canSelectIssue: Bool { !cueIssues.isEmpty }

    // MARK: - Editing

    func setProduction(_ text: String) {
        edit { $0.production = text }
    }

    func setEpisode(_ text: String) {
        edit { $0.episode = text }
    }

    func setNumber(_ number: String, for id: Cue.ID) {
        updateCue(id) { $0.number = number }
    }

    func setTitle(_ title: String, for id: Cue.ID) {
        updateCue(id) { $0.title = title }
    }

    /// Sets the library or source the cue's music comes from, as typed (the field commits on every keystroke, so spaces stay).
    /// Empty text clears it (original score). Exports trim it through `Cue.libraryText`.
    func setLibrary(_ text: String, for id: Cue.ID) {
        updateCue(id) { $0.library = text.isEmpty ? nil : text }
    }

    /// Sets the In point from typed text at the sheet's frame rate. Returns false, and changes nothing, when the text is not a timecode
    /// or the cue does not exist.
    @discardableResult
    func setStart(_ text: String, for id: Cue.ID) -> Bool {
        guard let start = Timecode.parse(text.trimmedText, rate: sheet.rate),
              sheet.cues.contains(where: { $0.id == id }) else { return false }
        updateCue(id) { $0.start = start }
        return true
    }

    /// Sets the Out point from typed text. Empty or whitespace-only text clears it. Returns false, and changes nothing,
    /// when the text is not a timecode or the cue does not exist.
    @discardableResult
    func setEnd(_ text: String, for id: Cue.ID) -> Bool {
        let trimmed = text.trimmedText
        let end: Timecode?
        if trimmed.isEmpty {
            end = nil
        } else {
            guard let parsed = Timecode.parse(trimmed, rate: sheet.rate) else { return false }
            end = parsed
        }
        guard sheet.cues.contains(where: { $0.id == id }) else { return false }
        updateCue(id) { $0.end = end }
        return true
    }

    func setUsage(_ usage: UsageCode, for id: Cue.ID) {
        updateCue(id) { $0.usage = usage }
    }

    /// Gives one cue its own credits, or returns it to the sheet-level credits when `parties` is nil.
    func setOverride(_ parties: [Party]?, for cueID: Cue.ID) {
        updateCue(cueID) { $0.partiesOverride = parties }
    }

    /// True when the cue has its own credits rather than the sheet-level ones.
    func hasOverride(_ cueID: Cue.ID) -> Bool {
        sheet.cues.first { $0.id == cueID }?.partiesOverride != nil
    }

    /// Replaces every composer and publisher. The credits editor commits here when the user presses Done.
    func replaceParties(_ parties: [Party]) {
        edit { $0.parties = parties }
    }

    private func edit(_ change: (inout CueSheet) -> Void) {
        var updated = sheet
        change(&updated)
        guard updated != sheet else { return }
        recordUndo()
        sheet = updated
    }

    // MARK: - Undo and redo

    private var snapshot: EditSnapshot {
        EditSnapshot(sheet: sheet, sourceText: sourceText, importNote: importNote)
    }

    private func recordUndo() {
        history.record(snapshot)
    }

    /// The first cue in `new` that is absent from `old` or differs from it, or nil when the cues are unchanged.
    static func firstChangedCueID(from old: [Cue], to new: [Cue]) -> Cue.ID? {
        let before = Dictionary(old.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return new.first { before[$0.id] != $0 }?.id
    }

    private func restore(_ state: EditSnapshot) {
        let changed = Self.firstChangedCueID(from: sheet.cues, to: state.sheet.cues)
        sheet = state.sheet
        sourceText = state.sourceText
        importNote = state.importNote
        if let id = selection, !state.sheet.cues.contains(where: { $0.id == id }) { selection = nil }
        if let changed { selection = changed }
    }

    var canUndo: Bool { history.canUndo }
    var canRedo: Bool { history.canRedo }

    func undo() {
        guard let state = history.undo(current: snapshot) else { return }
        restore(state)
    }

    func redo() {
        guard let state = history.redo(current: snapshot) else { return }
        restore(state)
    }

    private func updateCue(_ id: Cue.ID, _ change: (inout Cue) -> Void) {
        edit { sheet in
            sheet.cues = sheet.cues.map { cue in
                guard cue.id == id else { return cue }
                var copy = cue
                change(&copy)
                return copy
            }
        }
    }

    // MARK: - Export

    func csvData() -> Data {
        CueSheetCSV.data(for: sheet)
    }

    func pdfData() -> Data {
        CueSheetPDF.data(for: sheet)
    }

    func suggestedName(ext: String) -> String {
        CueSheetCSV.suggestedFileName(for: sheet, ext: ext)
    }

    func reportExportFailure() {
        errorMessage = String(localized: "CueSheet could not save the file. Choose another location and try again.")
    }
}
