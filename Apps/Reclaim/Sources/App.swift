import SwiftUI
import AppKit
import QuickLook
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

@main struct ReclaimApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("Reclaim for Mac") {
            StorageDesk()
                .frame(minWidth: 700, minHeight: 460)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "chart.pie", red: 0.62, green: 0.391, blue: 0.059))
        }
        .defaultSize(width: 940, height: 680)
        .commands { CommandMenu("Reclaim") { ReclaimMenu() } }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

struct StorageDesk: View {
    private static let allTypes = "All types"

    @State private var job = UtilityJob<[ReclaimFileMeasurement]>()
    @State private var query = ""
    @State private var selected: URL?
    @State private var lastFolder: URL?
    @State private var folderName = ""
    @State private var category = "All types"
    @State private var minimumMB = 0
    @State private var selectedFolder: ReclaimFolderShare?
    @State private var untouchedMonths = 0
    @State private var sortOrder = [ReclaimSortComparator(key: .logical, order: .reverse)]
    @State private var previewURL: URL?
    @State private var showSummary = true
    @State private var dropMessage: String?
    @State private var hovering = false

    private var filtersActive: Bool {
        !query.isEmpty || category != Self.allTypes || minimumMB != 0
            || selectedFolder != nil || untouchedMonths != 0
    }

    private var sortKey: ReclaimSortKey { sortOrder.first?.key ?? .logical }

    private var sortAscending: Bool { sortOrder.first.map { $0.order == .forward } ?? false }

    /// Filtered rows in the order the table shows them. Selection is never reset by sorting.
    private var visibleFiles: [ReclaimFileMeasurement] {
        guard let files = job.result else { return [] }
        let filtered = ReclaimMeasurement.filtered(
            files,
            nameQuery: query,
            typeCategory: category == Self.allTypes ? nil : category,
            minimumLogicalBytes: Int64(minimumMB) * 1_000_000,
            folderKey: selectedFolder?.key,
            root: lastFolder,
            untouchedSince: ReclaimMeasurement.cutoff(monthsAgo: untouchedMonths, now: Date(), calendar: .current))
        return ReclaimSort.sorted(filtered, by: sortKey, ascending: sortAscending)
    }

    private var commandState: ReclaimCommandState {
        let visible = visibleFiles
        return ReclaimCommandState.make(
            busy: job.busy,
            hasFolder: lastFolder != nil,
            hasResult: job.result != nil,
            visibleCount: visible.count,
            selectedVisible: selected.map { url in visible.contains { $0.url == url } } ?? false,
            filtersActive: filtersActive)
    }

