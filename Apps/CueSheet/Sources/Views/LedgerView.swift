import SwiftUI

/// The cue list as a native table. Numbers, titles, usage and In and Out timecodes are edited in place.
struct LedgerView: View {
    let store: SheetStore
    /// Opens the per-cue credits editor for the given cue.
    let onEditCredits: (Cue.ID) -> Void
    @Environment(\.colorSchemeContrast) private var contrast
    /// The cue whose custom credits the user asked to discard; set until they confirm or cancel.
    @State private var resetCandidate: Cue.ID?

    var body: some View {
        let increased = contrast == .increased
        let issuesByCue = Dictionary(grouping: store.cueIssues, by: \.cueID)
        Table(store.sheet.cues, selection: selection) {
            TableColumn("Cue") { cue in
                CueNumberCell(
                    cue: cue,
                    issues: issuesByCue[cue.id] ?? [],
                    hasCustomCredits: store.hasOverride(cue.id),
                    number: numberBinding(for: cue)
                )
            }
            .width(min: 80, ideal: 100)

            TableColumn("Title") { cue in
                TextField("Title", text: titleBinding(for: cue))
                    .textFieldStyle(.plain)
                    .accessibilityLabel(String(localized: "Title for cue \(cue.number)"))
            }
            .width(min: 160, ideal: 260)

            TableColumn("Library") { cue in
                TextField("Original score", text: libraryBinding(for: cue))
                    .textFieldStyle(.plain)
                    .accessibilityLabel(String(localized: "Library for cue \(cueName(cue))"))
            }
            .width(min: 100, ideal: 140)

            TableColumn("Usage") { cue in
                UsagePicker(cue: cue, store: store)
            }
            .width(min: 90, ideal: 110)

            TableColumn("In") { cue in
                TimecodeCell(
                    value: cue.start.formatted(),
                    prompt: "—",
                    accessibilityLabel: String(localized: "In timecode for cue \(cueName(cue))"),
                    onCommit: { store.setStart($0, for: cue.id) }
                )
            }
            .width(min: 100, ideal: 110)

            TableColumn("Out") { cue in
                TimecodeCell(
                    value: cue.end?.formatted() ?? "",
                    prompt: "—",
                    accessibilityLabel: String(localized: "Out timecode for cue \(cueName(cue))"),
                    onCommit: { store.setEnd($0, for: cue.id) }
                )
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
        .confirmationDialog(
            "Discard this cue's custom credits?",
            isPresented: Binding(get: { resetCandidate != nil }, set: { if !$0 { resetCandidate = nil } }),
            titleVisibility: .visible
        ) {
            Button("Reset to Sheet Credits", role: .destructive) {
                if let id = resetCandidate { store.setOverride(nil, for: id) }
                resetCandidate = nil
            }
            Button("Cancel", role: .cancel) { resetCandidate = nil }
        } message: {
            Text("The cue goes back to the composers and publishers on the sheet. Its own credits are removed.")
        }
        .contextMenu(forSelectionType: Cue.ID.self) { ids in
            if let id = ids.first {
                Button("Edit Credits for This Cue…") { onEditCredits(id) }
                if store.hasOverride(id) {
                    Button("Reset to Sheet Credits…") { resetCandidate = id }
                }
            }
        }
    }

    private var selection: Binding<Cue.ID?> {
        Binding(get: { store.selection }, set: { store.selection = $0 })
    }

    private func numberBinding(for cue: Cue) -> Binding<String> {
        Binding(get: { cue.number }, set: { store.setNumber($0, for: cue.id) })
    }

    private func titleBinding(for cue: Cue) -> Binding<String> {
        Binding(get: { cue.title }, set: { store.setTitle($0, for: cue.id) })
    }

    private func libraryBinding(for cue: Cue) -> Binding<String> {
        Binding(get: { cue.libraryText }, set: { store.setLibrary($0, for: cue.id) })
    }

    /// The cue number, or the title while the number is still empty, for accessibility labels.
    private func cueName(_ cue: Cue) -> String {
        cue.number.isEmpty ? cue.title : cue.number
    }
}
