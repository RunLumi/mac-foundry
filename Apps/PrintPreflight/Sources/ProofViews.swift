import SwiftUI
import FoundryDocuments

/// Proof menu items. They read the focused window's actions, so each item follows that window's state.
struct ProofMenu: View {
    @FocusedValue(\.proofActions) private var actions: ProofActions?

    private var state: ProofCommandState? { actions?.state }

    var body: some View {
        Button("Add PDFs or Folders…") { actions?.add() }
            .keyboardShortcut("o", modifiers: .command)
            .disabled(state?.canAdd != true)
        Button("Inspect") { actions?.inspect() }
            .keyboardShortcut("r", modifiers: .command)
            .disabled(state?.canInspect != true)
        Button("Cancel Inspection") { actions?.cancel() }
            .keyboardShortcut(".", modifiers: .command)
            .disabled(state?.canCancel != true)
        Divider()
        Button("Next Warning") { actions?.nextWarning() }
            .keyboardShortcut("]", modifiers: .command)
            .disabled(state?.canStepWarnings != true)
        Button("Previous Warning") { actions?.previousWarning() }
            .keyboardShortcut("[", modifiers: .command)
            .disabled(state?.canStepWarnings != true)
        Button("Copy Finding") { actions?.copyFinding() }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .disabled(state?.canCopy != true)
        Divider()
        Button("Export Review PDF…") { actions?.export() }
            .keyboardShortcut("e", modifiers: .command)
            .disabled(state?.canExport != true)
        Divider()
        Button("Clear Selection") { actions?.clear() }
            .keyboardShortcut(.delete, modifiers: [.command, .shift])
            .disabled(state?.canClear != true)
    }
}

/// One finding: level word and symbol, optional page, then the engine message as plain data.
struct FindingRow: View {
    let finding: PreflightFinding

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Label {
                Text(finding.level.word).font(.caption.bold())
            } icon: {
                Image(systemName: finding.level.symbol)
                    .foregroundStyle(finding.level == .warning ? Color.orange : Color.secondary)
            }
            .frame(width: 96, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                if let page = finding.page {
                    Text("Page \(page)").font(.subheadline.weight(.semibold))
                }
                Text(verbatim: finding.message).foregroundStyle(.foundrySecondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FindingGroups.sentence(finding))
    }
}
