import SwiftUI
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
                    selected = nil; query = ""; folderName = root.lastPathComponent
                    job.run("Measuring regular file sizes…") {
                        try UtilityFiles.scan(root).sorted { $0.bytes > $1.bytes }
                    }
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(job.busy)
            }
            ProductNotice("Logical file sizes only. No estimate of reclaimable space; nothing is deleted.")
            if let files = job.result {
                Text(files.reduce(Int64(0)) { $0 + $1.bytes }, format: .byteCount(style: .file)).font(.system(size: 36, weight: .semibold)).monospacedDigit()
                Text("\(files.count) files in scan scope").foregroundStyle(.secondary)
                TextField("Filter filenames", text: $query)
                let visible = files.filter { query.isEmpty || $0.url.lastPathComponent.localizedCaseInsensitiveContains(query) }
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
                    Button("Reveal in Finder") { if let selected { UtilityPicker.reveal(selected) } }.disabled(selected == nil)
                    if let selected { Text(selected.path).font(.caption).lineLimit(1).truncationMode(.middle).textSelection(.enabled) }
                }
            } else { ContentUnavailableView("Inspect storage safely", systemImage: "internaldrive", description: Text("Select a folder to rank its files by size.")) }
            UtilityJobStatus(job)
        }.padding(20).onDisappear { job.cancel() }
    }
}
