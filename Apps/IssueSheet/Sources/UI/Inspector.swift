import SwiftUI

/// Trailing inspector: the next issue (counts, what needs a decision, the issue form) and the
/// selected sheet's history.
struct Inspector: View {
    @Bindable var session: IssueSession
    let register: Register
    let lines: [SheetLine]
    let onIssue: () -> Void
    let onExportTransmittal: (UUID) -> Void
    let onRetitle: (String, String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if case .issued(let count, let id) = session.activity, session.draft == nil {
                    IssuedNotice(count: count) { onExportTransmittal(id) }
                }
                if let draft = session.draft {
                    DraftSummary(draft: draft, skipped: session.skipped)
                    IssueForm(session: session, draft: draft, onIssue: onIssue)
                } else if !session.isReading {
                    NextIssueHint()
                }
                if let line = selectedLine {
                    Divider()
                    SelectedLine(session: session, register: register, line: line, onRetitle: onRetitle,
                                 onExportTransmittal: onExportTransmittal)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var selectedLine: SheetLine? {
        guard session.selection.count == 1, let id = session.selection.first else { return nil }
        return lines.first { $0.id == id }
    }
}

private struct NextIssueHint: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Next issue").font(.headline)
            Text("Drop this issue's drawings on the sheet, or choose Add Drawings (⇧⌘O). Issue Sheet reads the sheet number and revision from each filename and checks every file against what you issued before.")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("Files are only read. Nothing is moved, renamed or changed.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }
}

private struct IssuedNotice: View {
    let count: Int
    let onExport: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Issued \(count) \(count == 1 ? "drawing" : "drawings")", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundStyle(.primary)
                .symbolRenderingMode(.multicolor)
            Text("The issue sheet has a new column. Export the transmittal to send with the drawings.")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Export Transmittal…", action: onExport)
        }
    }
}

private struct DraftSummary: View {
    let draft: IssueDraft
    let skipped: [SetScanner.Skipped]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Next issue").font(.headline)
            Text(countsLine).font(.callout.monospacedDigit()).foregroundStyle(.secondary)
            if !draft.notIncluded.isEmpty {
                Text("\(draft.notIncluded.count) registered \(draft.notIncluded.count == 1 ? "sheet is" : "sheets are") not in this set.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            if !skipped.isEmpty {
                DisclosureGroup("\(skipped.count) \(skipped.count == 1 ? "file" : "files") not listed") {
                    ForEach(Array(skipped.enumerated()), id: \.offset) { _, item in
                        LabeledContent(item.filename, value: item.reason).font(.callout)
                    }
                }
            }
        }
    }

    private var countsLine: String {
        let total = draft.rows.count
        let review = draft.rows.filter { $0.finding.severity == .review }.count
        var parts = ["\(total) \(total == 1 ? "drawing" : "drawings")"]
        if draft.blockingCount > 0 { parts.append("\(draft.blockingCount) to fix") }
        if review > 0 { parts.append("\(review) to review") }
        parts.append("\(total - draft.blockingCount - review) ready")
        return parts.joined(separator: " · ")
    }
}

private struct IssueForm: View {
    @Bindable var session: IssueSession
    let draft: IssueDraft
    let onIssue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 8) {
                GridRow {
                    Text("Date").foregroundStyle(.secondary)
                    DatePicker("Date", selection: $session.issueDate, displayedComponents: .date).labelsHidden()
                }
                GridRow {
                    Text("Purpose").foregroundStyle(.secondary)
                    TextField("Purpose", text: $session.purpose, prompt: Text("e.g. For Planning"))
                }
                GridRow {
                    Text("To").foregroundStyle(.secondary)
                    TextField("To", text: $session.recipients, prompt: Text("e.g. Client; Structural engineer"))
                }
            }
            HStack {
                Button("Discard", role: .destructive) { session.discardDraft() }
                Spacer()
                Button("Issue \(draft.rows.count)", action: onIssue)
                    .keyboardShortcut(.return, modifiers: .command)
                    .buttonStyle(.borderedProminent)
                    .tint(SheetStyle.ink)
                    .disabled(!draft.canIssue || session.isReading)
            }
            if !draft.canIssue, !draft.rows.isEmpty {
                Text(blockedReason).font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .textFieldStyle(.roundedBorder)
    }

    private var blockedReason: String {
        if draft.blockingCount > 0 {
            return "Fix \(draft.blockingCount) \(draft.blockingCount == 1 ? "drawing" : "drawings") marked ✕ first: give it a sheet number and revision, or remove it from the set."
        }
        return "Review \(draft.unacknowledgedCount) \(draft.unacknowledgedCount == 1 ? "finding" : "findings") marked ⚠ and accept or correct each one."
    }
}
