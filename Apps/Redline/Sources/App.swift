import SwiftUI

@main
struct RedlineApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("Redline") {
            BenchView()
                .frame(minWidth: 820, minHeight: 540)
        }
        .defaultSize(width: 1180, height: 760)
        .commands { CompareCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

extension FocusedValues {
    @Entry var compareModel: CompareModel?
}

/// Menu routes for every bench action; toolbar buttons call the same model methods.
struct CompareCommands: Commands {
    @FocusedValue(\.compareModel) private var model

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("Choose Original…") { model?.importing = .original }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(model?.isBusy ?? true)
            Button("Choose Revised…") { model?.importing = .revised }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(model?.isBusy ?? true)
            Button("Choose Both Versions…") { model?.importingPair = true }
                .keyboardShortcut("o", modifiers: [.command, .option])
                .disabled(model?.isBusy ?? true)
        }
        CommandGroup(before: .textEditing) {
            // Listed before the standard Find submenu so ⌘F reaches the margin notes' search field first.
            Button("Find in Changes") { model?.searchFocusRequest += 1 }
                .keyboardShortcut("f", modifiers: .command)
                .disabled(model?.result == nil || (model?.isBusy ?? true))
        }
        CommandGroup(after: .toolbar) {
            filterButton(.all, "Show All Changes", "1")
            filterButton(.insertion, "Show Insertions", "2")
            filterButton(.deletion, "Show Deletions", "3")
            filterButton(.replacement, "Show Replacements", "4")
            filterButton(.move, "Show Moves", "5")
        }
        CommandMenu("Compare") {
            Button("Compare") { model?.compare() }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(!(model?.canCompare ?? false))
            Divider()
            Button("Previous Change") { model?.step(-1) }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(!(model?.hasChanges ?? false))
            Button("Next Change") { model?.step(1) }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(!(model?.hasChanges ?? false))
            Button("Go to Change…") { model?.goToMessage = nil; model?.goingToChange = true }
                .keyboardShortcut("l", modifiers: .command)
                .disabled(!(model?.canGoToChange ?? false))
            Divider()
            Button("Swap Original and Revised") { model?.swap() }
                .disabled(model?.isBusy ?? true)
            Divider()
            Button("Export Redline PDF…") { model?.export() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(!(model?.canExport ?? false))
            Button("Export Change List as CSV…") { model?.exportCSV() }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .disabled(!(model?.canExport ?? false))
            Button("Copy Change List") { if let result = model?.result { ChangeListText.copy(result) } }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(model?.result == nil || (model?.isBusy ?? true))
            Button("Copy Selected Change") { if let change = model?.selectedChange { ChangeListText.copy(change: change) } }
                .keyboardShortcut("c", modifiers: [.command, .option])
                .disabled(model?.selectedChange == nil || (model?.isBusy ?? true))
            Button("Copy Shown Changes") {
                if let model, let result = model.result {
                    ChangeListText.copy(result, shown: model.visibleChanges, filter: model.filter, query: model.searchText)
                }
            }
            .keyboardShortcut("c", modifiers: [.command, .option, .shift])
            .disabled(!(model?.canCopyShownChanges ?? false))
        }
    }

    /// One View-menu entry that shows only the given kind of change in the margin notes.
    private func filterButton(_ filter: ChangeFilter, _ title: LocalizedStringKey, _ key: Character) -> some View {
        Button(title) { model?.filter = filter }
            .keyboardShortcut(KeyEquivalent(key), modifiers: .command)
            .disabled(model?.result == nil || (model?.isBusy ?? true))
    }
}
