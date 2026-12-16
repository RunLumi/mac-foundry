import SwiftUI

/// Publishes the focused window's model, so File menu items act on the window the person is using.
struct ArchiveDeskKey: FocusedValueKey {
    typealias Value = ArchiveDeskModel
}

extension FocusedValues {
    var archiveDesk: ArchiveDeskModel? {
        get { self[ArchiveDeskKey.self] }
        set { self[ArchiveDeskKey.self] = newValue }
    }
}

/// File menu commands. Each item calls the same model intent as its button and is disabled, not hidden, when unavailable.
struct ArchiveCommands: Commands {
    @FocusedValue(\.archiveDesk) private var model: ArchiveDeskModel?

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("Add Files…") { model?.chooseFilesToAdd() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(!(model?.canAdd ?? false))
            Button("Inspect ZIP…") { model?.chooseZIPToInspect() }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(!(model?.canInspect ?? false))
            Button("Quick Look") { model?.togglePreview() }
                .keyboardShortcut("y", modifiers: .command)
                .disabled(!(model?.canPreview ?? false))
            Button("Show in Finder") { model?.revealSelectedRows() }
                .keyboardShortcut("r", modifiers: [.command, .option])
                .disabled(!(model?.canReveal ?? false))
            Divider()
            Button("Create ZIP") { model?.createZIP() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(!(model?.canCreate ?? false))
            Button("Extract Flat Files…") { model?.chooseFolderAndExtract() }
                .keyboardShortcut("e", modifiers: [.command, .option])
                .disabled(!(model?.canExtract ?? false))
        }
        CommandGroup(replacing: .saveItem) {
            Button("Save New ZIP…") { model?.chooseDestinationAndSave() }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(!(model?.canSave ?? false))
        }
        CommandGroup(after: .pasteboard) {
            Button("Remove from List") { model?.removeSelectedRows() }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(!(model?.canRemove ?? false))
            Button("Clear List") { model?.clearList() }
                .disabled(!(model?.canClear ?? false))
        }
    }
}
