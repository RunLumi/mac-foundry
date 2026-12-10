import Foundation
import Observation
import PDFKit
import UniformTypeIdentifiers
import FoundryCore
import FoundryMerge

enum InspectorTab: String, CaseIterable, Identifiable {
    case mapping = "Mapping", rows = "Rows", check = "Check", results = "Results"
    var id: String { rawValue }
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
    var settings = MergeSettings() { didSet { if settings != oldValue { inputsChanged() } } }
    var inspectorTab: InspectorTab = .mapping
    /// Presents the file importer while non-nil. SwiftUI clears it through the `isPresented`
    /// binding *before* delivering the chosen file, so the request is also kept in `requestedImport`.
    var pendingImport: ImportTarget? { didSet { if let pendingImport { requestedImport = pendingImport } } }
    private var requestedImport: ImportTarget?
    var alert: String?
    private var runTask: Task<Void, Never>?
    private var validationGeneration = 0
    private var previewGeneration = 0

    var plan: MergePlan? {
        guard let template, let table else { return nil }
        return MergePlan(template: template, table: table, mapping: mapping, excludedRows: excludedRows, settings: settings)
    }
    var rowCount: Int { table?.rows.count ?? 0 }
    var canMerge: Bool { !isRunning && folder != nil && report?.canMerge == true }

    // MARK: Inputs

    func importChosen(_ url: URL, as target: ImportTarget) {
        switch target {
        case .template: loadTemplate(url)
        case .csv: loadCSV(url)
        case .folder: folder = url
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
            do {
                let loaded = try await Task.detached(priority: .userInitiated) { try TemplateInspector.load(url) }.value
                template = loaded
                templateName = url.lastPathComponent
                remap()
            } catch { alert = "Cannot use “\(url.lastPathComponent)”: \(error.localizedDescription)" }
        }
    }

    private func loadCSV(_ url: URL) {
        isLoading = true
        Task {
            defer { isLoading = false }
            do {
                let loaded = try await Task.detached(priority: .userInitiated) { try CSVTable.read(url) }.value
                table = loaded
                csvName = url.lastPathComponent
                rowItems = loaded.rows.enumerated().map { RowItem(id: $0.offset + 1, values: $0.element) }
                remap()
                inspectorTab = .mapping
            } catch { alert = "Cannot read “\(url.lastPathComponent)”: \(error.localizedDescription)" }
        }
    }

    /// New inputs start from automatic matching with every row included.
    private func remap() {
        if let template, let table {
            mapping = FieldMapping.automatic(fields: template.fields, headers: table.headers)
        } else {
            mapping = FieldMapping()
        }
        excludedRows = []
        previewRow = 1
        summary = nil
        inputsChanged()
    }

    func assign(_ column: String?, to field: String) {
        mapping = mapping.assigning(column, to: field)
        inputsChanged()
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

    func showRow(_ row: Int) {
        guard rowCount > 0 else { return }
        previewRow = min(max(1, row), rowCount)
        refreshPreview()
    }

    func step(_ delta: Int) { showRow(previewRow + delta) }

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
