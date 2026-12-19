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

/// What reading the saved ZIP back from disk found. A mismatch is reported, never repaired.
enum SavedCheck: Equatable {
    case matched(entries: Int)
    case failed(String)

    var isMatch: Bool {
        if case .matched = self { return true }
        return false
    }

    /// The status symbol beside the words; the outcome is always also stated in text.
    var symbolName: String { isMatch ? "checkmark.circle" : "exclamationmark.triangle.fill" }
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

    /// Reads a saved ZIP back from disk. The bytes must equal what was written, and every entry's
    /// CRC must verify. Returns the entry count. Read-only: the file is never changed.
    static func readBack(_ url: URL, expected: Data) throws -> Int {
        let bytes = try BatchFiles.readBounded(url, maximum: inspectionLimit)
        guard bytes == expected else {
            throw UtilityError.invalid(String(localized: "The saved file doesn't match the archive that was built."))
        }
        return try StoredZIP.flatPayloads(in: bytes).count
    }
}

/// Selection, job and save state behind ArchiveDesk. The view and the File menu both call the same
/// intent methods; the picker seams let tests answer the panels without showing them.
@MainActor @Observable final class ArchiveDeskModel {
    let job = UtilityJob<ArchiveResult>()
    let extraction = UtilityJob<URL>()
    private(set) var selected: [URL] = []
    /// What Create will do with the list right now: problems per row and the first blocking reason.
    private(set) var plan = ArchivePlan(files: [])
    private(set) var saved: URL?
    /// The read-back result for `saved`, or nil until a save succeeds.
    private(set) var savedCheck: SavedCheck?
    /// One line of guidance after a drop, for example a refused folder.
    private(set) var notice: String?
    /// Rows highlighted in the file list.
    var rowSelection: Set<URL> = []
    /// The file Quick Look is showing, or nil while the preview is closed. Bound to `quickLookPreview`.
    var previewURL: URL?
    /// Shows files selected in Finder. A seam so tests can record the call instead of opening Finder.
    var reveal: @MainActor ([URL]) -> Void = { NSWorkspace.shared.activateFileViewerSelecting($0) }

    var pickFiles: @MainActor () -> [URL] = { UtilityPicker.files(multiple: true) }
    var pickZIP: @MainActor () -> URL? = { UtilityPicker.files([.zip]).first }
    var pickFolder: @MainActor () -> URL? = { UtilityPicker.folder() }
    /// Receives the suggested file name for the Save panel.
    var pickDestination: @MainActor (String) -> URL? = { UtilityPicker.destination($0, type: .zip) }

    /// Both archive jobs block the Add/Create/Inspect controls.
    var controlsDisabled: Bool { job.busy || extraction.busy }

    var canAdd: Bool { !controlsDisabled }
    var canInspect: Bool { !controlsDisabled }
    var canCreate: Bool { !controlsDisabled && plan.isReady }
    var canSave: Bool { !controlsDisabled && job.result?.data != nil }
    var canExtract: Bool { !controlsDisabled && job.result != nil }
    var canRemove: Bool { !controlsDisabled && !rowSelection.isEmpty }
    var canClear: Bool { !controlsDisabled && !selected.isEmpty }
    /// Quick Look and Show in Finder act on highlighted rows of the list, never on a manifest.
    var canPreview: Bool { !controlsDisabled && !rowSelection.isEmpty && job.result == nil }
    var canReveal: Bool { !controlsDisabled && !rowSelection.isEmpty && job.result == nil }

    /// What the Create button says on hover and to VoiceOver: why it is blocked, or what it will make.
    var createHelp: String {
        if controlsDisabled { return String(localized: "Wait for the current job to finish.") }
        if let reason = plan.blockingReason { return reason }
        if plan.rows.count == 1 { return String(localized: "Create a ZIP from the file in the list.") }
        return String(localized: "Create a ZIP from the \(plan.rows.count) files in the list.")
    }

    /// Appends files not already listed. An empty pick, or only repeats, keeps the selection and result.
    func addFiles(_ files: [URL]) {
        var known = Set(selected.map(\.standardizedFileURL))
        let fresh = files.filter { known.insert($0.standardizedFileURL).inserted }
        guard !fresh.isEmpty else { return }
        setSelection(selected + fresh)
        resetOutcomes()
    }

