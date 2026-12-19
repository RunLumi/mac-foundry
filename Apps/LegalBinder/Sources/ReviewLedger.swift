import FoundryCore
import SwiftUI
import FoundryUI
import FoundryDocuments
import UniformTypeIdentifiers

/// Page-linked review ledger plus the export plan. Building waits until every finding is reviewed.
struct ReviewLedger: View {
    @Bindable var model: BinderModel
    @State private var logExporting = false
    @State private var logDocument: ExportDocument?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            findings
            Divider()
            ExportPlan(model: model).padding(14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.background.secondary)
        .fileExporter(isPresented: $logExporting, document: logDocument, contentType: .commaSeparatedText,
                      defaultFilename: ReviewLog.defaultFileName(prefix: model.prefixValid ? model.prefix : "Binder")) { result in
            if case .failure(let failure) = result { model.error = failure.localizedDescription }
        }
    }

    @ViewBuilder private var findings: some View {
        Text("Review ledger").font(.headline).padding([.horizontal, .top], 14)
        Text(model.ledgerStatus).font(.caption).foregroundStyle(.foundrySecondary).fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14).padding(.bottom, 6)
        if model.scanned && !model.findings.isEmpty {
            Button {
                logDocument = ExportDocument(data: Data(ReviewLog.csv(rows: ReviewLog.rows(for: model)).utf8))
                logExporting = true
            } label: {
                Label("Export Review Log…", systemImage: "list.bullet.rectangle")
            }
            .controlSize(.small)
            .disabled(model.busy)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14).padding(.bottom, 6)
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
            .accessibilityLabel(reviewed ? String(localized: "Reviewed") : String(localized: "Not reviewed"))
            .accessibilityHint(reviewed ? String(localized: "Marks this item not reviewed") : String(localized: "Marks this item reviewed"))
            .accessibilityAddTraits(.isToggle)
            Button(action: jump) {
                VStack(alignment: .leading, spacing: 2) {
                    Label(finding.kind.title,
                          systemImage: finding.kind == .noText ? "doc.questionmark" : "exclamationmark.magnifyingglass")
                    Text("\(exhibitName) · page \(finding.page)")
                        .font(.caption).foregroundStyle(.foundrySecondary).lineLimit(1)
                    if reviewed {
                        Text("Reviewed").font(.caption2).foregroundStyle(.foundrySecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AccessibilityText.findingRow(kind: finding.kind.title,
                                                             exhibitName: exhibitName,
                                                             page: finding.page, reviewed: reviewed))
            .accessibilityHint("Shows this page")
        }
        .opacity(reviewed ? 0.55 : 1)
    }

    private var exhibitName: String { exhibit?.name ?? String(localized: "Exhibit") }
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
            Text(model.planSummary).font(.callout).monospacedDigit().fixedSize(horizontal: false, vertical: true)
            if let record = model.lastExport {
                HStack(alignment: .firstTextBaseline) {
                    Image(systemName: record.matches ? "doc.text" : "exclamationmark.triangle")
                    Text(record.summary).font(.caption).monospacedDigit()
                        .foregroundStyle(record.matches ? Color.secondary : Color.red)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Show in Finder") { model.revealLastExport() }.controlSize(.small)
                }
                .accessibilityElement(children: .contain)
            }
            if !model.prefixValid { Text("Prefix: 1–24 letters, digits, - or _.").font(.caption).foregroundStyle(.red) }
            Toggle("I reviewed the pages. Text flags are incomplete, scanned pages need OCR, and the output is NOT redacted.",
                   isOn: $model.acknowledged)
                .font(.caption).fixedSize(horizontal: false, vertical: true)
                .disabled(!model.scanned || model.openFindings > 0)
            ProductNotice(String(localized: "Pages are redrawn: form fields, annotations, links and signatures are not kept."))
                .fixedSize(horizontal: false, vertical: true)
            Button { model.build() } label: {
                Label("Build Exhibit PDF", systemImage: "doc.on.doc").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent).controlSize(.large).disabled(!model.canBuild)
        }
        .disabled(model.busy)
    }
}
