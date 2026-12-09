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
    @State private var category = ReclaimFilter.allTypes
    @State private var minimumMB = 0
    @State private var showSummary = true
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle("Where is the space going?", subtitle: folderName.isEmpty ? "Choose a folder" : folderName)
                Spacer()
                Button("Scan folder", systemImage: "folder") {
                    guard let root = UtilityPicker.folder() else { return }
                    selected = nil; query = ""; category = ReclaimFilter.allTypes; minimumMB = 0; folderName = root.lastPathComponent
                    job.run("Measuring logical and allocated file sizes…") {
                        try ReclaimMeasurement.scanRanked(root)
                    }
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(job.busy)
            }
            ProductNotice("Scans up to 20,000 enumerated items. Hidden items, package interiors, and symbolic links are skipped. Any unreadable item or an oversized scope stops the scan without a partial total. Shows logical size and file-system-reported allocated blocks when available. APFS clones may share blocks, so totals can overlap; they are not a space-freed estimate. Nothing is deleted.")
            if let files = job.result {
                let summary = ReclaimSummary(files: files)
                Text(summary.logicalBytes, format: .byteCount(style: .file)).font(.system(size: 36, weight: .semibold)).monospacedDigit()
                Text(summary.scopeLabel).foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Reported allocated")
                    switch summary.allocated {
                    case .reported(let total):
                        Text(total, format: .byteCount(style: .file)).monospacedDigit()
                    case .unknownForSomeFiles:
                        Text("Unknown for some files").foregroundStyle(.secondary)
                    case .exceedsSupportedRange:
                        Text("Total exceeds supported range").foregroundStyle(.secondary)
                    }
                    Text(summary.allocatedCountLabel).foregroundStyle(.secondary)
                }
                if summary.mayShareBlocks {
                    Text("Some files may share APFS blocks; summing per-file allocation can overstate unique storage.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                if showSummary {
                    Text("Largest types · logical bytes").font(.caption).foregroundStyle(.secondary)
                    HStack(alignment: .top, spacing: 16) {
                        ForEach(summary.topTypes, id: \.name) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Button(item.name) { category = item.name }.buttonStyle(.link)
                                Text(item.bytes, format: .byteCount(style: .file)).monospacedDigit()
                                ProgressView(value: Double(item.bytes), total: summary.typeBarScale)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                HStack {
                    TextField("Filter filenames", text: $query)
                    Picker("Type", selection: $category) {
                        Text(ReclaimFilter.allTypes).tag(ReclaimFilter.allTypes)
                        ForEach(summary.typeNames, id: \.self) { Text($0).tag($0) }
                    }.frame(maxWidth: 220)
                    Picker("Minimum", selection: $minimumMB) {
                        Text("Any size").tag(0); Text("10 MB").tag(10)
                        Text("100 MB").tag(100); Text("1 GB").tag(1000)
                    }.fixedSize()
                    Toggle("Summary", isOn: $showSummary).toggleStyle(.switch)
                }
                let visible = ReclaimFilter(query: query, category: category, minimumMB: minimumMB).apply(to: files)
                Text(ReclaimMeasurement.matchSummary(visible)).foregroundStyle(.secondary)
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
                                Text("Unknown").foregroundStyle(.secondary)
                            }
                            if file.isSparse == true { Text("Sparse file").font(.caption).foregroundStyle(.secondary) }
                            if file.mayShareFileContent == true { Text("May share blocks").font(.caption).foregroundStyle(.secondary) }
                        }
                    }
                    TableColumn("Location") { file in Text(file.url.deletingLastPathComponent().path).lineLimit(1) }
                }
                HStack {
                    Button("Reveal in Finder") { if let selected { UtilityPicker.reveal(selected) } }.disabled(!ReclaimMeasurement.canReveal(selected, in: visible))
                    Button("Export filtered list…") {
                        guard let url = UtilityPicker.destination("Reclaim.csv", type: .commaSeparatedText) else { return }
                        do { try ReclaimMeasurement.exportList(visible, to: url) }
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
