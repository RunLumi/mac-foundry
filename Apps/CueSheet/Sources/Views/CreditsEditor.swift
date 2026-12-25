import SwiftUI

/// Sheet for composers and publishers. Edits stay local until Done, which commits only when every share parses.
/// Used for the sheet-level credits and for a single cue's own credits; the caller decides where the result goes.
struct CreditsEditor: View {
    let title: String
    let intro: String
    let onCommit: ([Party]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [CreditRow]

    init(title: String, intro: String, initial: [Party], onCommit: @escaping ([Party]) -> Void) {
        self.title = title
        self.intro = intro
        self.onCommit = onCommit
        _rows = State(initialValue: initial.map { CreditRow(party: $0) })
    }

    /// The sheet-level editor. Done replaces every composer and publisher in the sheet.
    init(store: SheetStore) {
        self.init(
            title: String(localized: "Credits"),
            intro: String(localized: "Every cue carries these credits. Composer shares and publisher shares must each add up to 100%."),
            initial: store.sheet.parties,
            onCommit: { store.replaceParties($0) }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title2.weight(.semibold))
            Text(intro)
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

    private var footer: some View {
        HStack {
            Button("Add Composer") { rows.append(CreditRow(role: .composer)) }
                .accessibilityIdentifier("addComposer")
            Button("Add Publisher") { rows.append(CreditRow(role: .publisher)) }
                .accessibilityIdentifier("addPublisher")
            Spacer()
            Button("Cancel", role: .cancel) { dismiss() }
                .keyboardShortcut(.cancelAction)
            Button("Done") { commit() }
                .keyboardShortcut(.defaultAction)
                .disabled(!rows.allSatisfy(\.isShareValid))
                .accessibilityIdentifier("doneCredits")
        }
    }

    private func commit() {
        onCommit(rows.compactMap(\.party))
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