    private var actions: ReclaimActions {
        ReclaimActions(
            state: commandState,
            scan: { scanFolder() },
            rescan: { if let lastFolder { startScan(lastFolder) } },
            cancel: { job.cancel() },
            reveal: { revealSelected() },
            export: { exportVisible() },
            clearFilters: { clearFilters() },
            quickLook: { previewSelected() },
            copyPath: { copySelectedPath() })
    }

    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle(
                    String(localized: "Where is the space going?"),
                    subtitle: folderName.isEmpty ? String(localized: "Choose a folder") : folderName)
                Spacer()
                Button("Rescan", systemImage: "arrow.clockwise") {
                    if let lastFolder { startScan(lastFolder) }
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(!commandState.canRescan)
                .help("Scan the same folder again")
                Button("Scan folder", systemImage: "folder") { scanFolder() }
                    .keyboardShortcut("o", modifiers: .command)
                    .buttonStyle(.borderedProminent)
                    .disabled(!commandState.canScan)
            }
            ProductNotice(String(localized: "Scans up to 20,000 enumerated items. Hidden items, package interiors, and symbolic links are skipped. Any unreadable item or an oversized scope stops the scan without a partial total. Shows logical size and file-system-reported allocated blocks when available. APFS clones may share blocks, so totals can overlap; they are not a space-freed estimate. Nothing is deleted."))
            if let dropMessage {
                Label(dropMessage, systemImage: "exclamationmark.circle")
                    .font(.callout)
                    .foregroundStyle(.foundrySecondary)
            }
            if let files = job.result {
                let summary = ReclaimSummary.typeRanks(files)
                let folders = lastFolder.map { ReclaimFolders.ranks(files, root: $0) } ?? []
                let knownAllocated = files.filter { $0.allocatedBytes != nil }.count
                let reportedAllocatedTotal = ReclaimMeasurement.reportedAllocatedTotal(files)
                Text(ReclaimSummary.logicalTotal(files), format: .byteCount(style: .file)).font(.system(size: 36, weight: .semibold)).monospacedDigit()
                Text(ReclaimText.scopeSummary(fileCount: files.count)).foregroundStyle(.foundrySecondary)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Reported allocated")
                    if let reportedAllocatedTotal {
                        Text(reportedAllocatedTotal, format: .byteCount(style: .file)).monospacedDigit()
                    } else if knownAllocated < files.count {
                        Text("Unknown for some files").foregroundStyle(.foundrySecondary)
                    } else {
                        Text("Total exceeds supported range").foregroundStyle(.foundrySecondary)
                    }
                    Text(ReclaimText.knownAllocation(known: knownAllocated, total: files.count)).foregroundStyle(.foundrySecondary)
                }
                if files.contains(where: { $0.mayShareFileContent == true }) {
                    Text("Some files may share APFS blocks; summing per-file allocation can overstate unique storage.")
                        .font(.caption).foregroundStyle(.foundrySecondary)
                }
                if showSummary {
                    Text("Largest types · logical bytes").font(.caption).foregroundStyle(.foundrySecondary)
                    HStack(alignment: .top, spacing: 16) {
                        ForEach(Array(summary.prefix(4))) { item in
                            let title = ReclaimSummary.displayCategory(item.name)
                            VStack(alignment: .leading, spacing: 4) {
                                Button(title) { category = item.name }.buttonStyle(.link)
                                    .accessibilityLabel(ReclaimText.typeSummary(name: title, bytes: item.bytes))
                                Text(item.bytes, format: .byteCount(style: .file)).monospacedDigit()
                                ProgressView(value: ReclaimSummary.barFraction(item, in: summary), total: 1)
                                    .accessibilityHidden(true)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    Text("Largest folders · logical bytes").font(.caption).foregroundStyle(.foundrySecondary)
                    HStack(alignment: .top, spacing: 16) {
                        ForEach(Array(folders.prefix(4))) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Button(item.name) { selectedFolder = item }.buttonStyle(.link)
                                    .accessibilityLabel(ReclaimText.typeSummary(name: item.name, bytes: item.bytes))
                                Text(item.bytes, format: .byteCount(style: .file)).monospacedDigit()
                                ProgressView(value: ReclaimFolders.barFraction(item, in: folders), total: 1)
                                    .accessibilityHidden(true)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                HStack {
                    TextField("Filter filenames", text: $query)
                        .accessibilityLabel(String(localized: "Filter filenames"))
                    Picker("Type", selection: $category) {
                        Text("All types").tag(Self.allTypes)
                        ForEach(summary.map(\.name), id: \.self) { name in
                            Text(ReclaimSummary.displayCategory(name)).tag(name)
                        }
                    }.frame(maxWidth: 220)
                    Picker("Minimum", selection: $minimumMB) {
                        Text("Any size").tag(0); Text("10 MB").tag(10)
                        Text("100 MB").tag(100); Text("1 GB").tag(1000)
                    }.fixedSize()
                    Toggle("Summary", isOn: $showSummary).toggleStyle(.switch)
                }
                .disabled(job.busy)
                HStack(spacing: 12) {
                    Picker("Untouched for", selection: $untouchedMonths) {
                        Text("Any time").tag(0)
                        Text("6 months").tag(6)
                        Text("1 year").tag(12)
                        Text("2 years").tag(24)
                    }.fixedSize()
                    if let selectedFolder {
                        Button {
                            self.selectedFolder = nil
                        } label: {
                            Label(ReclaimText.folderFilter(selectedFolder.name), systemImage: "xmark.circle.fill")
                        }
                        .buttonStyle(.bordered)
                        .accessibilityLabel(ReclaimText.removeFolderFilter(selectedFolder.name))
                    }
                    Spacer()
                }
                .disabled(job.busy)
                if untouchedMonths != 0 {
                    Text("Files without a modification date are hidden by this filter.")
                        .font(.caption).foregroundStyle(.foundrySecondary)
                }
                let visible = visibleFiles
                Text(ReclaimText.matches(count: visible.count, logicalBytes: ReclaimSummary.logicalTotal(visible)))
                    .foregroundStyle(.foundrySecondary)
                Table(visible, selection: $selected, sortOrder: $sortOrder) {
                    TableColumn("File", sortUsing: ReclaimSortComparator(key: .name, order: .forward)) { file in
                        Text(file.url.lastPathComponent)
                            .accessibilityLabel(ReclaimText.rowLabel(for: file))
                    }
                    TableColumn("Logical size", sortUsing: ReclaimSortComparator(key: .logical, order: .forward)) { file in
                        HStack {
                            ProgressView(value: Double(file.logicalBytes), total: Double(max(1, files.first?.logicalBytes ?? 1))).tint(.accentColor)
                            Text(file.logicalBytes, format: .byteCount(style: .file)).monospacedDigit()
                        }
                    }
                    TableColumn("Reported allocated", sortUsing: ReclaimSortComparator(key: .allocated, order: .forward)) { file in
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
                    TableColumn("Last modified", sortUsing: ReclaimSortComparator(key: .modified, order: .forward)) { file in
                        Text(ReclaimText.modifiedDate(file.modified)).monospacedDigit()
                    }
                    TableColumn("Location", sortUsing: ReclaimSortComparator(key: .location, order: .forward)) { file in
                        Text(file.url.deletingLastPathComponent().path).lineLimit(1)
                    }
                }
                .frame(minHeight: 240)
                .onKeyPress(.space) {
                    guard commandState.canQuickLook else { return .ignored }
                    previewSelected()
                    return .handled
                }
                .contextMenu(forSelectionType: URL.self) { urls in
                    if let url = urls.first {
                        Button("Quick Look") { previewFile(url) }
                        Button("Reveal in Finder") { revealFile(url) }
                        Button("Copy Path") { copyPath(url) }
                    }
                }
                HStack {
                    Button("Reveal in Finder") { revealSelected() }
                        .disabled(!commandState.canReveal)
                    Button("Export filtered list…") { exportVisible() }
                        .disabled(!commandState.canExport)
                        .help("CSV includes full absolute paths and reported allocation values. APFS clones can share blocks; this is not recoverable-space data.")
                    if let selected { Text(selected.path).font(.caption).lineLimit(1).truncationMode(.middle).textSelection(.enabled) }
                }
            } else {
                WorkspaceEmptyState(
                    String(localized: "Inspect storage safely"),
                    systemImage: "internaldrive",
                    detail: String(localized: "Select a folder to rank its files by size."))
            }
            UtilityJobStatus(job)
        }
        .foundryWorkspace()
        }
        .dropDestination(for: URL.self) { urls, _ in acceptDrop(urls) } isTargeted: { hovering = $0 && !job.busy }
        .overlay { if hovering { dropOutline } }
        .quickLookPreview($previewURL)
        .focusedSceneValue(\.reclaimActions, actions)
        .onAppear { loadDemoIfRequested() }
        .onDisappear { job.cancel() }
    }

    /// `FOUNDRY_DEMO_INPUT=<folder>` scans a synthetic folder at launch for snapshots and store screenshots (Debug only).
    private func loadDemoIfRequested() {
        #if DEBUG
        guard let path = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_INPUT"] else { return }
        startScan(URL(fileURLWithPath: path, isDirectory: true))
        #endif
    }

    private var dropOutline: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            .allowsHitTesting(false)
    }

    private func acceptDrop(_ urls: [URL]) -> Bool {
        guard !job.busy else { return false }
        switch ReclaimFolderDrop.liveRoute(urls) {
        case .folder(let root):
            startScan(root)
            return true
        case .refused(let message):
            dropMessage = message
            return false
        }
    }

    private func scanFolder() {
        guard commandState.canScan, let root = UtilityPicker.folder() else { return }
        startScan(root)
    }

    private func startScan(_ root: URL) {
        lastFolder = root
        selected = nil
        query = ""
        category = Self.allTypes
        minimumMB = 0
        selectedFolder = nil
        untouchedMonths = 0
        previewURL = nil
        dropMessage = nil
        folderName = root.lastPathComponent
        job.error = nil
        job.run(String(localized: "Measuring logical and allocated file sizes…")) {
            try ReclaimMeasurement.scan(root).sorted {
                $0.logicalBytes == $1.logicalBytes ? $0.url.path < $1.url.path : $0.logicalBytes > $1.logicalBytes
            }
        }
    }

    private func clearFilters() {
        query = ""
        category = Self.allTypes
        minimumMB = 0
        selectedFolder = nil
        untouchedMonths = 0
    }

    /// Only files in the current visible list can be acted on, so a stale selection never reaches Finder.
    private func isVisible(_ url: URL) -> Bool {
        visibleFiles.contains { $0.url == url }
    }

    private func revealSelected() {
        guard let selected else { return }
        revealFile(selected)
    }

    private func revealFile(_ url: URL) {
        guard isVisible(url) else { return }
        UtilityPicker.reveal(url)
    }

    private func previewSelected() {
        guard let selected else { return }
        previewFile(selected)
    }

    private func previewFile(_ url: URL) {
        guard isVisible(url) else { return }
        previewURL = url
    }

    private func copySelectedPath() {
        guard let selected else { return }
        copyPath(selected)
    }

    private func copyPath(_ url: URL) {
        guard isVisible(url) else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(url.path, forType: .string)
    }

    private func exportVisible() {
        let visible = visibleFiles
        guard !job.busy, !visible.isEmpty,
              let url = UtilityPicker.destination("Reclaim.csv", type: .commaSeparatedText) else { return }
        do { try LocalFiles.exportNew(ReclaimMeasurement.allocationCSV(visible), to: url) }
        catch { job.error = error.localizedDescription }
    }
}
