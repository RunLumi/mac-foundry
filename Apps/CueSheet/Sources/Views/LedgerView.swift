import SwiftUI

/// The cue list as a native table. Titles and usage are edited in place; timecode is read-only.
struct LedgerView: View {
    let store: SheetStore
    /// Opens the per-cue credits editor for the given cue.
    let onEditCredits: (Cue.ID) -> Void
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let increased = contrast == .increased
        let issuesByCue = Dictionary(grouping: store.cueIssues, by: \.cueID)
        Table(store.sheet.cues, selection: selection) {
            TableColumn("Cue") { cue in
                CueNumberCell(
                    cue: cue,
                    issues: issuesByCue[cue.id] ?? [],
                    hasCustomCredits: store.hasOverride(cue.id)
                )
            }
            .width(min: 64, ideal: 84)

            TableColumn("Title") { cue in
                TextField("Title", text: titleBinding(for: cue))
                    .textFieldStyle(.plain)
                    .accessibilityLabel(String(localized: "Title for cue \(cue.number)"))
            }
            .width(min: 160, ideal: 260)

            TableColumn("Usage") { cue in
                UsagePicker(cue: cue, store: store)
            }
            .width(min: 90, ideal: 110)

            TableColumn("In") { cue in
                Text(cue.start.formatted())
                    .monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .width(min: 100, ideal: 110)

            TableColumn("Out") { cue in
                Text(cue.end?.formatted() ?? "—")
                    .monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .width(min: 100, ideal: 110)

            TableColumn("Duration") { cue in
                DurationCell(cue: cue)
            }
            .width(min: 110, ideal: 124)
        }
        .font(.system(size: 13))
        .foregroundStyle(Palette.text(increased: increased))
        .scrollContentBackground(.hidden)
        .background(Palette.surface(increased: increased))
        .accessibilityIdentifier("ledger")
        .contextMenu(forSelectionType: Cue.ID.self) { ids in
            if let id = ids.first {
                Button("Edit Credits for This Cue…") { onEditCredits(id) }
                if store.hasOverride(id) {
                    Button("Reset to Sheet Credits") { store.setOverride(nil, for: id) }
                }
            }
        }
    }

    private var selection: Binding<Cue.ID?> {
        Binding(get: { store.selection }, set: { store.selection = $0 })
    }

    private func titleBinding(for cue: Cue) -> Binding<String> {
        Binding(get: { cue.title }, set: { store.setTitle($0, for: cue.id) })
    }
}
