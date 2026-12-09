import SwiftUI
import Observation
import AppKit
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

struct ArchiveResult: Sendable {
    let entries: [ZIPEntry]
    let data: Data?
    let inputArchive: Data
}

/// The archive operations behind ArchiveDesk, kept out of the view so they can be unit tested.
enum ArchiveWorkflow {
    static let inspectionLimit = StoredZIP.maximumBytes + 2 * 1024 * 1024

    /// Builds a new in-memory ZIP from the selected files and lists its manifest.
    static func create(from inputs: [URL]) throws -> ArchiveResult {
        let data = try StoredZIP.make(files: inputs)
        return ArchiveResult(entries: try StoredZIP.entries(in: data), data: data, inputArchive: data)
    }

    /// Reads an existing ZIP's central directory without creating a new archive.
    static func inspect(_ url: URL) throws -> ArchiveResult {
        let bytes = try BatchFiles.readBounded(url, maximum: inspectionLimit)
        return ArchiveResult(entries: try StoredZIP.entries(in: bytes), data: nil, inputArchive: bytes)
    }
}
@main struct ArchiveFlowApp: App {
    var body: some Scene { WindowGroup { ArchiveDesk().frame(minWidth: 680, minHeight: 460).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "archivebox", red: 0.61, green: 0.396, blue: 0.127)) }.defaultSize(width: 900, height: 600) }
}
/// Selection, job and save state behind ArchiveDesk. The view only asks the pickers and forwards the answers.
@MainActor @Observable final class ArchiveDeskModel {
    let job = UtilityJob<ArchiveResult>()
    let extraction = UtilityJob<URL>()
    private(set) var selected: [URL] = []
    private(set) var saved: URL?

    /// Both archive jobs block the Add/Create/Inspect buttons.
    var controlsDisabled: Bool { job.busy || extraction.busy }

    /// An empty pick (cancelled panel) keeps the current selection and result.
    func addFiles(_ files: [URL]) {
        guard !files.isEmpty else { return }
        selected = files; saved = nil; job.reset(); extraction.reset()
    }

    func createZIP() {
        let inputs = selected
        saved = nil; extraction.reset()
        job.run("Writing archive in memory…") { try ArchiveWorkflow.create(from: inputs) }
    }

    func inspectZIP(_ url: URL) {
        saved = nil; selected = []; extraction.reset()
        job.run("Reading the central directory…") { try ArchiveWorkflow.inspect(url) }
    }

    func extract(_ archive: Data, into parent: URL) {
        extraction.run("Checking paths, expanding and validating CRCs…", publishesExternalChanges: true) {
            try StoredZIP.extractFlat(archive, into: parent)
        }
    }

    /// Writes the new archive without overwriting; a failure is shown on the job status line.
    func save(_ data: Data, to url: URL) {
        do { try LocalFiles.exportNew(data, to: url); saved = url }
        catch { job.error = error.localizedDescription }
    }

    func cancelAll() { job.cancel(); extraction.cancel() }
}

struct ArchiveDesk: View {
    @State private var model: ArchiveDeskModel
    init(model: ArchiveDeskModel = ArchiveDeskModel()) { _model = State(initialValue: model) }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            WorkspaceTitle("Archive workbench")
            ProductNotice("ZIP32 · compressed archives, directory inspection and bounded flat extraction. Originals stay unchanged.")
            HStack {
                Button("Add files", systemImage: "plus") {
                    model.addFiles(UtilityPicker.files(multiple: true))
                }.keyboardShortcut("o", modifiers: .command)
                Button("Create ZIP") { model.createZIP() }.disabled(model.selected.isEmpty)
                Button("Inspect ZIP", systemImage: "doc.zipper") {
                    guard let url = UtilityPicker.files([.zip]).first else { return }
                    model.inspectZIP(url)
                }
            }.disabled(model.controlsDisabled)
            if let result = model.job.result {
                Text("\(result.entries.count) archive entries · directory only").font(.headline)
                Table(result.entries) {
                    TableColumn("Entry") { entry in Text(entry.name).textSelection(.enabled) }
                    TableColumn("Stored bytes") { entry in Text(Int64(entry.compressedBytes), format: .byteCount(style: .file)).monospacedDigit() }
                    TableColumn("Original bytes") { entry in Text(Int64(entry.uncompressedBytes), format: .byteCount(style: .file)).monospacedDigit() }
                }
                HStack {
                    Button("Extract flat files…", systemImage: "archivebox") {
                        guard let parent = UtilityPicker.folder() else { return }
                        model.extract(result.inputArchive, into: parent)
                    }.disabled(model.extraction.busy)
                    if let folder = model.extraction.result { Button("Reveal extracted folder") { UtilityPicker.reveal(folder) } }
                    Text("Flat files only · new folder").foregroundStyle(.foundrySecondary)
                }
                if let data = result.data {
                    HStack {
                        Button("Save new ZIP…") {
                            guard let url = UtilityPicker.destination("Archive.zip", type: .zip) else { return }
                            model.save(data, to: url)
                        }.buttonStyle(.borderedProminent)
                        if let saved = model.saved { Button("Reveal saved ZIP") { UtilityPicker.reveal(saved) } }
                    }
                }
            } else if model.selected.isEmpty {
                WorkspaceEmptyState("Choose files or a ZIP", systemImage: "archivebox", detail: "No files are uploaded or extracted.")
            } else {
                List(model.selected, id: \.self) { Text($0.lastPathComponent) }
            }
            UtilityJobStatus(model.job)
            UtilityJobStatus(model.extraction)
        }.foundryWorkspace().onDisappear { model.cancelAll() }
    }
}
