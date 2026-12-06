import SwiftUI
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

@main struct ReclaimApp: App {
    var body: some Scene { WindowGroup { StorageDesk().frame(minWidth: 700, minHeight: 460) }.defaultSize(width: 940, height: 620) }
}
struct StorageDesk: View {
    @State private var job = UtilityJob<[ScannedFile]>()
    @State private var query = ""
    @State private var selected: URL?
    @State private var folderName = ""
    @State private var category = "All types"
    @State private var minimumMB = 0
    @State private var showSummary = true
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Where is the space going?").font(.title2.weight(.semibold))
                    Text(folderName.isEmpty ? "Choose a folder" : folderName).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Scan folder", systemImage: "folder") {
                    guard let root = UtilityPicker.folder() else { return }
                    selected = nil; query = ""; category = "All types"; minimumMB = 0; folderName = root.lastPathComponent
                    job.run("Measuring regular file sizes…") {
                        try UtilityFiles.scan(root).sorted { $0.bytes > $1.bytes }
                    }
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(job.busy)
            }
            ProductNotice("Logical file sizes only. No estimate of reclaimable space; nothing is deleted.")
            if let files = job.result {
                Text(files.reduce(Int64(0)) { $0 + $1.bytes }, format: .byteCount(style: .file)).font(.system(size: 36, weight: .semibold)).monospacedDigit()
                Text("\(files.count) files in scan scope").foregroundStyle(.secondary)
                let types = Dictionary(grouping: files) { file in
                    let ext = file.url.pathExtension.lowercased()
                    return ext.isEmpty ? "(no extension)" : ext
                }
                let ranked = types.map { (name: $0.key, bytes: $0.value.reduce(Int64(0)) { $0 + $1.bytes }) }
                    .sorted { $0.bytes > $1.bytes }
                if showSummary {
                    HStack(alignment: .top, spacing: 16) {
                        ForEach(Array(ranked.prefix(4)), id: \.name) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Button(item.name) { category = item.name }.buttonStyle(.link)
                                Text(item.bytes, format: .byteCount(style: .file)).monospacedDigit()
                                ProgressView(value: Double(item.bytes), total: Double(max(1, ranked.first?.bytes ?? 1)))
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                HStack {
                    TextField("Filter filenames", text: $query)
                    Picker("Type", selection: $category) {
                        Text("All types").tag("All types")
                        ForEach(types.keys.sorted(), id: \.self) { Text($0).tag($0) }
                    }.frame(maxWidth: 220)
                    Picker("Minimum", selection: $minimumMB) {
                        Text("Any size").tag(0); Text("10 MB").tag(10)
                        Text("100 MB").tag(100); Text("1 GB").tag(1000)
                    }.fixedSize()
                    Toggle("Summary", isOn: $showSummary).toggleStyle(.switch)
                }
                let visible = files.filter { file in
                    let ext = file.url.pathExtension.lowercased()
                    return (query.isEmpty || file.url.lastPathComponent.localizedCaseInsensitiveContains(query))
                        && (category == "All types" || category == (ext.isEmpty ? "(no extension)" : ext))
                        && file.bytes >= Int64(minimumMB) * 1_000_000
                }
                Text("\(visible.count) matches · \(visible.reduce(Int64(0)) { $0 + $1.bytes }.formatted(.byteCount(style: .file))) logical bytes").foregroundStyle(.secondary)
                Table(visible, selection: $selected) {
                    TableColumn("File") { file in Text(file.url.lastPathComponent) }
                    TableColumn("Size") { file in
                        HStack {
                            ProgressView(value: Double(file.bytes), total: Double(max(1, files.first?.bytes ?? 1))).tint(.accentColor)
                            Text(file.bytes, format: .byteCount(style: .file)).monospacedDigit()
                        }
                    }
                    TableColumn("Location") { file in Text(file.url.deletingLastPathComponent().path).lineLimit(1) }
                }
                HStack {
                    Button("Reveal in Finder") { if let selected { UtilityPicker.reveal(selected) } }.disabled(!visible.contains(where: { $0.url == selected }))
                    Button("Export filtered list…") {
                        guard let url = UtilityPicker.destination("Reclaim.csv", type: .commaSeparatedText) else { return }
                        // Prefix every path cell with a single quote to inhibit spreadsheet formula interpretation.
                        let rows = visible.map { file in
                            "\"'" + file.url.path.replacingOccurrences(of: "\"", with: "\"\"") + "\"," + String(file.bytes)
                        }
                        do { try LocalFiles.exportNew(Data((["path,logical_bytes"] + rows).joined(separator: "\r\n").utf8), to: url) }
                        catch { job.error = error.localizedDescription }
                    }.disabled(visible.isEmpty)
                    if let selected { Text(selected.path).font(.caption).lineLimit(1).truncationMode(.middle).textSelection(.enabled) }
                }
            } else { ContentUnavailableView("Inspect storage safely", systemImage: "internaldrive", description: Text("Select a folder to rank its files by size.")) }
            UtilityJobStatus(job)
        }.padding(20).onDisappear { job.cancel() }
    }
}
