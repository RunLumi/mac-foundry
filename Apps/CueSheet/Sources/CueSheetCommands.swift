import SwiftUI

/// Actions the focused window offers to the menu bar. ContentView publishes one value per window.
struct CueSheetActions {
    let importMarkers: () -> Void
    let exportCSV: () -> Void
    let exportPDF: () -> Void
    let nextIssue: () -> Void
    let editCredits: () -> Void
    let editSelectedCueCredits: () -> Void
    let openProject: () -> Void
    /// Open Recent entries, newest first.
    let recentProjects: [URL]
    let openRecent: (URL) -> Void
    let clearRecentProjects: () -> Void
    let saveProject: () -> Void
    let saveProjectAs: () -> Void
    let undo: () -> Void
    let redo: () -> Void
    let canUndo: Bool
    let canRedo: Bool
    let canExport: Bool
    let canSelectIssue: Bool
    let canSave: Bool
    let canEditSelectedCueCredits: Bool
}

private struct CueSheetActionsKey: FocusedValueKey {
    typealias Value = CueSheetActions
}

extension FocusedValues {
    var cueSheetActions: CueSheetActions? {
        get { self[CueSheetActionsKey.self] }
        set { self[CueSheetActionsKey.self] = newValue }
    }
}

struct CueSheetCommands: Commands {
    @FocusedValue(\.cueSheetActions) private var actions: CueSheetActions?

    private var recentURLs: [URL] { actions?.recentProjects ?? [] }

    var body: some Commands {
        CommandGroup(replacing: .saveItem) {
            Button("Save Project") { actions?.saveProject() }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(actions?.canSave != true)
            Button("Save Project As…") { actions?.saveProjectAs() }
                .keyboardShortcut("s", modifiers: [.command, .shift])
                .disabled(actions?.canSave != true)
        }
        CommandGroup(replacing: .undoRedo) {
            Button("Undo") { actions?.undo() }
                .keyboardShortcut("z", modifiers: .command)
                .disabled(actions?.canUndo != true)
            Button("Redo") { actions?.redo() }
                .keyboardShortcut("z", modifiers: [.command, .shift])
                .disabled(actions?.canRedo != true)
        }
        CommandGroup(replacing: .importExport) {
            Button("Open Project…") { actions?.openProject() }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(actions == nil)
            Menu("Open Recent") {
                ForEach(recentURLs, id: \.self) { url in
                    Button(url.lastPathComponent) { actions?.openRecent(url) }
                }
                Divider()
                Button("Clear Menu") { actions?.clearRecentProjects() }
            }
            .disabled(recentURLs.isEmpty)
            Button("Import Markers…") { actions?.importMarkers() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(actions == nil)
            Button("Export CSV…") { actions?.exportCSV() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions?.canExport != true)
            Button("Export PDF…") { actions?.exportPDF() }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .disabled(actions?.canExport != true)
        }
        CommandMenu("Cue Sheet") {
            Button("Next Issue") { actions?.nextIssue() }
                .keyboardShortcut(.downArrow, modifiers: [.command, .option])
                .disabled(actions?.canSelectIssue != true)
            Button("Edit Credits…") { actions?.editCredits() }
                .keyboardShortcut("k", modifiers: .command)
                .disabled(actions == nil)
            Button("Edit Credits for Selected Cue…") { actions?.editSelectedCueCredits() }
                .keyboardShortcut("k", modifiers: [.command, .option])
                .disabled(actions?.canEditSelectedCueCredits != true)
        }
    }
}
