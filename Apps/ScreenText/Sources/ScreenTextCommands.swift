import SwiftUI

/// One enablement state shared by the window buttons and the ScreenText menu.
struct ScreenTextCommandState: Equatable, Sendable {
    let canOpen: Bool
    let canPaste: Bool
    let canClear: Bool
    let canCopy: Bool
    let canSave: Bool
    let canCancel: Bool
    let canJoinLines: Bool
    let canRevert: Bool

    /// `isEdited` is true when a result exists and the editor no longer matches the recognized text.
    static func make(busy: Bool, hasSource: Bool, hasText: Bool, isEdited: Bool = false) -> ScreenTextCommandState {
        ScreenTextCommandState(
            canOpen: !busy,
            canPaste: !busy,
            canClear: !busy && hasSource,
            canCopy: !busy && hasText,
            canSave: !busy && hasText,
            canCancel: busy,
            canJoinLines: !busy && hasText,
            canRevert: !busy && isEdited)
    }
}

struct ScreenTextActions {
    let state: ScreenTextCommandState
    let open: () -> Void
    let paste: () -> Void
    let clear: () -> Void
    let copy: () -> Void
    let save: () -> Void
    let cancel: () -> Void
    let joinLines: () -> Void
    let revert: () -> Void
}

struct ScreenTextActionsKey: FocusedValueKey { typealias Value = ScreenTextActions }

extension FocusedValues {
    var screenTextActions: ScreenTextActions? {
        get { self[ScreenTextActionsKey.self] }
        set { self[ScreenTextActionsKey.self] = newValue }
    }
}

/// ScreenText menu items. They follow the focused window's state, like the buttons in that window.
struct ScreenTextMenu: View {
    @FocusedValue(\.screenTextActions) private var actions: ScreenTextActions?

    private var state: ScreenTextCommandState? { actions?.state }

    var body: some View {
        Button("Open Image…") { actions?.open() }
            .keyboardShortcut("o", modifiers: .command)
            .disabled(state?.canOpen != true)
        Button("Paste Screenshot") { actions?.paste() }
            .keyboardShortcut("v", modifiers: [.command, .shift])
            .disabled(state?.canPaste != true)
        Button("Cancel Recognition") { actions?.cancel() }
            .keyboardShortcut(".", modifiers: .command)
            .disabled(state?.canCancel != true)
        Divider()
        Button("Copy text") { actions?.copy() }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .disabled(state?.canCopy != true)
        Button("Save text…") { actions?.save() }
            .keyboardShortcut("s", modifiers: .command)
            .disabled(state?.canSave != true)
        Divider()
        Button("Join Lines") { actions?.joinLines() }
            .keyboardShortcut("j", modifiers: [.command, .option])
            .disabled(state?.canJoinLines != true)
        Button("Revert to Recognized Text") { actions?.revert() }
            .disabled(state?.canRevert != true)
        Divider()
        Button("Clear Workspace") { actions?.clear() }
            .keyboardShortcut(.delete, modifiers: [.command, .shift])
            .disabled(state?.canClear != true)
    }
}
