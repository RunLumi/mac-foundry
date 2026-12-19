import AppKit
import Foundation
import Observation
import PDFKit
import SwiftUI
import UniformTypeIdentifiers
import FoundryCore
import FoundryMerge

enum InspectorTab: String, CaseIterable, Identifiable {
    case mapping = "Mapping", rows = "Rows", check = "Check", results = "Results"
    var id: String { rawValue }

    var title: String {
        switch self {
        case .mapping: String(localized: "Mapping")
        case .rows: String(localized: "Rows")
        case .check: String(localized: "Check")
        case .results: String(localized: "Results")
        }
    }
}

enum StepDirection {
    case forward, backward
}

enum ImportTarget: Identifiable {
    case template, csv, folder
    var id: Self { self }
    var types: [UTType] {
        switch self {
        case .template: [.pdf]
        case .csv: [.commaSeparatedText, .tabSeparatedText, .plainText]
        case .folder: [.folder]
        }
    }
}

struct RowItem: Identifiable, Sendable {
    let id: Int
    let values: [String]
}

/// One merge job per window. Engines run off the main actor; results are published only if still current.
@MainActor @Observable final class WorkspaceModel {
    private(set) var template: FormTemplate?
    private(set) var templateName = ""
    private(set) var table: CSVTable?
    private(set) var csvName = ""
    private(set) var rowItems: [RowItem] = []
    private(set) var mapping = FieldMapping()
    private(set) var excludedRows: Set<Int> = []
    private(set) var folder: URL?
    private(set) var previewRow = 1
    private(set) var previewDocument: PDFDocument?
    private(set) var previewIssues: [MergeIssue] = []
    private(set) var report: ValidationReport?
    private(set) var progress: JobProgress?
    private(set) var summary: MergeSummary?
    private(set) var isRunning = false
    private(set) var isLoading = false
    /// Where each input was read from, and its fingerprint taken just before that read.
    private(set) var templateURL: URL?
    private(set) var templateFingerprint: InputFingerprint?
    private(set) var csvURL: URL?
    private(set) var csvFingerprint: InputFingerprint?
    /// Set when an input changed or disappeared after it was read. Merge writes nothing while this is set.
    private(set) var staleNotice: String?
    /// Fields the person deliberately left unfilled; kept across Reload Inputs.
    private var deliberatelyUnfilled: Set<String> = []
    var settings = MergeSettings() { didSet { if settings != oldValue { inputsChanged() } } }
    var inspectorTab: InspectorTab = .mapping
    /// Whether the trays beside the proof are shown.
    var showsTrays = true
    /// Presents the file importer while non-nil. SwiftUI clears it through the `isPresented`
    /// binding *before* delivering the chosen file, so the request is also kept in `requestedImport`.
    var pendingImport: ImportTarget? { didSet { if let pendingImport { requestedImport = pendingImport } } }
    private var requestedImport: ImportTarget?
    var alert: String?
    private var runTask: Task<Void, Never>?
    private var validationGeneration = 0
    private var previewGeneration = 0
    /// The preview generation a person asked to hear announced; cleared once that preview is published.
    private var pendingAnnouncementGeneration: Int?

    var plan: MergePlan? {
        guard let template, let table else { return nil }
        return MergePlan(template: template, table: table, mapping: mapping, excludedRows: excludedRows, settings: settings)
    }
    var rowCount: Int { table?.rows.count ?? 0 }
    var canMerge: Bool { !isRunning && folder != nil && report?.canMerge == true }
    var hasProblemRows: Bool { !(report?.rowsWithErrors.isEmpty ?? true) }
    var canCopyRow: Bool { rowCount > 0 }

    /// The proof row as plain text with its problems; nil when there is no table or no such row.
    func copyRowText() -> String? {
        guard let table, rowItems.indices.contains(previewRow - 1) else { return nil }
        return RowClipboard.text(
            row: previewRow,
            headers: table.headers,
            values: rowItems[previewRow - 1].values,
            issues: previewIssues
        )
    }

