import SwiftUI

struct ProofCommandState: Equatable, Sendable {
    let canAdd: Bool
    let canInspect: Bool
    let canCancel: Bool
    let canExport: Bool
    let canClear: Bool

    static func make(fileCount: Int, findingCount: Int, busy: Bool, profileValid: Bool) -> ProofCommandState {
        ProofCommandState(
            canAdd: !busy,
            canInspect: !busy && fileCount > 0 && profileValid,
            canCancel: busy,
            canExport: !busy && findingCount > 0,
            canClear: !busy && fileCount > 0)
    }
}

struct ProofActions {
    let state: ProofCommandState
    let add: () -> Void
    let inspect: () -> Void
    let cancel: () -> Void
    let export: () -> Void
    let clear: () -> Void
}

struct ProofActionsKey: FocusedValueKey { typealias Value = ProofActions }

extension FocusedValues {
    var proofActions: ProofActions? {
        get { self[ProofActionsKey.self] }
        set { self[ProofActionsKey.self] = newValue }
    }
}
