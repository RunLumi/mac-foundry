import SwiftUI
import AppKit
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private struct ArchiveResult: Sendable {
    let entries: [ZIPEntry]
    let data: Data?
}
@main struct ArchiveFlowApp: App {
    var body: some Scene { WindowGroup { ArchiveDesk().frame(minWidth: 680, minHeight: 460) }.defaultSize(width: 900, height: 600) }
}
struct ArchiveDesk: View {
    @State private var job = UtilityJob<ArchiveResult>()
    @State private var selected: [URL] = []
    @State private var saved: URL?
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Archive workbench").font(.title2.weight(.semibold))
            ProductNotice("Engineering preview · ZIP32 directory inspection and uncompressed ZIP creation. Originals stay unchanged.")
            HStack {
                Button("Add files", systemImage: "plus") {
                    let files = UtilityPicker.files(multiple: true)
                    if !files.isEmpty { selected = files; saved = nil; job.reset() }
                }.keyboardShortcut("o", modifiers: .command)
                Button("Create ZIP") {
                    let inputs = selected
                    saved = nil
                    job.run("Writing archive in memory…") {
                        let data = try StoredZIP.make(files: inputs)
                        return ArchiveResult(entries: try StoredZIP.entries(in: data), data: data)
                    }
                }.disabled(selected.isEmpty)
                Button("Inspect ZIP", systemImage: "doc.zipper") {
                    guard let url = UtilityPicker.files([.zip]).first else { return }
                    saved = nil; selected = []
                    job.run("Reading the central directory…") {
                        let bytes = try BatchFiles.readBounded(url, maximum: StoredZIP.maximumBytes + 2 * 1024 * 1024)
                        return ArchiveResult(entries: try StoredZIP.entries(in: bytes), data: nil)
                    }
                }
            }.disabled(job.busy)
            if let result = job.result {
                Text("\(result.entries.count) archive entries · directory only").font(.headline)
                Table(result.entries) {
                    TableColumn("Entry") { entry in Text(entry.name).textSelection(.enabled) }
                    TableColumn("Stored bytes") { entry in Text(Int64(entry.compressedBytes), format: .byteCount(style: .file)).monospacedDigit() }
                    TableColumn("Original bytes") { entry in Text(Int64(entry.uncompressedBytes), format: .byteCount(style: .file)).monospacedDigit() }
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
                ContentUnavailableView("Choose files or a ZIP", systemImage: "archivebox", description: Text("No files are uploaded or extracted."))
            } else {
                List(selected, id: \.self) { Text($0.lastPathComponent) }
            }
            UtilityJobStatus(job)
        }.padding(20).onDisappear { job.cancel() }
    }
}
