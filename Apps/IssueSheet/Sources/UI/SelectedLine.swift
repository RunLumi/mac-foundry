import SwiftUI

/// The selected row: its finding in the next issue (with the fix in place) and its issue history.
struct SelectedLine: View {
    @Bindable var session: IssueSession
    let register: Register
    let line: SheetLine
    let onRetitle: (String, String) -> Void
    let onExportTransmittal: (UUID) -> Void

    @State private var numberText = ""
    @State private var revisionText = ""
    @State private var titleText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(line.number ?? "No sheet number")
                .font(.title3.monospacedDigit().weight(.semibold))
                .textSelection(.enabled)
            if let number = line.number, register.sheets.contains(where: { $0.number == number }) {
                TextField("Title", text: $titleText)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { onRetitle(number, titleText) }
            }
            if let row = line.draftRow { finding(row) }
            history
        }
        .onAppear(perform: load)
        .onChange(of: line) { load() }
    }

    private func load() {
        numberText = line.draftRow?.number ?? line.number ?? ""
        revisionText = line.draftRow?.revision?.text ?? ""
        titleText = line.title
    }

    @ViewBuilder private func finding(_ row: DraftRow) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label {
                Text(row.finding.summary).foregroundStyle(.primary)
            } icon: {
                Image(systemName: SheetStyle.symbol(for: row.finding)).foregroundStyle(SheetStyle.tint(for: row.finding))
            }
            .font(.headline)
            Text(row.filename).font(.callout.monospaced()).foregroundStyle(.secondary)
                .lineLimit(2).truncationMode(.middle).textSelection(.enabled)
            Text(explanation(row.finding)).font(.callout).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 6) {
                GridRow {
                    Text("Sheet").foregroundStyle(.secondary)
                    TextField("Sheet number", text: $numberText, prompt: Text("e.g. A-101")).accessibilityLabel("Sheet number")
                }
                GridRow {
                    Text("Revision").foregroundStyle(.secondary)
                    TextField("Revision", text: $revisionText, prompt: Text("e.g. C or P2")).accessibilityLabel("Revision")
                }
            }
            .textFieldStyle(.roundedBorder)
            .onSubmit(applyEdit)
            if !revisionText.isEmpty, Revision.parse(revisionText) == nil {
                Text("Use -, a letter (A–ZZ), a number (0–999) or a stage code such as P2 or C01.")
                    .font(.callout).foregroundStyle(.red)
            }
            HStack {
                Button("Remove from Set", role: .destructive) { session.remove(row, against: register) }
                Spacer()
                Button("Apply", action: applyEdit).disabled(!editChanged(row))
                if row.finding.severity == .review, !row.acknowledged {
                    Button("Accept") { session.acknowledge(row) }
                        .help("Issue this file as it is. The finding is recorded in the register.")
                }
            }
        }
    }

    private func applyEdit() {
        guard let row = line.draftRow, editChanged(row) else { return }
        session.edit(row, number: numberText, revisionText: revisionText, against: register)
    }

    private func editChanged(_ row: DraftRow) -> Bool {
        numberText.trimmingCharacters(in: .whitespaces).uppercased() != (row.number ?? "")
            || revisionText.trimmingCharacters(in: .whitespaces).uppercased() != (row.revision?.text ?? "")
    }

    private func explanation(_ finding: Finding) -> String {
        switch finding {
        case .new: "First issue of this sheet."
        case .revised: "The revision moved forward and the file is different."
        case .reissued: "Same revision, byte-for-byte the same file as last time."
        case .changedWithoutRevision: "The file is different from the one last issued at this revision. Bump the revision, or accept if the change does not need one."
        case .identicalButRevised: "The revision moved forward but the file is byte-for-byte the one already issued. The new revision may not have been exported."
        case .schemeChanged: "The revision changed style (for example letters to numbers). Accept if that is intended."
        case .revisionUnconfirmed: "The filename has a single letter or number before the title, which may be a word rather than a revision. Accept if it is the revision, or correct it."
        case .revisionBackwards: "This revision is older than the one already issued. Correct the revision or remove the file."
        case .duplicateInSet: "Two files in this set claim the same sheet number. Remove one or correct its number."
        case .missingNumber: "Type the sheet number, or remove the file if it is not a drawing."
        case .missingRevision: "Type the revision shown in the title block."
        }
    }

    @ViewBuilder private var history: some View {
        if let number = line.number {
            let entries = register.issues.compactMap { issue in issue.entry(for: number).map { (issue, $0) } }
            if !entries.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("History").font(.headline).padding(.top, 4)
                    ForEach(entries.reversed(), id: \.0.id) { issue, entry in
                        HStack(alignment: .firstTextBaseline) {
                            Text(entry.revision.text).font(.body.monospacedDigit().weight(.semibold)).frame(width: 34, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(RegisterExport.dateText(issue.date))\(issue.purpose.isEmpty ? "" : " · \(issue.purpose)")")
                                Text(entry.filename).font(.caption.monospaced()).foregroundStyle(.secondary)
                                    .lineLimit(1).truncationMode(.middle)
                                if let accepted = entry.acknowledgedFinding {
                                    Label("Accepted: \(accepted)", systemImage: "exclamationmark.triangle")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                        }
                        .contextMenu { Button("Export Transmittal…") { onExportTransmittal(issue.id) } }
                    }
                }
            }
        }
    }
}
