import SwiftUI

/// One enablement state shared by the window controls and the Layout menu.
struct LayoutCommandState: Equatable, Sendable {
    let permission: Bool
    let canCheckPermission: Bool
    let canRequestAccessibility: Bool
    let canCapture: Bool
    let canRestore: Bool
    let canOpen: Bool
    let canSave: Bool
    let canClear: Bool

    static func make(permission: Bool, hasSnapshot: Bool, busy: Bool, hasImported: Bool) -> LayoutCommandState {
        LayoutCommandState(
            permission: permission,
            canCheckPermission: !busy,
            canRequestAccessibility: !busy && !permission,
            canCapture: permission && !busy,
            canRestore: permission && !busy && hasSnapshot,
            canOpen: !busy,
            canSave: !busy && hasSnapshot,
            canClear: !busy && (hasSnapshot || hasImported))
    }
}

struct LayoutActions {
    let state: LayoutCommandState
    let checkPermission: () -> Void
    let requestAccessibility: () -> Void
    let capture: () -> Void
    let restore: () -> Void
    let openLayout: () -> Void
    let saveLayout: () -> Void
    let clear: () -> Void
}

struct LayoutActionsKey: FocusedValueKey { typealias Value = LayoutActions }

extension FocusedValues {
    var layoutActions: LayoutActions? {
        get { self[LayoutActionsKey.self] }
        set { self[LayoutActionsKey.self] = newValue }
    }
}

/// Layout menu items following the focused window's state.
struct LayoutCommands: Commands {
    @FocusedValue(\.layoutActions) private var actions: LayoutActions?

    private var state: LayoutCommandState? { actions?.state }

    var body: some Commands {
        CommandMenu("Layout") {
            Button("Check permission") { actions?.checkPermission() }
                .keyboardShortcut("p", modifiers: [.command, .shift])
                .disabled(state?.canCheckPermission != true)
            Button("Request Accessibility") { actions?.requestAccessibility() }
                .disabled(state?.canRequestAccessibility != true)
            Divider()
            Button("Capture windows") { actions?.capture() }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(state?.canCapture != true)
            Button("Restore snapshot") { actions?.restore() }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                .disabled(state?.canRestore != true)
            Divider()
            Button("Open layout…") { actions?.openLayout() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(state?.canOpen != true)
            Button("Save layout…") { actions?.saveLayout() }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(state?.canSave != true)
            Button("Clear") { actions?.clear() }
                .keyboardShortcut(.delete, modifiers: [.command, .shift])
                .disabled(state?.canClear != true)
        }
    }
}
