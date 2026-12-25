import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// The single cue-sheet window: toolbar, header, credits band, ledger or empty state, and status bar.
struct ContentView: View {
    let store: SheetStore
    @State private var showingImporter = false
    @State private var showingCredits = false
    /// Set while the selected cue's own credits editor is up.
    @State private var cueCredits: CueCreditsTarget?
    /// Set while the replace-changes confirmation is up. Holds the project to open once the user confirms.
    @State private var pendingOpen: PendingOpen?
    @State private var showingReplaceConfirmation = false
    /// Set while the replace-cues confirmation is up. Holds the markers to import once the user confirms.
    @State private var pendingImport: PendingImport?
    @State private var showingImportConfirmation = false

    private static let importTypes: [UTType] = [.commaSeparatedText, .tabSeparatedText, .plainText, .text]

    /// Identifies the cue whose own credits are being edited.
    private struct CueCreditsTarget: Identifiable {
        let id: Cue.ID
    }

    /// What to do once unsaved changes are confirmed as replaceable: show the open panel, or open a dropped project.
    private enum PendingOpen {
        case panel
        case url(URL)
    }

    /// What to do once discarding edited cues is confirmed: show the import panel, or import a dropped marker file.
    private enum PendingImport {
        case panel
        case url(URL)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHeader(store: store)
            Divider()
            CreditsBand(store: store) { showingCredits = true }
            Divider()
            if let note = store.importNote {
                Label(note, systemImage: "info.circle")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .accessibilityIdentifier("importNote")
            }
            content
            Divider()
            StatusBar(store: store)
        }
        .frame(minWidth: 880, minHeight: 560)
        .toolbar { toolbarContent }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: Self.importTypes,
            allowsMultipleSelection: false,
            onCompletion: handleImport
        )
        .dropDestination(for: URL.self) { urls, _ in
            handleDrop(urls)
        }
        .sheet(isPresented: $showingCredits) {
            CreditsEditor(store: store)
        }
        .sheet(item: $cueCredits) { target in
            CreditsEditor(
                title: cueCreditsTitle(for: target.id),
                intro: String(localized: "These credits apply to this cue only. Composer shares and publisher shares must each add up to 100%. Use Sheet Credits for Selected Cue to go back to the sheet credits."),
                initial: store.effectiveParties(for: target.id) ?? [],
                onCommit: { store.setOverride($0, for: target.id) }
            )
        }
        .alert("CueSheet", isPresented: alertPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(store.errorMessage ?? "")
        }
        .confirmationDialog(
            "Replace the current cue sheet?",
            isPresented: $showingReplaceConfirmation,
            titleVisibility: .visible
        ) {
            Button("Open Another Project…", role: .destructive) { confirmPendingOpen() }
            Button("Cancel", role: .cancel) { pendingOpen = nil }
        } message: {
            Text("Your changes since the last save will be lost.")
        }
        .confirmationDialog(
            "Replace the edited cues?",
            isPresented: $showingImportConfirmation,
            titleVisibility: .visible
        ) {
            Button("Import and Replace", role: .destructive) { confirmPendingImport() }
            Button("Cancel", role: .cancel) { pendingImport = nil }
        } message: {
            Text("Imported markers replace every cue. Titles and usage you changed since the last save will be lost.")
        }
        .navigationTitle(store.documentTitle)
        .navigationSubtitle(store.hasUnsavedChanges ? String(localized: "Edited") : "")
        .focusedSceneValue(\.cueSheetActions, actions)
    }

    @ViewBuilder private var content: some View {
        if store.sheet.cues.isEmpty {
            EmptyState { requestImport(.panel) }
        } else {
            LedgerView(store: store)
        }
    }

    @ToolbarContentBuilder private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button { requestImport(.panel) } label: {
                Label("Import Markers", systemImage: "square.and.arrow.down")
            }
            .help("Import a marker file")
            .accessibilityIdentifier("importMarkers")

            Picker("Frame rate", selection: frameRateBinding) {
                ForEach(FrameRate.allCases, id: \.self) { rate in
                    Text(rate.displayName).tag(rate)
                }
            }
            .help("Frame rate for timecode")
            .accessibilityLabel(String(localized: "Frame rate"))
            .accessibilityIdentifier("frameRate")

            Button { store.selectNextIssue() } label: {
                Label("Next Issue", systemImage: "arrow.down.to.line")
            }
            .help("Select the next cue with a problem")
            .disabled(!store.canSelectIssue)
            .accessibilityIdentifier("nextIssue")

            Button { beginExport(.csv) } label: {
                Label("Export CSV", systemImage: "tablecells")
            }
            .help("Save the cue sheet as a spreadsheet")
            .disabled(store.sheet.cues.isEmpty)
            .accessibilityIdentifier("exportCSV")

            Button { beginExport(.pdf) } label: {
                Label("Export PDF", systemImage: "doc.richtext")
            }
            .help("Save the cue sheet as a PDF")
            .disabled(store.sheet.cues.isEmpty)
            .accessibilityIdentifier("exportPDF")
        }
    }

    private var frameRateBinding: Binding<FrameRate> {
        Binding(get: { store.sheet.rate }, set: { store.setRate($0) })
    }

    private var alertPresented: Binding<Bool> {
        Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })
    }

    private var actions: CueSheetActions {
        CueSheetActions(
            importMarkers: { requestImport(.panel) },
            exportCSV: { beginExport(.csv) },
            exportPDF: { beginExport(.pdf) },
            nextIssue: { store.selectNextIssue() },
            editCredits: { showingCredits = true },
            editSelectedCueCredits: { editSelectedCueCredits() },
            clearSelectedCueCredits: { clearSelectedCueCredits() },
            openProject: { requestOpen(.panel) },
            saveProject: { saveProject() },
            saveProjectAs: { saveProjectAs() },
            canExport: !store.sheet.cues.isEmpty,
            canSelectIssue: store.canSelectIssue,
            canSave: store.canSave,
            canEditSelectedCueCredits: store.canEditSelectedCueCredits,
            canClearSelectedCueCredits: store.canClearSelectedCueCredits
        )
    }

    private func editSelectedCueCredits() {
        guard let id = store.selection, store.canEditSelectedCueCredits else { return }
        cueCredits = CueCreditsTarget(id: id)
    }

    private func clearSelectedCueCredits() {
        guard let id = store.selection, store.canClearSelectedCueCredits else { return }
        store.setOverride(nil, for: id)
    }

    private func cueCreditsTitle(for id: Cue.ID) -> String {
        guard let number = store.sheet.cues.first(where: { $0.id == id })?.number.trimmedText, !number.isEmpty else {
            return String(localized: "Credits for This Cue")
        }
        return String(localized: "Credits for Cue \(number)")
    }

    // MARK: - Projects

    /// Opens the open panel, or the replace confirmation first when the sheet has unsaved changes.
    private func requestOpen(_ action: PendingOpen) {
        guard store.hasUnsavedChanges else {
            performOpen(action)
            return
        }
        pendingOpen = action
        showingReplaceConfirmation = true
    }

    private func confirmPendingOpen() {
        guard let action = pendingOpen else { return }
        pendingOpen = nil
        performOpen(action)
    }

    private func performOpen(_ action: PendingOpen) {
        switch action {
        case .panel:
            presentOpenPanel()
        case .url(let url):
            Task { @MainActor in await store.openProjectFile(at: url) }
        }
    }

    /// Shows the import panel, or the replace confirmation first when edited cues would be discarded.
    private func requestImport(_ action: PendingImport) {
        guard store.importWouldDiscardEdits else {
            performImport(action)
            return
        }
        pendingImport = action
        showingImportConfirmation = true
    }

    private func confirmPendingImport() {
        guard let action = pendingImport else { return }
        pendingImport = nil
        performImport(action)
    }

    private func performImport(_ action: PendingImport) {
        switch action {
        case .panel:
            showingImporter = true
        case .url(let url):
            Task { await store.importFile(at: url) }
        }
    }

    private func presentOpenPanel() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.cueSheetProject]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        let store = store
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            Task { @MainActor in await store.openProjectFile(at: url) }
        }
    }

    /// Writes to the file the sheet was last saved to, or asks where to save when it has none yet.
    private func saveProject() {
        guard store.canSave else { return }
        if store.saveToExistingProject() == .needsLocation {
            saveProjectAs()
        }
    }

    /// Encodes the sheet first, so a failure is reported before the panel opens. Writes only the chosen file.
    private func saveProjectAs() {
        guard store.canSave else { return }
        let data: Data
        do {
            data = try store.projectData()
        } catch {
            store.reportSaveFailure()
            return
        }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.cueSheetProject]
        panel.nameFieldStringValue = store.suggestedName(ext: CueSheetProjectCoder.fileExtension)
        panel.canCreateDirectories = true
        let store = store
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try SheetProjectWriter.write(data, to: url)
                Task { @MainActor in store.markSaved(to: url) }
            } catch {
                Task { @MainActor in store.reportSaveFailure() }
            }
        }
    }

    /// Asks where to save, then writes a new file there. The marker file and the sheet are never changed.
    private func beginExport(_ format: SheetExportFormat) {
        guard !store.sheet.cues.isEmpty else { return }
        let export = store.exportFile(format)
        let panel = NSSavePanel()
        panel.allowedContentTypes = [export.contentType]
        panel.nameFieldStringValue = export.fileName
        panel.canCreateDirectories = true
        let store = store
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try SheetExportWriter.write(export, to: url)
            } catch {
                Task { @MainActor in store.reportExportFailure() }
            }
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            Task { await store.importFile(at: url) }
        case .failure:
            store.errorMessage = String(localized: "CueSheet could not open this file.")
        }
    }

    /// A dropped project file opens as a project. Any other file imports markers, as before.
    private func handleDrop(_ urls: [URL]) -> Bool {
        guard let url = urls.first else { return false }
        if url.pathExtension.lowercased() == CueSheetProjectCoder.fileExtension {
            requestOpen(.url(url))
        } else {
            requestImport(.url(url))
        }
        return true
    }
}
