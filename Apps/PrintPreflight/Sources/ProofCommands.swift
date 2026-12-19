import SwiftUI

struct ProofCommandState: Equatable, Sendable {
    let canAdd: Bool
    let canInspect: Bool
    let canCancel: Bool
    let canExport: Bool
    let canClear: Bool
    let canStepWarnings: Bool
    let canCopy: Bool

    init(canAdd: Bool, canInspect: Bool, canCancel: Bool, canExport: Bool, canClear: Bool,
         canStepWarnings: Bool = false, canCopy: Bool = false) {
        self.canAdd = canAdd
        self.canInspect = canInspect
        self.canCancel = canCancel
        self.canExport = canExport
        self.canClear = canClear
        self.canStepWarnings = canStepWarnings
        self.canCopy = canCopy
    }

    static func make(fileCount: Int, findingCount: Int, busy: Bool, profileValid: Bool,
                     warningCount: Int = 0, hasSelection: Bool = false) -> ProofCommandState {
        ProofCommandState(
            canAdd: !busy,
            canInspect: !busy && fileCount > 0 && profileValid,
            canCancel: busy,
            canExport: !busy && findingCount > 0,
            canClear: !busy && fileCount > 0,
            canStepWarnings: !busy && warningCount > 0,
            canCopy: hasSelection)
    }
}

struct ProofActions {
    let state: ProofCommandState
    let add: () -> Void
    let inspect: () -> Void
    let cancel: () -> Void
    let export: () -> Void
    let clear: () -> Void
    let nextWarning: () -> Void
    let previousWarning: () -> Void
    let copyFinding: () -> Void

    init(state: ProofCommandState,
         add: @escaping () -> Void,
         inspect: @escaping () -> Void,
         cancel: @escaping () -> Void,
         export: @escaping () -> Void,
         clear: @escaping () -> Void,
         nextWarning: @escaping () -> Void = {},
         previousWarning: @escaping () -> Void = {},
         copyFinding: @escaping () -> Void = {}) {
        self.state = state
        self.add = add
        self.inspect = inspect
        self.cancel = cancel
        self.export = export
        self.clear = clear
        self.nextWarning = nextWarning
        self.previousWarning = previousWarning
        self.copyFinding = copyFinding
    }
}

struct ProofActionsKey: FocusedValueKey { typealias Value = ProofActions }

extension FocusedValues {
    var proofActions: ProofActions? {
        get { self[ProofActionsKey.self] }
        set { self[ProofActionsKey.self] = newValue }
    }
}
