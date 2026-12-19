import SwiftUI
import AppKit
import FoundryCore
import FoundryUI

@main struct PhotoTidyApp: App {
    @State private var bench: Bench = .exact
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene { WindowGroup { TabView(selection: $bench) {
            DuplicateDesk().tabItem { Label("Exact duplicates", systemImage: "doc.on.doc") }.tag(Bench.exact)
            SimilarDesk().tabItem { Label("Similar photos", systemImage: "photo.on.rectangle") }.tag(Bench.similar)
        }.frame(minWidth: 720, minHeight: 480).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "photo.on.rectangle.angled", red: 0.415, green: 0.402, blue: 0.75)) }
        .defaultSize(width: 960, height: 640)
        .commands {
            CommandMenu("Review") {
                Button { bench = .exact } label: { Text(Bench.exact.title) }
                    .keyboardShortcut(KeyEquivalent(Character(String(Bench.exact.shortcutNumber))), modifiers: .command)
                Button { bench = .similar } label: { Text(Bench.similar.title) }
                    .keyboardShortcut(KeyEquivalent(Character(String(Bench.similar.shortcutNumber))), modifiers: .command)
            }
        }
        Settings {
            TelemetrySettingsPane()
        }
    }
}
struct DuplicateDesk: View {
    @State private var job = UtilityJob<[DuplicateGroup]>()
    @State private var selection: String?
    @State private var folderName = ""
    @State private var scannedFolder: URL?
    @State private var cleanupJob = UtilityJob<PhotoTidyTrashResult>()
    @State private var pendingCleanup: PhotoTidyCleanupCandidate?
    @State private var removed: Set<URL> = []
    @State private var copyDates: [URL: CopyDates] = [:]
    @State private var dropMessage: String?
    @State private var hovering = false
    private var scanBusy: Bool { job.busy || cleanupJob.busy || pendingCleanup != nil }
    /// Scan groups with files already moved to Trash removed. Nil until a scan completes.
    private var groups: [PrunedGroup<ScannedFile>]? {
        job.result.map { result in
            GroupPruning.remaining(result.map { (id: $0.id, files: $0.files) }, url: { $0.url }, removing: removed)
        }
    }
    /// Redundant bytes in a group: every copy after the first one.
    private static func redundantBytes(_ group: PrunedGroup<ScannedFile>) -> Int64 {
        (group.files.first?.bytes ?? 0) * Int64(max(0, group.files.count - 1))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle(String(localized: "Duplicate photo review"), subtitle: folderName.isEmpty ? String(localized: "Choose a folder of images") : folderName)
                Spacer()
                Button("Rescan", systemImage: "arrow.clockwise") {
                    guard let target = RescanTarget.target(lastFolder: scannedFolder, busy: scanBusy) else { return }
                    startScan(target.folder)
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(RescanTarget.target(lastFolder: scannedFolder, busy: scanBusy) == nil)
                .help("Scan the same folder again")
                Button("Scan folder", systemImage: "folder") {
                    guard let root = UtilityPicker.folder() else { return }
                    startScan(root)
                }.buttonStyle(.borderedProminent).keyboardShortcut("o", modifiers: .command)
                    .disabled(scanBusy)
            }
            ProductNotice(String(localized: "Exact duplicates are candidates, not deletion advice. Choose one file and confirm before moving it to Finder Trash. PhotoTidy checks that its bytes still match the scan."))
            if let groups {
                if groups.isEmpty {
                    WorkspaceEmptyState(String(localized: "No exact duplicates found"), systemImage: "checkmark.seal", detail: String(localized: "Within the scanned scope only."))
                } else {
                    HSplitView {
                        List(groups, selection: $selection) { group in
                            VStack(alignment: .leading) {
                                Text("\(group.files.count) matching files").font(.headline)
                                Text(DuplicateDesk.redundantBytes(group), format: .byteCount(style: .file)).foregroundStyle(.foundrySecondary)
                            }
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(AccessibilityText.group(fileCount: group.files.count, redundantBytes: DuplicateDesk.redundantBytes(group)))
                            .tag(group.id)
                        }.frame(minWidth: 230)
                        if let group = groups.first(where: { $0.id == selection }) {
                            VStack(alignment: .leading) {
                                let oldestURL = oldestCopy(in: group)
                                Text("Identical file bytes at scan time").font(.headline)
                                List(group.files) { file in
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(file.url.lastPathComponent).fontWeight(.medium)
                                        Text(file.url.path).font(.caption).foregroundStyle(.foundrySecondary).textSelection(.enabled)
                                        CopyDateLine(dates: copyDates[file.url], isOldest: file.url == oldestURL)
                                        HStack {
                                            Button("Reveal in Finder") { UtilityPicker.reveal(file.url) }
                                            Spacer(minLength: 8)
                                            Button("Move to Trash…", systemImage: "trash") {
                                                guard let scannedFolder else { return }
                                                pendingCleanup = PhotoTidyCleanupCandidate(
                                                    file: file,
                                                    groupID: group.id,
                                                    groupFiles: group.files,
                                                    accessRoot: scannedFolder
                                                )
                                            }
                                            .buttonStyle(.borderless)
                                            .disabled(job.busy || cleanupJob.busy)
                                            .accessibilityLabel("Move \(file.url.lastPathComponent) to Finder Trash")
                                            .accessibilityHint("Requires confirmation and a fresh check that another exact copy remains.")
                                        }
                                    }.padding(.vertical, 4)
                                }
                            }.padding(12).frame(minWidth: 300)
                        } else { WorkspaceEmptyState(String(localized: "Select a match group"), systemImage: "photo.on.rectangle.angled") }
                    }
                    Text(ScanSummary.exact(groups: groups.count, redundantBytes: groups.reduce(Int64(0)) { $0 + DuplicateDesk.redundantBytes($1) }))
                        .font(.callout).foregroundStyle(.foundrySecondary)
                }
            } else { WorkspaceEmptyState(String(localized: "Your images stay yours"), systemImage: "photo.on.rectangle.angled", detail: String(localized: "Select a folder. Review matches before making any changes in Finder.")) }
            if let result = cleanupJob.result {
                Text("\(result.fileName) moved to Finder Trash. Restore it there before emptying the Trash.")
                    .font(.callout).foregroundStyle(.foundrySecondary)
            }
            if let dropMessage {
                Text(dropMessage).font(.callout).foregroundStyle(.foundrySecondary)
            }
            UtilityJobStatus(job)
            if cleanupJob.busy || !cleanupJob.status.isEmpty || cleanupJob.error != nil {
                UtilityJobStatus(cleanupJob)
            }
        }.foundryWorkspace()
            .dropDestination(for: URL.self) { urls, _ in
                guard !scanBusy else { return false }
                switch FolderDrop.liveRoute(urls) {
                case .folder(let root):
                    startScan(root)
                    return true
                case .refused(let message):
                    dropMessage = message
                    return false
                }
            } isTargeted: { hovering = $0 && !scanBusy }
            .overlay { if hovering { FolderDropHint() } }
            .confirmationDialog(
                "Move \(pendingCleanup?.file.url.lastPathComponent ?? "this file") to Finder Trash?",
                isPresented: Binding(
                    get: { pendingCleanup != nil },
                    set: { if !$0 { pendingCleanup = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Move to Trash", role: .destructive) { startTrash() }
                Button("Cancel", role: .cancel) { pendingCleanup = nil }
            } message: {
                Text("Only this chosen file will move, and only while another unchanged exact copy remains in the selected folder. It goes to Finder Trash, not permanent deletion.")
            }
            .onChange(of: cleanupJob.result?.url) { _, _ in
                guard let trashed = cleanupJob.result else { return }
                removed.insert(trashed.url)
                if let current = selection, groups?.contains(where: { $0.id == current }) != true {
                    selection = nil
                }
            }
            .task(id: "\(selection ?? "")|\(removed.count)") { await loadCopyDates() }
            .onDisappear {
                pendingCleanup = nil
                job.cancel()
                cleanupJob.cancel()
            }
    }

    private func startScan(_ root: URL) {
        dropMessage = nil
        folderName = root.lastPathComponent; scannedFolder = root; selection = nil; pendingCleanup = nil; removed = []
        cleanupJob.reset()
        job.run(String(localized: "Comparing image sizes and SHA-256 hashes…")) { try UtilityFiles.exactImageDuplicates(in: root) }
    }

    /// Reads creation and modification dates for the selected group off the main thread. Keyed by file URL.
    private func loadCopyDates() async {
        copyDates = [:]
        guard let group = groups?.first(where: { $0.id == selection }) else { return }
        let urls = group.files.map(\.url)
        let folder = scannedFolder
        let loaded = await Task.detached { () -> [URL: CopyDates] in
            CopyFacts.dates(of: urls, accessRoot: folder)
        }.value
        guard !Task.isCancelled else { return }
        copyDates = loaded
    }

    /// Earliest copy in one group, computed once per group rather than per row.
    private func oldestCopy(in group: PrunedGroup<ScannedFile>) -> URL? {
        let urls = Set(group.files.map(\.url))
        return CopyFacts.oldest(copyDates.filter { urls.contains($0.key) })
    }

    private func startTrash() {
        guard let candidate = pendingCleanup else { return }
        pendingCleanup = nil
        cleanupJob.run(String(localized: "Rechecking the chosen image before moving it to Trash…"), publishesExternalChanges: true) {
            guard let result = try PhotoTidyCleanup.moveToTrash(
                candidate.file,
                groupID: candidate.groupID,
                groupFiles: candidate.groupFiles,
                accessRoot: candidate.accessRoot,
                confirmed: true,
                mover: SystemPhotoTidyTrashMover()
            ) else {
                throw PhotoTidyCleanupError.couldNotVerify
            }
            return result
        }
    }
}

struct SimilarDesk: View {
    @State private var job = UtilityJob<VisualScan>()
    @State private var selected: String?
    @State private var threshold = 6
    @State private var lastFolder: URL?
    @State private var dropMessage: String?
    @State private var hovering = false
    @State private var sizes: [URL: PixelSize] = [:]
    private static let sensitivityHint = String(localized: "Strict shows only very close fingerprints. Broad also shows looser matches, with more false matches.")
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle(String(localized: "Compare similar photos"))
                Spacer()
                Picker("Sensitivity", selection: $threshold) {
                    Text("Strict").tag(3); Text("Normal").tag(6); Text("Broad").tag(10)
                }.fixedSize().disabled(job.busy).onChange(of: threshold) { _, _ in job.reset(); selected = nil }
                    .help(Self.sensitivityHint)
                    .accessibilityHint(Self.sensitivityHint)
                Button("Rescan", systemImage: "arrow.clockwise") {
                    guard let target = RescanTarget.target(lastFolder: lastFolder, busy: job.busy) else { return }
                    startScan(target.folder)
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(RescanTarget.target(lastFolder: lastFolder, busy: job.busy) == nil)
                .help("Scan the same folder again")
                Button("Scan images", systemImage: "folder") {
                    guard let folder = UtilityPicker.folder() else { return }
                    startScan(folder)
                }.buttonStyle(.borderedProminent).keyboardShortcut("o", modifiers: .command).disabled(job.busy)
            }
            ProductNotice(String(localized: "Visual similarity is a heuristic, not proof of duplicates. Different images can match. Review both photos; nothing is deleted."))
            if let scan = job.result {
                Text(ScanSummary.similar(examined: scan.examined, skipped: scan.skipped, pairs: scan.pairs.count, truncated: scan.truncated))
                    .foregroundStyle(.foundrySecondary)
                HSplitView {
                    List(scan.pairs, selection: $selected) { pair in
                        let band = Closeness.band(forDistance: pair.distance)
                        VStack(alignment: .leading) {
                            Text(pair.first.file.url.lastPathComponent).lineLimit(1)
                            Text(pair.second.file.url.lastPathComponent).lineLimit(1).foregroundStyle(.foundrySecondary)
                            Label {
                                Text(String(localized: "\(band.label) · distance \(pair.distance)"))
                            } icon: {
                                Image(systemName: band.symbolName)
                            }
                            .font(.caption).foregroundStyle(.foundrySecondary)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(AccessibilityText.pair(
                            first: pair.first.file.url.lastPathComponent,
                            second: pair.second.file.url.lastPathComponent,
                            distance: pair.distance
                        ))
                        .tag(pair.id)
                    }.frame(minWidth: 230)
                    if let pair = scan.pairs.first(where: { $0.id == selected }) {
                        VStack(alignment: .leading, spacing: 12) {
                            PairBar(ids: scan.pairs.map(\.id), selected: $selected) {
                                NSWorkspace.shared.activateFileViewerSelecting([pair.first.file.url, pair.second.file.url])
                            }
                            sizeSummary(pair)
                            HStack(alignment: .top, spacing: 16) {
                                photo(pair.first); photo(pair.second)
                            }
                        }.padding().frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else { WorkspaceEmptyState(String(localized: "Select a pair"), systemImage: "photo.on.rectangle") }
                }
            } else { WorkspaceEmptyState(String(localized: "Find visual lookalikes"), systemImage: "photo.on.rectangle.angled", detail: String(localized: "Select a folder with up to 1,000 still images.")) }
            if let dropMessage {
                Text(dropMessage).font(.callout).foregroundStyle(.foundrySecondary)
            }
            UtilityJobStatus(job)
        }.foundryWorkspace().onDisappear { job.cancel() }
            .task(id: selected) { await loadSizes() }
            .dropDestination(for: URL.self) { urls, _ in
                guard !job.busy else { return false }
                switch FolderDrop.liveRoute(urls) {
                case .folder(let folder):
                    startScan(folder)
                    return true
                case .refused(let message):
                    dropMessage = message
                    return false
                }
            } isTargeted: { hovering = $0 && !job.busy }
            .overlay { if hovering { FolderDropHint() } }
    }

    private func startScan(_ folder: URL) {
        dropMessage = nil
        lastFolder = folder
        selected = nil
        let limit = threshold
        job.run(String(localized: "Comparing bounded visual fingerprints…")) { try PhotoSimilarity.scan(folder, threshold: limit) }
    }

    /// Reads pixel sizes for the selected pair off the main thread. Results are keyed by file URL.
    private func loadSizes() async {
        sizes = [:]
        guard let pair = job.result?.pairs.first(where: { $0.id == selected }) else { return }
        let urls = [pair.first.file.url, pair.second.file.url]
        let folder = lastFolder
        let loaded = await Task.detached { () -> [URL: PixelSize] in
            var result: [URL: PixelSize] = [:]
            for url in urls {
                let size: PixelSize?
                if let folder {
                    size = LocalFiles.withAccess(to: folder) { _ in PairFacts.pixelSize(of: url) }
                } else {
                    size = PairFacts.pixelSize(of: url)
                }
                if let size { result[url] = size }
            }
            return result
        }.value
        guard !Task.isCancelled else { return }
        sizes = loaded
    }

    @ViewBuilder private func sizeSummary(_ pair: VisualPair) -> some View {
        switch PairFacts.compare(sizes[pair.first.file.url], sizes[pair.second.file.url]) {
        case .same: Label("Same pixel size", systemImage: "equal.square").foregroundStyle(.foundrySecondary)
        case .different: Label("Different pixel sizes", systemImage: "notequal.square").foregroundStyle(.foundrySecondary)
        case .unknown: EmptyView()
        }
    }

    private func photo(_ photo: VisualPhoto) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let image = NSImage(data: photo.thumbnail) {
                Image(nsImage: image).resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: 240)
                    .accessibilityLabel(AccessibilityText.thumbnail(
                        name: photo.file.url.lastPathComponent,
                        size: sizes[photo.file.url]
                    ))
            }
            Text(photo.file.url.lastPathComponent).lineLimit(2).textSelection(.enabled)
            if let size = sizes[photo.file.url] {
                Text("\(size.width) × \(size.height) px").foregroundStyle(.foundrySecondary)
            }
            Text(photo.file.bytes, format: .byteCount(style: .file)).foregroundStyle(.foundrySecondary)
            Button("Reveal in Finder") { UtilityPicker.reveal(photo.file.url) }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Position in the list, previous and next pair buttons, and Reveal Both. Icon-only buttons keep their text labels for VoiceOver.
struct PairBar: View {
    let ids: [String]
    @Binding var selected: String?
    let revealBoth: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            if let position = PairStepper.position(ids: ids, current: selected) {
                Text("Pair \(position) of \(ids.count)").font(.callout).foregroundStyle(.foundrySecondary)
            }
            Spacer()
            Button("Previous Pair", systemImage: "chevron.left") { previous() }
                .labelStyle(.iconOnly).help("Previous Pair").keyboardShortcut("[", modifiers: .command)
                .disabled(!PairStepper.canStep(ids: ids, current: selected, forward: false))
            Button("Next Pair", systemImage: "chevron.right") { next() }
                .labelStyle(.iconOnly).help("Next Pair").keyboardShortcut("]", modifiers: .command)
                .disabled(!PairStepper.canStep(ids: ids, current: selected, forward: true))
            Button("Reveal Both in Finder", systemImage: "folder") { revealBoth() }
                .keyboardShortcut("r", modifiers: [.command, .shift])
        }
    }

    func previous() {
        selected = PairStepper.step(ids: ids, current: selected, forward: false)
    }

    func next() {
        selected = PairStepper.step(ids: ids, current: selected, forward: true)
    }
}

/// Caption and "Oldest copy" marker for one duplicate row. Missing dates show no caption.
struct CopyDateLine: View {
    let dates: CopyDates?
    let isOldest: Bool

    var body: some View {
        HStack(spacing: 8) {
            if let caption = CopyFacts.caption(dates ?? CopyDates(created: nil, modified: nil)) {
                Text(caption).font(.caption).foregroundStyle(.foundrySecondary)
            }
            if isOldest {
                Label("Oldest copy", systemImage: "clock")
                    .font(.caption).foregroundStyle(.foundrySecondary)
                    .help("Earliest creation date in this group. A date fact, not a recommendation.")
            }
        }
    }
}

/// Drop target feedback: a dashed outline with a centred hint. Never intercepts the drop itself.
struct FolderDropHint: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(Color(nsColor: .separatorColor), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            .overlay {
                Label("Drop a folder to scan", systemImage: "folder.badge.plus")
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(6)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