    /// Takes the highlighted rows off the list. The files on disk are not touched.
    func removeSelectedRows() {
        guard canRemove else { return }
        let remaining = selected.filter { !rowSelection.contains($0) }
        rowSelection = []
        previewURL = nil
        guard remaining.count != selected.count else { return }
        setSelection(remaining)
        resetOutcomes()
    }

    func clearList() {
        guard !controlsDisabled else { return }
        rowSelection = []
        previewURL = nil
        setSelection([])
        resetOutcomes()
    }

    /// Opens Quick Look on the first highlighted row in list order; a second call closes it.
    func togglePreview() {
        guard canPreview else { return }
        if previewURL != nil {
            previewURL = nil
            return
        }
        previewURL = selected.first { rowSelection.contains($0) }
    }

    /// Context-menu entry points: the clicked rows become the highlight, then the same intent runs.
    func quickLook(_ rows: Set<URL>) { rowSelection = rows; previewURL = nil; togglePreview() }
    func showInFinder(_ rows: Set<URL>) { rowSelection = rows; revealSelectedRows() }
    func removeRows(_ rows: Set<URL>) { rowSelection = rows; removeSelectedRows() }

    /// Space in the list toggles Quick Look. Returns false when the key should go elsewhere.
    func pressSpace() -> Bool {
        guard canPreview else { return false }
        togglePreview()
        return true
    }

    /// Hands the highlighted rows to Finder, in list order.
    func revealSelectedRows() {
        guard canReveal else { return }
        reveal(selected.filter { rowSelection.contains($0) })
    }

    /// One ZIP inspects it; anything else is added, and refused items are named in the notice.
    func handleDrop(_ urls: [URL]) {
        guard !controlsDisabled else { return }
        switch DropRoute.route(urls) {
        case .inspect(let url):
            inspectZIP(url)
            notice = String(localized: "Inspecting \(url.lastPathComponent). To put a ZIP inside a new archive, use Add files.")
        case .add(let files, let refused):
            addFiles(files)
            if refused.isEmpty {
                notice = nil
            } else {
                let names = refused.joined(separator: ", ")
                notice = String(localized: "Not added: \(names). Folders and links can't go in a ZIP.")
            }
        case .nothing:
            break
        }
    }

    /// Canonical Save-panel text for a read-back result. Names only the checks the code performs.
    static func savedCheckText(_ check: SavedCheck) -> String {
        switch check {
        case .matched(let entries) where entries == 1:
            return String(localized: "Saved and read back: 1 entry, checksums match")
        case .matched(let entries):
            return String(localized: "Saved and read back: \(entries) entries, checksums match")
        case .failed(let message):
            return String(localized: "Saved, but reading it back failed: \(message)")
        }
    }

    func createZIP() {
        let inputs = selected
        saved = nil; savedCheck = nil; notice = nil; extraction.reset(); previewURL = nil
        job.run(String(localized: "Writing archive in memory…")) { try ArchiveWorkflow.create(from: inputs) }
    }

    func inspectZIP(_ url: URL) {
        saved = nil; savedCheck = nil; notice = nil; extraction.reset(); previewURL = nil
        setSelection([])
        job.run(String(localized: "Reading the central directory…")) { try ArchiveWorkflow.inspect(url) }
    }

    func extract(_ archive: Data, into parent: URL) {
        extraction.run(String(localized: "Checking paths, expanding and validating CRCs…"), publishesExternalChanges: true) {
            try StoredZIP.extractFlat(archive, into: parent)
        }
    }

    /// Writes the new archive without overwriting; a failure is shown on the job status line.
    /// After a successful write the file is read back and compared; a failed read-back is reported
    /// beside the saved file and the file itself is left exactly as written.
    func save(_ data: Data, to url: URL) {
        do { try LocalFiles.exportNew(data, to: url) }
        catch { job.error = error.localizedDescription; return }
        saved = url
        do { savedCheck = .matched(entries: try ArchiveWorkflow.readBack(url, expected: data)) }
        catch { savedCheck = .failed(error.localizedDescription) }
    }

    func cancelAll() { job.cancel(); extraction.cancel() }

    // MARK: Intents shared by the buttons, the File menu and drops

