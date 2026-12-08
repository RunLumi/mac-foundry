import SwiftUI
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

@main struct ReclaimApp: App {
    var body: some Scene { WindowGroup { StorageDesk().frame(minWidth: 700, minHeight: 460).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "chart.pie", red: 0.62, green: 0.391, blue: 0.059)) }.defaultSize(width: 940, height: 620) }
}
struct StorageDesk: View {
    @State private var job = UtilityJob<[ReclaimFileMeasurement]>()
    @State private var query = ""
    @State private var selected: URL?
    @State private var folderName = ""
    @State private var category = "All types"
    @State private var minimumMB = 0
    @State private var showSummary = true
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle("Where is the space going?", subtitle: folderName.isEmpty ? "Choose a folder" : folderName)
                Spacer()
                Button("Scan folder", systemImage: "folder") {
                    guard let root = UtilityPicker.folder() else { return }
                    selected = nil; query = ""; category = "All types"; minimumMB = 0; folderName = root.lastPathComponent
                    job.run("Measuring logical and allocated file sizes…") {
                        try ReclaimMeasurement.scan(root).sorted { $0.logicalBytes > $1.logicalBytes }
                    }
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(job.busy)
            }
            ProductNotice("Scans up to 20,000 enumerated items. Hidden items, package interiors, and symbolic links are skipped. Any unreadable item or an oversized scope stops the scan without a partial total. Shows logical size and file-system-reported allocated blocks when available. APFS clones may share blocks, so totals can overlap; they are not a space-freed estimate. Nothing is deleted.")
            if let files = job.result {
                Text(files.reduce(Int64(0)) { $0 + $1.logicalBytes }, format: .byteCount(style: .file)).font(.system(size: 36, weight: .semibold)).monospacedDigit()
                Text("Logical bytes · \(files.count) files in scan scope").foregroundStyle(.foundrySecondary)
                let knownAllocated = files.filter { $0.allocatedBytes != nil }.count
                let reportedAllocatedTotal = ReclaimMeasurement.reportedAllocatedTotal(files)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Reported allocated")
                    if let reportedAllocatedTotal {
                        Text(reportedAllocatedTotal, format: .byteCount(style: .file)).monospacedDigit()
                    } else if knownAllocated < files.count {
                        Text("Unknown for some files").foregroundStyle(.foundrySecondary)
                    } else {
                        Text("Total exceeds supported range").foregroundStyle(.foundrySecondary)
                    }
                    Text("· \(knownAllocated)/\(files.count) files").foregroundStyle(.foundrySecondary)
                }
                if files.contains(where: { $0.mayShareFileContent == true }) {
                    Text("Some files may share APFS blocks; summing per-file allocation can overstate unique storage.")
                        .font(.caption).foregroundStyle(.foundrySecondary)
                }
                let types = Dictionary(grouping: files) { UtilityFiles.typeCategory(for: $0.scanned) }
                let ranked = types.map { (name: $0.key, bytes: $0.value.reduce(Int64(0)) { $0 + $1.logicalBytes }) }
                    .sorted { $0.bytes > $1.bytes }
                if showSummary {
                    Text("Largest types · logical bytes").font(.caption).foregroundStyle(.foundrySecondary)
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
                let visible = ReclaimMeasurement.filtered(
                    files,
                    nameQuery: query,
                    typeCategory: category == "All types" ? nil : category,
                    minimumLogicalBytes: Int64(minimumMB) * 1_000_000
                )
                Text("\(visible.count) matches · \(visible.reduce(Int64(0)) { $0 + $1.logicalBytes }.formatted(.byteCount(style: .file))) logical bytes").foregroundStyle(.foundrySecondary)
                Table(visible, selection: $selected) {
                    TableColumn("File") { file in Text(file.url.lastPathComponent) }
                    TableColumn("Logical size") { file in
                        HStack {
                            ProgressView(value: Double(file.logicalBytes), total: Double(max(1, files.first?.logicalBytes ?? 1))).tint(.accentColor)
                            Text(file.logicalBytes, format: .byteCount(style: .file)).monospacedDigit()
                        }
                    }
                    TableColumn("Reported allocated") { file in
                        VStack(alignment: .leading, spacing: 2) {
                            if let bytes = file.allocatedBytes {
                                Text(bytes, format: .byteCount(style: .file)).monospacedDigit()
                            } else {
                                Text("Unknown").foregroundStyle(.foundrySecondary)
                            }
                            if file.isSparse == true { Text("Sparse file").font(.caption).foregroundStyle(.foundrySecondary) }
                            if file.mayShareFileContent == true { Text("May share blocks").font(.caption).foregroundStyle(.foundrySecondary) }
                        }
                    }
                    TableColumn("Location") { file in Text(file.url.deletingLastPathComponent().path).lineLimit(1) }
                }
                HStack {
                    Button("Reveal in Finder") { if let selected { UtilityPicker.reveal(selected) } }.disabled(!visible.contains(where: { $0.url == selected }))
                    Button("Export filtered list…") {
                        guard let url = UtilityPicker.destination("Reclaim.csv", type: .commaSeparatedText) else { return }
                        do { try LocalFiles.exportNew(ReclaimMeasurement.allocationCSV(visible), to: url) }
                        catch { job.error = error.localizedDescription }
                    }.disabled(visible.isEmpty)
                        .help("CSV includes full absolute paths and reported allocation values. APFS clones can share blocks; this is not recoverable-space data.")
                    if let selected { Text(selected.path).font(.caption).lineLimit(1).truncationMode(.middle).textSelection(.enabled) }
                }
            } else { WorkspaceEmptyState("Inspect storage safely", systemImage: "internaldrive", detail: "Select a folder to rank its files by size.") }
            UtilityJobStatus(job)
        }.foundryWorkspace().onDisappear { job.cancel() }
    }
}
