import FoundryCore
import SwiftUI
import FoundryUI
import FoundryDocuments

/// Page-linked review ledger plus the export plan. Building waits until every finding is reviewed.
struct ReviewLedger: View {
    @Bindable var model: BinderModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            findings
            Divider()
            ExportPlan(model: model).padding(14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.background.secondary)
    }

    @ViewBuilder private var findings: some View {
        Text("Review ledger").font(.headline).padding([.horizontal, .top], 14)
        Text(status).font(.caption).foregroundStyle(.foundrySecondary).fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14).padding(.bottom, 6)
        if model.scanned && !model.findings.isEmpty {
            List(model.findings) { finding in
                FindingRow(finding: finding, exhibit: model.exhibits.first { $0.id == finding.exhibitID },
                           reviewed: model.reviewed.contains(finding.id),
                           toggle: { model.toggleReviewed(finding) }, jump: { model.jump(to: finding) })
            }
            .listStyle(.inset)
        } else {
            Spacer()
        }
    }

    private var status: String {
        if model.exhibits.isEmpty { return "Add exhibits to begin." }
        if !model.scanned { return "Not scanned. Scan text (⌘R) to list possible identifiers and text-less pages." }
        if model.findings.isEmpty { return "No flags found. That is not assurance: review every page yourself." }
        return "\(model.openFindings) of \(counted(model.findings.count, "item")) still to review · ⌘] next"
    }
}

private struct FindingRow: View {
    let finding: Finding
    let exhibit: Exhibit?
    let reviewed: Bool
    let toggle: () -> Void
    let jump: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            Button(action: toggle) {
                Image(systemName: reviewed ? "checkmark.square.fill" : "square")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(reviewed ? "Mark not reviewed" : "Mark reviewed")
            Button(action: jump) {
                VStack(alignment: .leading, spacing: 2) {
                    Label(finding.kind.rawValue,
                          systemImage: finding.kind == .noText ? "doc.questionmark" : "exclamationmark.magnifyingglass")
                    Text("\(exhibit?.name ?? "Exhibit") · page \(finding.page)")
                        .font(.caption).foregroundStyle(.foundrySecondary).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Shows this page")
        }
        .opacity(reviewed ? 0.55 : 1)
    }
}

private struct ExportPlan: View {
    @Bindable var model: BinderModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Export plan").font(.headline)
            Grid(alignment: .leading, verticalSpacing: 6) {
                GridRow {
                    Text("Bates prefix").foregroundStyle(.foundrySecondary)
                    TextField("Prefix", text: $model.prefix).frame(maxWidth: 120)
                        .onChange(of: model.prefix) { model.invalidateOutput() }
                }
                GridRow {
                    Text("Start at").foregroundStyle(.foundrySecondary)
                    TextField("Start", value: $model.start, format: .number.grouping(.never)).frame(maxWidth: 120)
                        .onChange(of: model.start) { model.invalidateOutput() }
                }
                GridRow {
                    Text("Labels").foregroundStyle(.foundrySecondary)
                    Picker("Labels", selection: $model.options.labelStyle) {
                        Text("A, B, C").tag(ExhibitLabelStyle.letters)
                        Text("1, 2, 3").tag(ExhibitLabelStyle.numbers)
                    }.labelsHidden().pickerStyle(.segmented).frame(maxWidth: 160)
                }
            }
            Toggle("Stamp exhibit label on first pages", isOn: $model.options.labelExhibits)
            Toggle("Index page (not Bates-numbered)", isOn: $model.options.includeIndex)
            Text(summary).font(.callout).monospacedDigit().fixedSize(horizontal: false, vertical: true)
            if !model.prefixValid { Text("Prefix: 1–24 letters, digits, - or _.").font(.caption).foregroundStyle(.red) }
            Toggle("I reviewed the pages. Text flags are incomplete, scanned pages need OCR, and the output is NOT redacted.",
                   isOn: $model.acknowledged)
                .font(.caption).fixedSize(horizontal: false, vertical: true)
                .disabled(!model.scanned || model.openFindings > 0)
            ProductNotice("Pages are redrawn: form fields, annotations, links and signatures are not kept.")
                .fixedSize(horizontal: false, vertical: true)
            Button { model.build() } label: {
                Label("Build Exhibit PDF", systemImage: "doc.on.doc").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent).controlSize(.large).disabled(!model.canBuild)
        }
        .disabled(model.busy)
    }

    private var summary: String {
        guard model.scanned, let first = model.ranges.first, let last = model.ranges.last else {
            return "Scan to plan Bates numbers."
        }
        return "\(counted(model.exhibits.count, "exhibit")) · \(counted(model.totalPages, "page"))\n"
            + BatesNumber.format(prefix: model.prefix, number: first.firstNumber) + " – "
            + BatesNumber.format(prefix: model.prefix, number: last.lastNumber)
    }
}
