import SwiftUI

/// The signature surface: the office issue sheet. Sheets run down, issues run across, and the
/// next issue is a live column on the right that fills as drawings are dropped on it.
struct IssueGrid: View {
    let register: Register
    let lines: [SheetLine]
    let hasDraft: Bool
    @Binding var selection: Set<String>

    var body: some View {
        Table(lines, selection: $selection) {
            TableColumn("Sheet") { line in
                Text(line.number ?? "—")
                    .font(.body.monospacedDigit().weight(.semibold))
                    .foregroundStyle(line.number == nil ? .secondary : .primary)
                    .accessibilityLabel(line.number.map { "Sheet \($0)" } ?? "No sheet number")
            }
            .width(min: 72, ideal: SheetStyle.sheetColumnWidth, max: 220)

            TableColumn("Title") { line in
                Text(line.title.isEmpty ? "Untitled" : line.title)
                    .foregroundStyle(line.title.isEmpty ? .secondary : .primary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .help(line.title)
            }
            .width(min: 140, ideal: 260)

            TableColumnForEach(register.issues) { issue in
                TableColumn(Text(header(for: issue))) { line in
                    IssueCell(revision: line.number.flatMap { issue.entry(for: $0)?.revision },
                              isLatest: isLatest(issue, line))
                }
                .width(min: 64, ideal: SheetStyle.issueColumnWidth, max: 200)
            }

            TableColumn("Next issue") { line in
                DraftCell(row: line.draftRow, hasDraft: hasDraft)
            }
            .width(min: 120, ideal: SheetStyle.draftColumnWidth, max: 260)
        }
        .tableStyle(.inset(alternatesRowBackgrounds: true))
        .accessibilityLabel("Drawing issue sheet")
    }

    private func header(for issue: Issue) -> String {
        let date = SheetStyle.shortDate(issue.date)
        return issue.purpose.isEmpty ? date : "\(date) · \(issue.purpose)"
    }

    private func isLatest(_ issue: Issue, _ line: SheetLine) -> Bool {
        guard let number = line.number else { return false }
        return register.issues.last(where: { $0.entry(for: number) != nil })?.id == issue.id
    }
}

private struct IssueCell: View {
    let revision: Revision?
    let isLatest: Bool

    var body: some View {
        Text(revision?.text ?? "")
            .font(.body.monospacedDigit().weight(isLatest ? .bold : .regular))
            .foregroundStyle(isLatest ? .primary : .secondary)
            .frame(maxWidth: .infinity, alignment: .center)
            .accessibilityLabel(revision.map { "Revision \($0.text)\(isLatest ? ", current" : "")" } ?? "Not issued")
    }
}

private struct DraftCell: View {
    let row: DraftRow?
    let hasDraft: Bool

    var body: some View {
        HStack(spacing: 6) {
            if let row {
                Image(systemName: SheetStyle.symbol(for: row.finding))
                    .foregroundStyle(SheetStyle.tint(for: row.finding))
                    .opacity(row.finding.severity == .review && row.acknowledged ? 0.45 : 1)
                Text(row.revision?.text ?? "?")
                    .font(.body.monospacedDigit().weight(.semibold))
                    .frame(minWidth: 22, alignment: .leading)
                Text(row.finding.severity == .review && row.acknowledged ? "Accepted" : row.finding.shortLabel)
                    .font(.callout)
                    .foregroundStyle(row.finding.severity == .ok || row.acknowledged ? .secondary : .primary)
                    .lineLimit(1)
            } else if hasDraft {
                Text("—").foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 6)
        .padding(.vertical, 1)
        .background(row != nil ? SheetStyle.draftWash : .clear, in: RoundedRectangle(cornerRadius: 5))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    private var label: String {
        guard let row else { return hasDraft ? "Not in the next issue" : "No next issue" }
        let revision = row.revision.map { "revision \($0.text)" } ?? "no revision"
        let state = row.acknowledged ? ", accepted" : ""
        return "Next issue \(revision). \(row.finding.summary)\(state)"
    }
}
