import SwiftUI

/// One enablement state shared by the window controls and the Reclaim menu.
struct ReclaimCommandState: Equatable, Sendable {
    let canScan: Bool
    let canRescan: Bool
    let canCancel: Bool
    let canReveal: Bool
    let canExport: Bool
    let canClearFilters: Bool
    let canQuickLook: Bool
    let canCopyPath: Bool

    static func make(
        busy: Bool,
        hasFolder: Bool,
        hasResult: Bool,
        visibleCount: Int,
        selectedVisible: Bool,
        filtersActive: Bool
    ) -> ReclaimCommandState {
        let canReveal = !busy && hasResult && selectedVisible
        return ReclaimCommandState(
            canScan: !busy,
            canRescan: !busy && hasFolder,
            canCancel: busy,
            canReveal: canReveal,
            canExport: !busy && hasResult && visibleCount > 0,
            canClearFilters: !busy && hasResult && filtersActive,
            canQuickLook: canReveal,
            canCopyPath: canReveal)
    }
}

struct ReclaimActions {
    let state: ReclaimCommandState
    let scan: () -> Void
    let rescan: () -> Void
    let cancel: () -> Void
    let reveal: () -> Void
    let export: () -> Void
    let clearFilters: () -> Void
    let quickLook: () -> Void
    let copyPath: () -> Void
}

struct ReclaimActionsKey: FocusedValueKey { typealias Value = ReclaimActions }

extension FocusedValues {
    var reclaimActions: ReclaimActions? {
        get { self[ReclaimActionsKey.self] }
        set { self[ReclaimActionsKey.self] = newValue }
    }
}

/// Reclaim menu items. They follow the focused window's state, like the buttons in that window.
struct ReclaimMenu: View {
    @FocusedValue(\.reclaimActions) private var actions: ReclaimActions?

    private var state: ReclaimCommandState? { actions?.state }

    var body: some View {
        Button("Scan Folder…") { actions?.scan() }
            .keyboardShortcut("o", modifiers: .command)
            .disabled(state?.canScan != true)
        Button("Rescan Folder") { actions?.rescan() }
            .keyboardShortcut("r", modifiers: .command)
            .disabled(state?.canRescan != true)
        Button("Cancel Scan") { actions?.cancel() }
            .keyboardShortcut(".", modifiers: .command)
            .disabled(state?.canCancel != true)
        Divider()
        Button("Quick Look") { actions?.quickLook() }
            .keyboardShortcut("y", modifiers: .command)
            .disabled(state?.canQuickLook != true)
        Button("Reveal in Finder") { actions?.reveal() }
            .keyboardShortcut("r", modifiers: [.command, .shift])
            .disabled(state?.canReveal != true)
        Button("Copy Path") { actions?.copyPath() }
            .keyboardShortcut("c", modifiers: [.option, .command])
            .disabled(state?.canCopyPath != true)
        Button("Export Filtered List…") { actions?.export() }
            .keyboardShortcut("e", modifiers: .command)
            .disabled(state?.canExport != true)
        Divider()
        Button("Clear Filters") { actions?.clearFilters() }
            .keyboardShortcut("k", modifiers: [.command, .shift])
            .disabled(state?.canClearFilters != true)
    }
}
