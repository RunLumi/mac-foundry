import SwiftUI

/// Sheet for composers and publishers. Edits stay local until Done, which commits only when every share parses.
/// With a `cueID` it edits that cue's own credits instead of the sheet-level ones.
struct CreditsEditor: View {
    let store: SheetStore
    /// The cue whose credits are edited, or nil for the sheet-level credits.
    let cueID: Cue.ID?
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [CreditRow]

    init(store: SheetStore, cueID: Cue.ID? = nil) {
        self.store = store
        self.cueID = cueID
        let cue = cueID.flatMap { id in store.sheet.cues.first { $0.id == id } }
        _rows = State(initialValue: Self.rows(for: cue, in: store.sheet))
    }

    /// Rows the editor starts from. A cue with its own credits keeps their IDs. A cue that uses the sheet-level
    /// credits gets fresh IDs, so the override never shares an ID with the sheet's parties. Nil cue means the sheet.
    static func rows(for cue: Cue?, in sheet: CueSheet) -> [CreditRow] {
        guard let cue else {
            return sheet.parties.map { CreditRow(party: $0) }
        }
        if let own = cue.partiesOverride {
            return own.map { CreditRow(party: $0) }
        }
        return sheet.parties.map { party in
            CreditRow(party: Party(
                name: party.name,
                role: party.role,
                society: party.society,
                shareBasisPoints: party.shareBasisPoints
            ))
        }
    }

    /// Heading for the sheet. Cue mode names the cue number.
    static func title(for cue: Cue?) -> String {
        guard let cue else { return String(localized: "Credits") }
        let number = cue.number.trimmedText
        return number.isEmpty
            ? String(localized: "Credits for this cue")
            : String(localized: "Credits for cue \(number)")
    }

    private var cue: Cue? {
        cueID.flatMap { id in store.sheet.cues.first { $0.id == id } }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(Self.title(for: cue))
                .font(.title2.weight(.semibold))
            Text(subtitle)
                .foregroundStyle(.secondary)
            ScrollView {
                VStack(spacing: 12) {
                    ForEach($rows) { $row in
                        let id = row.id
                        CreditRowView(row: $row) {
                            rows.removeAll { $0.id == id }
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(maxHeight: 360)
            footer
        }
        .padding(20)
        .frame(width: 640)
    }

    private var subtitle: String {
        cueID == nil
            ? String(localized: "Every cue carries these credits. Composer shares and publisher shares must each add up to 100%.")
            : String(localized: "Only this cue uses these credits. Everything else keeps the sheet credits. Shares must each add up to 100%.")
    }

    private var footer: some View {
        HStack {
            Button("Add Composer") { rows.append(CreditRow(role: .composer)) }
                .accessibilityIdentifier("addComposer")
            Button("Add Publisher") { rows.append(CreditRow(role: .publisher)) }
                .accessibilityIdentifier("addPublisher")
            Spacer()
            if cueID != nil {
                Button("Use Sheet Credits") { useSheetCredits() }
                    .help("Remove this cue's own credits and use the sheet credits")
                    .accessibilityIdentifier("useSheetCredits")
            }
            Button("Cancel", role: .cancel) { dismiss() }
                .keyboardShortcut(.cancelAction)
            Button("Done") { commit() }
                .keyboardShortcut(.defaultAction)
                .disabled(!rows.allSatisfy(\.isShareValid))
                .accessibilityIdentifier("doneCredits")
        }
    }

    private func commit() {
        if let cueID {
            store.setOverride(rows.compactMap(\.party), for: cueID)
        } else {
            store.replaceParties(rows.compactMap(\.party))
        }
        dismiss()
    }

    private func useSheetCredits() {
        guard let cueID else { return }
        store.setOverride(nil, for: cueID)
        dismiss()
    }
}

/// One party row in the editor. Share text is kept as typed until it parses.
struct CreditRow: Identifiable {
    let id: UUID
    var name: String
    var role: PartyRole
    var society: String
    var shareText: String

    init(party: Party) {
        id = party.id
        name = party.name
        role = party.role
        society = party.society
        shareText = Party.formatPercent(party.shareBasisPoints)
    }

    init(role: PartyRole) {
        id = UUID()
        name = ""
        self.role = role
        society = ""
        shareText = "0"
    }

    var shareBasisPoints: Int? { Party.basisPoints(fromPercentText: shareText) }

    var isShareValid: Bool { shareBasisPoints != nil }

    var party: Party? {
        shareBasisPoints.map {
            Party(id: id, name: name.trimmedText, role: role, society: society.trimmedText, shareBasisPoints: $0)
        }
    }
}

struct CreditRowView: View {
    @Binding var row: CreditRow
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Picker(String(localized: "Role"), selection: $row.role) {
                    Text("Composer").tag(PartyRole.composer)
                    Text("Publisher").tag(PartyRole.publisher)
                }
                .labelsHidden()
                .fixedSize()
                TextField("Name", text: $row.name)
                    .frame(minWidth: 180)
                TextField("Society", text: $row.society)
                    .frame(width: 110)
                TextField("Share %", text: $row.shareText)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                    .accessibilityLabel(String(localized: "Share percentage"))
                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "minus.circle")
                }
                .buttonStyle(.borderless)
                .help("Remove this party")
                .accessibilityLabel(String(localized: "Remove party"))
            }
            if !row.isShareValid {
                Label(String(localized: "Enter a share like 50 or 33.33"), systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }
}
