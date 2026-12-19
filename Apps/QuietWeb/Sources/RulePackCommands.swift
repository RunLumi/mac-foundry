import SwiftUI

/// One enablement state shared by the window controls and the Rule Pack menu.
struct RulePackCommandState: Equatable, Sendable {
    let canCheck: Bool
    let canReload: Bool
    let canChoosePack: Bool
    let selected: RulePack

    static func make(busy: Bool, selected: RulePack) -> RulePackCommandState {
        RulePackCommandState(
            canCheck: !busy,
            canReload: !busy,
            canChoosePack: !busy,
            selected: selected)
    }

    func canSelect(_ pack: RulePack) -> Bool {
        canChoosePack && pack != selected
    }
}

struct RulePackActions {
    let state: RulePackCommandState
    let select: (RulePack) -> Void
    let check: () -> Void
    let reload: () -> Void
    let openSettings: () -> Void
}

struct RulePackActionsKey: FocusedValueKey { typealias Value = RulePackActions }

extension FocusedValues {
    var rulePackActions: RulePackActions? {
        get { self[RulePackActionsKey.self] }
        set { self[RulePackActionsKey.self] = newValue }
    }
}

/// Rule Pack menu items. They follow the focused window's state, like the buttons in that window.
struct RulePackMenu: View {
    @FocusedValue(\.rulePackActions) private var actions: RulePackActions?

    private var state: RulePackCommandState? { actions?.state }

    var body: some View {
        ForEach(RulePack.allCases) { pack in
            Button(pack.title) { actions?.select(pack) }
                .keyboardShortcut(pack.shortcut, modifiers: .command)
                .disabled(state?.canSelect(pack) != true)
        }
        Divider()
        Button("Open in Safari Settings") { actions?.openSettings() }
            .keyboardShortcut(",", modifiers: [.command, .option])
            .disabled(state?.canCheck != true)
        Button("Check status") { actions?.check() }
            .keyboardShortcut("r", modifiers: .command)
            .disabled(state?.canCheck != true)
        Button("Reload rules") { actions?.reload() }
            .keyboardShortcut("r", modifiers: [.command, .shift])
            .disabled(state?.canReload != true)
    }
}
