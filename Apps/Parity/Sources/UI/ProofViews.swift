import SwiftUI

/// Every check, grouped by severity, with its open count. A check with nothing to report shows a
/// checkmark, so the translator sees what was checked as well as what failed.
struct ChecksColumn: View {
    @Bindable var session: ProofSession

    var body: some View {
        List(selection: Binding(get: { session.filter }, set: { session.filter = $0 ?? .all })) {
            Label {
                HStack { Text("All Open Findings"); Spacer(); count(session.findings.count - session.dismissedCount) }
            } icon: { Image(systemName: "tray.full") }
            .tag(FindingFilter.all)

            ForEach(Severity.allCases, id: \.self) { severity in
                Section(severity.title) {
                    ForEach(CheckKind.allCases.filter { $0.severity == severity }, id: \.self) { kind in
                        row(kind).tag(FindingFilter.kind(kind))
                    }
                }
            }
            Section("Reviewed") {
                Label {
                    HStack { Text("Not an Error"); Spacer(); count(session.dismissedCount) }
                } icon: { Image(systemName: "checkmark.circle") }
                .tag(FindingFilter.dismissed)
            }
        }
        .listStyle(.sidebar)
        .accessibilityLabel("Checks")
    }

    private func row(_ kind: CheckKind) -> some View {
        let open = session.openCount(kind)
        return Label {
            HStack {
                Text(kind.title).lineLimit(1)
                Spacer()
                if session.result == nil { EmptyView() } else if kind == .glossary, session.glossary == nil {
                    Text("No glossary").font(.caption).foregroundStyle(.secondary)
                } else if open == 0 {
                    Image(systemName: "checkmark").foregroundStyle(.secondary).accessibilityHidden(true)
                } else { count(open) }
            }
        } icon: {
            Image(systemName: kind.symbol).foregroundStyle(open > 0 ? ParityStyle.tint(kind.severity) : .secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(kind == .glossary && session.glossary == nil ? "\(kind.title), not checked: no glossary"
                            : "\(kind.title), \(open == 0 ? "no findings" : "\(open) open")")
    }

    private func count(_ value: Int) -> some View {
        Text(value.formatted()).monospacedDigit().foregroundStyle(.secondary)
    }
}

/// The galley: each flagged segment as source over target, with the problem marked in place.
struct ProofSheet: View {
    @Bindable var session: ProofSession

    var body: some View {
        let visible = session.visibleFindings
        ScrollViewReader { proxy in
            List(selection: $session.selection) {
                ForEach(groupedFileNames(visible), id: \.self) { name in
                    Section {
                        ForEach(visible.filter { $0.segment.fileName == name }) { finding in
                            FindingRow(finding: finding, file: session.file(named: name),
                                       dismissed: session.isDismissed(finding.id),
                                       toggle: { session.toggleDismissed(finding.id) })
                                .tag(finding.id)
                                .id(finding.id)
                        }
                    } header: {
                        fileHeader(name)
                    }
                }
            }
            .listStyle(.inset)
            .overlay { if visible.isEmpty { emptyFilter } }
            .onKeyPress(.space) {
                guard let id = session.selection else { return .ignored }
                session.toggleDismissed(id)
                return .handled
            }
            .onChange(of: session.selection) { _, id in
                guard let id else { return }
                withAnimation(.snappy(duration: 0.18)) { proxy.scrollTo(id) }
            }
            .accessibilityLabel("Findings")
        }
    }

    private func groupedFileNames(_ findings: [Finding]) -> [String] {
        var names: [String] = []
        for finding in findings where !names.contains(finding.segment.fileName) { names.append(finding.segment.fileName) }
        return names
    }

    private func fileHeader(_ name: String) -> some View {
        let file = session.file(named: name)
        return HStack(spacing: 6) {
            Image(systemName: "doc.text").accessibilityHidden(true)
            Text(name).fontWeight(.semibold)
            if let file {
                Text("\(file.sourceLanguage) → \(file.targetLanguage) · \(file.segments.count) segments")
                    .foregroundStyle(.secondary)
            }
        }
        .font(.callout)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var emptyFilter: some View {
        if session.isChecking && session.result == nil {
            ProgressView("Reading files…")
        } else {
            switch session.filter {
            case .dismissed:
                ContentUnavailableView("Nothing Marked", systemImage: "checkmark.circle",
                                       description: Text("Findings you mark as not an error (⌘K or Space) are kept here."))
            case .kind(let kind):
                ContentUnavailableView("No \(kind.title) Findings", systemImage: "checkmark",
                                       description: Text("This check found nothing open in these files."))
            case .all:
                ContentUnavailableView("Nothing to Fix", systemImage: "checkmark.seal",
                                       description: Text("Every check passed or was reviewed. Export the QA report to send with the delivery."))
            }
        }
    }
}

/// One flagged segment: what is wrong, the source and target on a language rail, and the action.
struct FindingRow: View {
    var finding: Finding
    var file: BilingualFile?
    var dismissed: Bool
    var toggle: () -> Void

    var body: some View {
        let tint = ParityStyle.tint(finding.severity)
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: ParityStyle.symbol(finding.severity))
                .foregroundStyle(dismissed ? .secondary : tint)
                .frame(width: 16)
                .accessibilityLabel(finding.severity.title)
            VStack(alignment: .leading, spacing: ParityStyle.rowSpacing) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(finding.kind.title).font(.callout.weight(.semibold))
                    Text("Segment \(finding.segment.label)").font(.callout).monospacedDigit().foregroundStyle(.secondary)
                    Spacer(minLength: 8)
                    Button(dismissed ? "Restore" : "Not an Error", action: toggle)
                        .buttonStyle(.borderless)
                        .font(.callout)
                        .help(dismissed ? "Put this finding back on the sheet" : "Mark as reviewed and keep it out of the open count (⌘K)")
                }
                line(ParityStyle.languageLabel(file?.sourceLanguage ?? "", fallback: "SRC"),
                     ParityStyle.marked(finding.segment.source.display, marks: finding.sourceMarks, tint: tint))
                if let target = finding.segment.target, !target.isBlank {
                    line(ParityStyle.languageLabel(file?.targetLanguage ?? "", fallback: "TGT"),
                         ParityStyle.marked(target.display, marks: finding.targetMarks, tint: tint))
                } else {
                    line(ParityStyle.languageLabel(file?.targetLanguage ?? "", fallback: "TGT"),
                         AttributedString("No translation"), placeholder: true)
                }
                Text(finding.detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            .opacity(dismissed ? 0.6 : 1)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .accessibilityAction(named: dismissed ? "Restore" : "Mark as not an error", toggle)
    }

    private func line(_ language: String, _ text: AttributedString, placeholder: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(language)
                .font(.caption.monospaced().weight(.semibold))
                .foregroundStyle(ParityStyle.accent)
                .frame(width: ParityStyle.languageColumn, alignment: .leading)
            Text(text)
                .italic(placeholder)
                .foregroundStyle(placeholder ? .secondary : .primary)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// The delivery verdict, always visible: errors block, checks ask for a look, style never blocks.
struct VerdictBar: View {
    @Bindable var session: ProofSession
    var export: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            if let report = session.report {
                let verdict = report.verdict
                Image(systemName: ParityStyle.symbol(verdict.level))
                    .font(.title2)
                    .foregroundStyle(ParityStyle.tint(verdict.level))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verdict.headline).font(.headline)
                    Text(stats(report)).font(.callout).foregroundStyle(.secondary).monospacedDigit()
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(verdict.headline), \(stats(report))")
                .accessibilityIdentifier("verdict")
            } else {
                Text("Reading files…").foregroundStyle(.secondary)
            }
            Spacer(minLength: 12)
            if session.isChecking {
                ProgressView().controlSize(.small)
                Text("Checking…").foregroundStyle(.secondary)
                Button("Cancel") { session.cancel() }
            }
            Button("Export QA Report…", action: export)
                .buttonStyle(.borderedProminent)
                .tint(ParityStyle.buttonFill)
                .disabled(session.result == nil)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.bar)
    }

    private func stats(_ report: QAReport) -> String {
        var parts = ["\(report.result.segmentCount.formatted()) segments", "\(report.result.files.count) \(report.result.files.count == 1 ? "file" : "files")"]
        if report.verdict.level == .blocked, report.verdict.checks > 0 { parts.append("\(report.verdict.checks) to check") }
        if report.verdict.style > 0, report.verdict.level != .clean { parts.append("\(report.verdict.style) style") }
        if let glossary = report.result.glossary { parts.append("\(glossary.entries.count) glossary terms") }
        return parts.joined(separator: " · ")
    }
}

/// First launch: one drop target, one button, and what will happen to the files.
struct EmptyProofView: View {
    var targeted: Bool
    var addFiles: () -> Void
    var openSample: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "doc.on.doc")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(ParityStyle.accent)
                .accessibilityHidden(true)
            Text("Drop bilingual files to proof them")
                .font(.title2.weight(.semibold))
            Text("XLIFF from Trados, memoQ, Phrase, CafeTran, OmegaT and others (.xlf, .xliff, .sdlxliff, .mqxliff). Parity checks numbers, tags, links, untranslated and inconsistent segments, terminology, punctuation and spaces.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 520)
            HStack(spacing: 12) {
                Button("Add Files…", action: addFiles)
                    .buttonStyle(.borderedProminent)
                    .tint(ParityStyle.buttonFill)
                    .keyboardShortcut(.defaultAction)
                Button("Open Sample Project", action: openSample)
            }
            Label("Checked on this Mac. Files are read, never changed or uploaded.", systemImage: "lock")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(targeted ? ParityStyle.accent : Color.secondary.opacity(0.35),
                              style: StrokeStyle(lineWidth: targeted ? 3 : 1.5, dash: [8, 6]))
                .padding(24)
                .accessibilityHidden(true)
        }
    }
}