    /// Puts the current proof row on the pasteboard (the general one unless a test passes its own) as plain text.
    func copyRowToPasteboard(_ pasteboard: NSPasteboard = .general) {
        guard let text = copyRowText() else { return }
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    /// Appends a column or row token to the file name pattern.
    func insertIntoNamePattern(_ token: String) {
        settings.namePattern = NamePatternTokens.inserting(token, into: settings.namePattern)
    }

    /// The next problem row strictly after (forward) or before (backward) `current`, wrapping around.
    /// Nil when there is no other problem row to go to, including when `current` is the only one.
    static func problemRow(in rows: [Int], from current: Int, direction: StepDirection) -> Int? {
        let others = rows.sorted().filter { $0 != current }
        guard !others.isEmpty else { return nil }
        switch direction {
        case .forward: return others.first { $0 > current } ?? others.first
        case .backward: return others.last { $0 < current } ?? others.last
        }
    }

    // MARK: Inputs

    func importChosen(_ url: URL, as target: ImportTarget) {
        switch target {
        case .template: loadTemplate(url)
        case .csv: loadCSV(url)
        case .folder: folder = url
        }
    }

    /// Adds a dropped PDF and/or CSV. Returns false, leaving current inputs untouched, when the drop is refused.
    func handleDrop(_ urls: [URL]) -> Bool {
        guard !isRunning, !isLoading else {
            alert = String(localized: "Wait for the current job to finish before adding files.")
            return false
        }
        switch InputDrop.route(urls) {
        case .failure(let error):
            alert = error.message
            return false
        case .success(let plan):
            if let template = plan.template { importChosen(template, as: .template) }
            if let spreadsheet = plan.spreadsheet { importChosen(spreadsheet, as: .csv) }
            return true
        }
    }

    /// Handles the file importer's answer for whichever import was pending.
    func finishImport(_ result: Result<URL, Error>) {
        guard let target = requestedImport else { return }
        requestedImport = nil
        pendingImport = nil
        switch result {
        case .success(let url): importChosen(url, as: target)
        case .failure(let error): alert = error.localizedDescription
        }
    }

    /// Handles the file exporter's answer: only a failure needs the person's attention.
    func reportExportResult(_ result: Result<URL, Error>) {
        if case .failure(let error) = result { alert = error.localizedDescription }
    }

    private func loadTemplate(_ url: URL) {
        isLoading = true
        Task {
            defer { isLoading = false }
            await readTemplate(url)
        }
    }

    private func loadCSV(_ url: URL) {
        isLoading = true
        Task {
            defer { isLoading = false }
            await readCSV(url)
        }
    }

    /// Reads the template. The fingerprint is taken before the read, so a change during the read shows as stale later.
    private func readTemplate(_ url: URL) async {
        do {
            let (loaded, fingerprint) = try await Task.detached(priority: .userInitiated) { () throws -> (FormTemplate, InputFingerprint?) in
                let fingerprint = InputFingerprint.capture(url)
                return (try TemplateInspector.load(url), fingerprint)
            }.value
            template = loaded
            templateName = url.lastPathComponent
            templateURL = url
            templateFingerprint = fingerprint
            remap()
        } catch {
            let name = url.lastPathComponent
            alert = String(localized: "Cannot use “\(name)”: \(error.localizedDescription)")
        }
    }

    /// Reads the spreadsheet. The fingerprint is taken before the read, as for the template.
    private func readCSV(_ url: URL) async {
        do {
            let (loaded, fingerprint) = try await Task.detached(priority: .userInitiated) { () throws -> (CSVTable, InputFingerprint?) in
                let fingerprint = InputFingerprint.capture(url)
                return (try CSVTable.read(url), fingerprint)
            }.value
            table = loaded
            csvName = url.lastPathComponent
            csvURL = url
            csvFingerprint = fingerprint
            rowItems = loaded.rows.enumerated().map { RowItem(id: $0.offset + 1, values: $0.element) }
            remap()
            inspectorTab = .mapping
        } catch {
            let name = url.lastPathComponent
            alert = String(localized: "Cannot read “\(name)”: \(error.localizedDescription)")
        }
    }

    /// New inputs start from automatic matching with every row included.
    private func remap() {
        if let template, let table {
            mapping = FieldMapping.automatic(fields: template.fields, headers: table.headers)
        } else {
            mapping = FieldMapping()
        }
        deliberatelyUnfilled = []
        excludedRows = []
        previewRow = 1
        summary = nil
        staleNotice = nil
        inputsChanged()
    }

    func assign(_ column: String?, to field: String) {
        setManual(column, to: field)
        inputsChanged()
    }

    private func setManual(_ column: String?, to field: String) {
        mapping = mapping.assigning(column, to: field)
        if column == nil { deliberatelyUnfilled.insert(field) } else { deliberatelyUnfilled.remove(field) }
    }

    // MARK: Reload

    var canReload: Bool { !isRunning && !isLoading && (templateURL != nil || csvURL != nil) }

    /// Reads the template and spreadsheet again from their files. Manual column choices survive when their
    /// field and column still exist; row exclusions are cleared because row numbers may now mean other people.
    func reloadInputs() {
        guard canReload else { return }
        let manual = manualChoices()
        let hadExclusions = !excludedRows.isEmpty
        let templateToRead = templateURL, csvToRead = csvURL
        isLoading = true
        Task {
            defer { isLoading = false }
            if let templateToRead { await readTemplate(templateToRead) }
            if let csvToRead { await readCSV(csvToRead) }
            restoreManualChoices(manual)
            if hadExclusions, excludedRows.isEmpty, alert == nil {
                alert = String(localized: "Inputs reloaded. Row exclusions were cleared because row numbers may now refer to different people.")
            }
            staleNotice = staleInputMessage()
        }
    }

    private struct ManualChoice {
        let field: String
        /// Nil when the person deliberately left the field unfilled.
        let column: String?
    }

    private func manualChoices() -> [ManualChoice] {
        let columns = mapping.assignments
            .filter { !mapping.isAutomatic($0.key) }
            .map { ManualChoice(field: $0.key, column: $0.value) }
        return columns + deliberatelyUnfilled.map { ManualChoice(field: $0, column: nil) }
    }

    /// Re-applies manual choices after a reload. Choices whose field or column has gone are dropped.
    private func restoreManualChoices(_ choices: [ManualChoice]) {
        guard let template else { return }
        let fieldNames = Set(template.fields.map(\.name))
        let headers = Set(table?.headers ?? [])
        for choice in choices where fieldNames.contains(choice.field) {
            if let column = choice.column {
                guard headers.contains(column) else { continue }
                setManual(column, to: choice.field)
            } else {
                setManual(nil, to: choice.field)
            }
        }
        inputsChanged()
    }

    // MARK: Staleness

    /// What to tell the person when a file changed or disappeared after it was read; nil when both are as read.
    func staleInputMessage() -> String? {
        if let templateURL, let templateFingerprint, let message = Self.staleMessage(for: templateURL, recorded: templateFingerprint) {
            return message
        }
        if let csvURL, let csvFingerprint, let message = Self.staleMessage(for: csvURL, recorded: csvFingerprint) {
            return message
        }
        return nil
    }

    private static func staleMessage(for url: URL, recorded: InputFingerprint) -> String? {
        let name = url.lastPathComponent
        switch InputFingerprint.compare(recorded, with: url) {
        case .unchanged:
            return nil
        case .changed:
            return String(localized: "“\(name)” changed after Form Merge read it. Choose File ▸ Reload Inputs (⌘R) to read it again, then check the rows.")
        case .missing:
            return String(localized: "“\(name)” can no longer be found. Choose it again before merging.")
        }
    }

    func setIncluded(_ included: Bool, row: Int) {
        if included { excludedRows.remove(row) } else { excludedRows.insert(row) }
        inputsChanged()
    }

    func excludeRowsWithProblems() {
        guard let rows = report?.rowsWithErrors, !rows.isEmpty else { return }
        excludedRows.formUnion(rows)
        inputsChanged()
    }

    func includeAllRows() {
        excludedRows = []
        inputsChanged()
    }

    // MARK: Preview (the signature interaction)

    /// `announce` is set only for a person's own step or pick; VoiceOver then reads the slug once the preview is ready.
    func showRow(_ row: Int, announce: Bool = false) {
        guard rowCount > 0 else { return }
        previewRow = min(max(1, row), rowCount)
        refreshPreview()
        if announce { pendingAnnouncementGeneration = previewGeneration }
    }

    func step(_ delta: Int) { showRow(previewRow + delta, announce: true) }

    func showNextProblemRow() { showProblemRow(direction: .forward) }
    func showPreviousProblemRow() { showProblemRow(direction: .backward) }

    private func showProblemRow(direction: StepDirection) {
        guard let row = Self.problemRow(in: report?.rowsWithErrors ?? [], from: previewRow, direction: direction) else { return }
        showRow(row, announce: true)
    }

    /// What the row slug says aloud: the row, its output file and whether it is ready.
    var slugSummary: String {
        guard rowCount > 0 else { return String(localized: "Blank template") }
        var parts = [String(localized: "Row \(previewRow) of \(rowCount)")]
        if let name = previewFileName() { parts.append(String(localized: "will be saved as \(name)")) }
        if excludedRows.contains(previewRow) {
            parts.append(String(localized: "excluded"))
        } else if !previewIssues.isEmpty {
            parts.append(String(localized: "\(previewIssues.count) problems, shown blank"))
        } else {
            parts.append(String(localized: "ready"))
        }
        return parts.joined(separator: ", ")
    }

    private func inputsChanged() {
        refreshValidation()
        refreshPreview()
    }

    private func refreshValidation() {
        validationGeneration += 1
        let generation = validationGeneration
        guard let plan else { report = nil; return }
        Task {
            let result = await Task.detached(priority: .userInitiated) { plan.validate() }.value
            if generation == validationGeneration { report = result }
        }
    }

    private func refreshPreview() {
        previewGeneration += 1
        let generation = previewGeneration
        guard let template else { previewDocument = nil; previewIssues = []; return }
        let plan = self.plan, row = previewRow
        Task {
            let data = await Task.detached(priority: .userInitiated) { () -> Data? in
                guard let plan else { return template.data }
                return try? MergeEngine.preview(plan, row: row)
            }.value
            guard generation == previewGeneration else { return }
            let document = data.flatMap { PDFDocument(data: $0) }
            Self.lockFields(in: document)
            previewDocument = document
            previewIssues = plan?.resolve(row: row).issues ?? []
            if pendingAnnouncementGeneration == generation {
                pendingAnnouncementGeneration = nil
                AccessibilityNotification.Announcement(slugSummary).post()
            }
        }
    }

    /// The preview shows what will be written; typing into it would change nothing, so fields are locked.
    private static func lockFields(in document: PDFDocument?) {
        guard let document else { return }
        for index in 0..<document.pageCount {
            document.page(at: index)?.annotations.forEach { $0.isReadOnly = true }
        }
    }

    func previewFileName() -> String? {
        guard let plan, settings.output == .separateFiles else { return nil }
        return plan.fileNames()[previewRow].map { $0 + ".pdf" }
    }

    // MARK: Run

    func merge() {
        guard canMerge, let plan, let folder else { return }
        if let message = staleInputMessage() {
            staleNotice = message
            alert = message
            return
        }
        isRunning = true
        summary = nil
        progress = JobProgress(completed: 0, total: plan.includedRows.count)
        inspectorTab = .results
        let worker = Task.detached(priority: .userInitiated) { [weak self] in
            try await MergeEngine.run(plan, into: folder) { update in
                Task { @MainActor in self?.progress = update }
            }
        }
        runTask = Task {
            defer { isRunning = false; runTask = nil }
            do {
                summary = try await withTaskCancellationHandler { try await worker.value } onCancel: { worker.cancel() }
            } catch {
                alert = error.localizedDescription
            }
        }
    }

    func cancel() { runTask?.cancel() }

    func logDocumentData() -> Data? { summary.map { Data($0.logCSV().utf8) } }
}
