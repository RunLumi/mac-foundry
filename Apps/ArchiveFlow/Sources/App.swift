import SwiftUI
import AppKit
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private struct ArchiveResult: Sendable {
    let entries: [ZIPEntry]
    let data: Data?
    let inputArchive: Data
}
@main struct ArchiveFlowApp: App {
    var body: some Scene { WindowGroup { ArchiveDesk().frame(minWidth: 680, minHeight: 460).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "archivebox", red: 0.61, green: 0.396, blue: 0.127)) }.defaultSize(width: 900, height: 600) }
}
struct ArchiveDesk: View {
    @State private var job = UtilityJob<ArchiveResult>()
    @State private var selected: [URL] = []
    @State private var saved: URL?
    @State private var extraction = UtilityJob<URL>()
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            WorkspaceTitle("Archive workbench")
            ProductNotice("ZIP32 · compressed archives, directory inspection and bounded flat extraction. Originals stay unchanged.")
            HStack {
                Button("Add files", systemImage: "plus") {
                    let files = UtilityPicker.files(multiple: true)
                    if !files.isEmpty { selected = files; saved = nil; job.reset(); extraction.reset() }
                }.keyboardShortcut("o", modifiers: .command)
                Button("Create ZIP") {
                    let inputs = selected
                    saved = nil; extraction.reset()
                    job.run("Writing archive in memory…") {
                        let data = try StoredZIP.make(files: inputs)
                        return ArchiveResult(entries: try StoredZIP.entries(in: data), data: data, inputArchive: data)
                    }
                }.disabled(selected.isEmpty)
                Button("Inspect ZIP", systemImage: "doc.zipper") {
                    guard let url = UtilityPicker.files([.zip]).first else { return }
                    saved = nil; selected = []; extraction.reset()
                    job.run("Reading the central directory…") {
                        let bytes = try BatchFiles.readBounded(url, maximum: StoredZIP.maximumBytes + 2 * 1024 * 1024)
                        return ArchiveResult(entries: try StoredZIP.entries(in: bytes), data: nil, inputArchive: bytes)
                    }
                }
            }.disabled(job.busy || extraction.busy)
            if let result = job.result {
                Text("\(result.entries.count) archive entries · directory only").font(.headline)
                Table(result.entries) {
                    TableColumn("Entry") { entry in Text(entry.name).textSelection(.enabled) }
                    TableColumn("Stored bytes") { entry in Text(Int64(entry.compressedBytes), format: .byteCount(style: .file)).monospacedDigit() }
                    TableColumn("Original bytes") { entry in Text(Int64(entry.uncompressedBytes), format: .byteCount(style: .file)).monospacedDigit() }
                }
                HStack {
                    Button("Extract flat files…", systemImage: "archivebox") {
                        guard let parent = UtilityPicker.folder() else { return }
                        let data = result.inputArchive
                        extraction.run("Checking paths, expanding and validating CRCs…", publishesExternalChanges: true) {
                            try StoredZIP.extractFlat(data, into: parent)
                        }
                    }.disabled(extraction.busy)
                    if let folder = extraction.result { Button("Reveal extracted folder") { UtilityPicker.reveal(folder) } }
                    Text("Flat files only · new folder").foregroundStyle(.foundrySecondary)
                }
                if let data = result.data {
                    HStack {
                        Button("Save new ZIP…") {
                            guard let url = UtilityPicker.destination("Archive.zip", type: .zip) else { return }
                            do { try LocalFiles.exportNew(data, to: url); saved = url }
                            catch { job.error = error.localizedDescription }
                        }.buttonStyle(.borderedProminent)
                        if let saved { Button("Reveal saved ZIP") { UtilityPicker.reveal(saved) } }
                    }
                }
            } else if selected.isEmpty {
                WorkspaceEmptyState("Choose files or a ZIP", systemImage: "archivebox", detail: "No files are uploaded or extracted.")
            } else {
                List(selected, id: \.self) { Text($0.lastPathComponent) }
            }
            UtilityJobStatus(job)
            UtilityJobStatus(extraction)
        }.foundryWorkspace().onDisappear { job.cancel(); extraction.cancel() }
    }
}
