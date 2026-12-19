import SwiftUI

/// An editable money cell. Typing "$1,200", "(500)" or, in the "This period" column, "60%" is accepted;
/// anything else is outlined in red, and nothing changes until it is corrected or Escape restores the last good value.
struct AmountCell: View {
    let cents: Cents
    let editable: Bool
    let label: String
    /// Returns the text to show when the input is accepted, nil when it is not.
    let commit: (String) -> String?

    @State private var text = ""
    @State private var refused = false
    @FocusState private var focused: Bool

    var body: some View {
        Group {
            if editable {
                TextField(label, text: $text)
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.trailing)
                    .focused($focused)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(RoundedRectangle(cornerRadius: 4).fill(Color.primary.opacity(focused ? 0.08 : 0.04)))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(refused ? Color.red : .clear, lineWidth: 1.5))
                    .onSubmit(accept)
                    .onChange(of: focused) { _, isFocused in if !isFocused { accept() } }
                    // A change from elsewhere (a drag, an undo) replaces the text unless the user has typed something else.
                    .onChange(of: cents) { old, new in if !focused || text == Money.cell(old) { text = Money.cell(new); refused = false } }
                    .onExitCommand { text = Money.cell(cents); refused = false }
                    .onAppear { text = Money.cell(cents) }
                    .help(refused ? "Not an amount. Type dollars like 1,200.50, or a percent like 60%." : label)
            } else {
                Text(Money.cell(cents)).foregroundStyle(.secondary)
            }
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .trailing)
        .accessibilityLabel(label)
        .accessibilityValue(Money.spoken(cents) + (refused ? ", not accepted" : ""))
    }

    private func accept() {
        if text == Money.cell(cents) { refused = false; return }
        if let shown = commit(text) { refused = false; text = shown } else { refused = true }
    }
}

struct SheetView: View {
    let sheet: Sheet
    let findings: [Finding]
    let editable: Bool
    @Binding var selection: Line.ID?
    let setWork: (Line.ID, CellValue) -> String?
    let setStored: (Line.ID, Cents) -> Cents?
    let drag: (Line.ID, Int, Bool) -> Void

    var body: some View {
        Table(sheet.lines, selection: $selection) {
            TableColumn("No.") { row in
                HStack(spacing: 4) {
                    if let finding = worst(row.id) {
                        Image(systemName: DrawStyle.symbol(finding.severity))
                            .foregroundStyle(DrawStyle.tint(finding.severity))
                            .accessibilityLabel(finding.severity == .error ? "Problem" : "Check")
                            .help(finding.title)
                    }
                    Text(row.line.number).foregroundStyle(.secondary)
                }
            }
            .width(min: 40, ideal: 48, max: 64)
            TableColumn("Description") { row in
                VStack(alignment: .leading, spacing: 1) {
                    Text(row.line.title).lineLimit(1)
                    if let order = row.line.changeOrder {
                        Text(row.line.approved ? "\(order) · approved" : "\(order) · not approved")
                            .font(.caption).foregroundStyle(row.line.approved ? Color.secondary : Color.orange)
                    }
                }
            }
            .width(min: 120, ideal: 170)
            TableColumn("Scheduled") { row in AmountCell(cents: row.line.scheduledCents, editable: false, label: "Scheduled value", commit: { _ in nil }) }
                .width(min: 72, ideal: 84)
            TableColumn("Previous") { row in AmountCell(cents: row.previous, editable: false, label: "Billed previously", commit: { _ in nil }) }
                .width(min: 72, ideal: 84)
            TableColumn("This period") { row in
                AmountCell(cents: row.work, editable: editable, label: "This period for \(row.line.title)") { text in
                    guard let value = CellValue.parse(text) else { return nil }
                    return setWork(row.id, value)
                }
            }
            .width(min: 80, ideal: 92)
            TableColumn("Stored") { row in
                AmountCell(cents: row.stored, editable: editable, label: "Stored materials for \(row.line.title)") { text in
                    switch CellValue.parse(text) {
                    case .empty: return setStored(row.id, 0).map(Money.cell)
                    case .amount(let cents): return setStored(row.id, cents).map(Money.cell)
                    default: return nil
                    }
                }
            }
            .width(min: 72, ideal: 84)
            TableColumn("Completed to date") { row in
                VStack(spacing: 5) {
                    HStack(spacing: 6) {
                        AmountCell(cents: row.completed, editable: false, label: "Completed and stored", commit: { _ in nil })
                        Text(row.percentBP.map { Money.percentText($0) } ?? "—")
                            .monospacedDigit().fontWeight(.medium)
                            .foregroundStyle(row.completed > row.line.scheduledCents ? Color.red : .primary)
                            .frame(width: 64, alignment: .trailing)
                            .accessibilityLabel("Percent complete")
                    }
                    ProgressBar(row: row, editable: editable) { bp, finished in drag(row.id, bp, finished) }
                }
                .padding(.vertical, 3)
            }
            .width(min: 150, ideal: 200)
        }
        .tableStyle(.inset(alternatesRowBackgrounds: false))
        .accessibilityLabel("Continuation sheet")
        .accessibilityIdentifier("sheet")
    }

    private func worst(_ id: Line.ID) -> Finding? {
        findings.first { $0.lineID == id }
    }
}
