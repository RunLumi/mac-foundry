import SwiftUI
import FoundryUI
import FoundryInvoice

/// Shows detected column roles, the preset, the date-order question and every row problem
/// before anything is imported. The user can reassign any column.
struct MappingSheet: View {
    @Bindable var model: BillableModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if let pending = model.pending {
            let preview = model.preview(pending)
            VStack(alignment: .leading, spacing: 12) {
                Text("Map columns · \(pending.fileName)").font(Ledger.heading).foregroundStyle(Ledger.ink)
                Text(pending.mapping.presetName.map { String(localized: "Recognized as \($0). Header names are a best-effort guess; check each column.") }
                     ?? String(localized: "No known export format recognized. Check each column."))
                    .foregroundStyle(.foundrySecondary)
                HStack(alignment: .top, spacing: 20) {
                    roleGrid(pending).frame(width: 330)
                    problems(preview).frame(maxWidth: .infinity)
                }
                dateOrder(pending)
                footer(pending, preview)
            }
            .padding(20)
            .frame(minWidth: 760, minHeight: 520)
        }
    }

    private func roleGrid(_ pending: PendingImport) -> some View {
        Grid(alignment: .leading, verticalSpacing: 6) {
            ForEach(ColumnRole.allCases) { role in
                GridRow {
                    Text(role.label).gridColumnAlignment(.trailing)
                    Picker(role.label, selection: column(role)) {
                        Text("Not mapped").tag(Int?.none)
                        ForEach(Array(pending.table.headers.enumerated()), id: \.offset) { index, header in
                            Text(header.isEmpty ? String(localized: "Column \(index + 1)") : header).tag(Int?.some(index))
                        }
                    }
                    .labelsHidden()
                }
            }
        }
    }

    private func column(_ role: ColumnRole) -> Binding<Int?> {
        Binding(get: { model.pending?.mapping[role] },
                set: { value in
                    guard let current = model.pending else { return }
                    model.pending?.mapping = current.mapping.assigning(role, to: value)
                })
    }

    private func dateOrder(_ pending: PendingImport) -> some View {
        let report = TimeImporter.dateReport(pending.table, mapping: pending.mapping)
        return HStack {
            Picker("Numeric dates", selection: Binding(get: { model.pending?.dateOrder }, set: { model.pending?.dateOrder = $0 })) {
                Text("Not chosen").tag(DateOrder?.none)
                ForEach(DateOrder.allCases, id: \.self) { Text($0.label).tag(DateOrder?.some($0)) }
            }
            .frame(width: 320)
            // Orange marks the symbol only: orange text is too faint to read on the light sheet.
            Label {
                Text(report.summary)
                    .foregroundStyle(report.needsChoice && pending.dateOrder == nil
                                     ? AnyShapeStyle(.primary) : AnyShapeStyle(.foundrySecondary))
            } icon: {
                Image(systemName: report.needsChoice || report.isMixed ? "calendar.badge.exclamationmark" : "calendar")
                    .foregroundStyle(report.needsChoice && pending.dateOrder == nil
                                     ? AnyShapeStyle(.orange) : AnyShapeStyle(.foundrySecondary))
            }
        }
    }

    @ViewBuilder private func problems(_ preview: Result<ImportResult, Error>) -> some View {
        switch preview {
        case .failure(let failure):
            Label(failure.localizedDescription, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange)
        case .success(let result):
            VStack(alignment: .leading, spacing: 6) {
                Text(result.summary).font(Ledger.smallFigure)
                ForEach(result.notices, id: \.self) { Label($0, systemImage: "info.circle").font(.callout) }
                List(result.issues.prefix(500)) { issue in
                    Label(issue.message, systemImage: issue.severity == .skipped ? "xmark.circle" : "exclamationmark.circle")
                        .foregroundStyle(issue.severity == .skipped ? AnyShapeStyle(.primary) : AnyShapeStyle(.foundrySecondary))
                        .font(.callout)
                }
                .overlay { if result.issues.isEmpty { Text("Every row was read.").foregroundStyle(.foundrySecondary) } }
                if result.issues.count > 500 { Text("Showing the first 500 of \(result.issues.count) problems.").font(.caption) }
            }
        }
    }

    private func footer(_ pending: PendingImport, _ preview: Result<ImportResult, Error>) -> some View {
        HStack {
            ProductNotice(String(localized: "The file is read on this Mac and is not changed or uploaded."))
            Button("Cancel", role: .cancel) { model.pending = nil }.keyboardShortcut(.cancelAction)
            if case .success(let result) = preview {
                Button("Import \(result.entries.count) Entries") { model.accept(result, from: pending) }
                    .keyboardShortcut(.defaultAction).disabled(result.entries.isEmpty)
            }
        }
    }
}