    func chooseFilesToAdd() {
        guard canAdd else { return }
        addFiles(pickFiles())
    }

    func chooseZIPToInspect() {
        guard canInspect, let url = pickZIP() else { return }
        inspectZIP(url)
    }

    func chooseFolderAndExtract() {
        guard canExtract, let archive = job.result?.inputArchive, let parent = pickFolder() else { return }
        extract(archive, into: parent)
    }

    func chooseDestinationAndSave() {
        guard canSave, let data = job.result?.data else { return }
        guard let url = pickDestination(ArchiveNaming.suggestedName(for: selected)) else { return }
        save(data, to: url)
    }

    private func setSelection(_ files: [URL]) {
        selected = files
        plan = ArchivePlan(files: files)
        rowSelection.formIntersection(files)
    }

    /// A new list or a new ZIP makes the old manifest, saved state and extraction stale.
    private func resetOutcomes() {
        saved = nil; savedCheck = nil; notice = nil; previewURL = nil; job.reset(); extraction.reset()
    }
}

struct ArchiveDesk: View {
    @State private var model: ArchiveDeskModel
    @State private var dropTargeted = false
    @Environment(\.foundryIdentity) private var identity
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(model: ArchiveDeskModel = ArchiveDeskModel()) { _model = State(initialValue: model) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            WorkspaceTitle(String(localized: "Archive workbench"))
            ProductNotice(String(localized: "ZIP32 · compressed archives, directory inspection and bounded flat extraction. Originals stay unchanged."))
            ArchiveActionRow(model: model)
            if let notice = model.notice {
                Label(notice, systemImage: "info.circle").font(.callout).foregroundStyle(.foundrySecondary)
            }
            if let result = model.job.result {
                ArchiveManifestView(model: model, result: result)
            } else if model.selected.isEmpty {
                WorkspaceEmptyState(String(localized: "Choose files or a ZIP"), systemImage: "archivebox",
                                    detail: String(localized: "Drop files here to add them, or drop one ZIP to inspect it. Your files are not uploaded."))
            } else {
                ArchiveSelectionView(model: model)
            }
            UtilityJobStatus(model.job)
            UtilityJobStatus(model.extraction)
        }
        .foundryWorkspace()
        .overlay { dropOutline }
        .dropDestination(for: URL.self) { urls, _ in
            model.handleDrop(urls)
            return !urls.isEmpty
        } isTargeted: { dropTargeted = $0 }
        // Announce when a job finishes, so a repeat result with the same entry count is still spoken.
        .onChange(of: model.job.busy) { _, busy in if !busy { announceManifest() } }
        .onChange(of: model.extraction.busy) { _, busy in if !busy { announceExtraction() } }
        // Speaks refusals and drop guidance, which otherwise appear only as text beside the list.
        .onChange(of: model.notice) { _, notice in if let notice { AccessibilityNotification.Announcement(notice).post() } }
        .onDisappear { model.cancelAll() }
        .focusedSceneValue(\.archiveDesk, model)
    }

    /// A dashed outline in the app's accent while a drag hovers over the window. Decorative, with the words beside it.
    private var dropOutline: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(identity.accent, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            Text("Drop files to add, or one ZIP to inspect")
                .font(.callout)
                .foregroundStyle(.primary)
                .padding(.horizontal, FoundrySpace.group)
                .padding(.vertical, FoundrySpace.related)
                .background(.regularMaterial, in: Capsule())
        }
        .padding(4)
        .opacity(dropTargeted ? 1 : 0)
        .animation(reduceMotion ? nil : Animation.easeOut(duration: 0.15), value: dropTargeted)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func announceManifest() {
        guard let entries = model.job.result?.entries else { return }
        AccessibilityNotification.Announcement(ManifestSummary.summary(entries)).post()
    }

    private func announceExtraction() {
        guard let folder = model.extraction.result else { return }
        AccessibilityNotification.Announcement(String(localized: "Extracted into new folder \(folder.lastPathComponent)")).post()
    }
}

@main struct ArchiveFlowApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup {
            ArchiveDesk().frame(minWidth: 680, minHeight: 460).foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "archivebox", red: 0.61, green: 0.396, blue: 0.127))
        }
        .defaultSize(width: 900, height: 600)
        .commands { ArchiveCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}
