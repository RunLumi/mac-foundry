import FoundryCore
import SwiftUI
import FoundryUI
import FoundryInvoice

/// One row of the centre table.
struct EntryRow: Identifiable {
    let entry: TimeEntry
    let billedOn: String?
    var id: String { entry.id }
}

/// Centre column: the selected client's entries in the date range, with include checkboxes.
/// Rows can be selected; Space and the context menu include or exclude the selection.
/// The search field narrows the rows; the invoice draft is never affected by it.
struct EntryLedger: View {
    @Bindable var model: BillableModel
    @FocusState private var searchFocused: Bool

    var rows: [EntryRow] {
        let billed = model.billedOn
        return model.searchedEntries.map { EntryRow(entry: $0, billedOn: billed[$0.id]) }
    }

    var body: some View {
        let rows = rows
        VStack(spacing: 0) {
            header(rows)
            if rows.isEmpty && model.isJournalSearchActive {
                noMatches
            } else {
                table(rows)
            }
        }
        .searchable(text: $model.journalSearch, placement: .toolbar, prompt: Text("Search entries"))
        .searchFocused($searchFocused)
        .onChange(of: model.findEntriesRequested, initial: true) { _, requested in
            guard requested else { return }
            searchFocused = true
            model.findEntriesRequested = false
        }
    }

    private func table(_ rows: [EntryRow]) -> some View {
        Table(rows, selection: $model.journalSelection) {
            TableColumn("Bill") { row in
                Toggle("Include", isOn: include(row.id)).labelsHidden()
                    .accessibilityLabel("Include \(row.entry.description.isEmpty ? row.entry.project : row.entry.description), \(Ledger.day(row.entry.date))")
            }
            .width(34)
            TableColumn("Date") { row in Text(Ledger.day(row.entry.date)).font(Ledger.smallFigure) }
                .width(min: 86, ideal: 96)
            TableColumn("Project") { row in Text(row.entry.project.isEmpty ? "—" : row.entry.project) }
                .width(min: 80, ideal: 120)
            TableColumn("Description") { row in Text(row.entry.description).help(row.entry.description) }
            TableColumn("Time") { row in
                Text(Ledger.hours(row.entry.seconds)).font(Ledger.smallFigure).frame(maxWidth: .infinity, alignment: .trailing)
            }
            .width(56)
            TableColumn("Ledger") { row in status(row) }.width(min: 90, ideal: 130)
        }
        .tableStyle(.inset(alternatesRowBackgrounds: false))
        .scrollContentBackground(.hidden)
        .background(Ledger.paper)
        .contextMenu(forSelectionType: String.self) { ids in
            Button("Include Selected") { journal(ids, model.includeSelected) }
            Button("Exclude Selected") { journal(ids, model.excludeSelected) }
            Divider()
            Button("Exclude Already Billed") { model.excludeBilledVisible() }
        }
        .onKeyPress(.space) {
            guard model.hasVisibleSelection else { return .ignored }
            model.toggleSelected()
            return .handled
        }
    }

    /// Shown in place of the table when a search matches nothing.
    private var noMatches: some View {
        VStack(spacing: 12) {
            Text("No entries match “\(model.journalSearch.trimmingCharacters(in: .whitespacesAndNewlines))”")
                .font(Ledger.subheading)
                .multilineTextAlignment(.center)
            Button("Clear Search") { model.journalSearch = "" }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Ledger.paper)
    }

    private func header(_ rows: [EntryRow]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Picker("Period", selection: Binding(get: { model.currentPreset }, set: { model.applyPeriod($0) })) {
                    ForEach(PeriodPreset.allCases) { Text($0.label).tag($0) }
                }
                .fixedSize()
                DatePicker("From",selection: $model.periodFrom, displayedComponents: .date).fixedSize()
                DatePicker("To", selection: $model.periodTo, in: model.periodFrom..., displayedComponents: .date).fixedSize()
                Spacer()
                Button("Include All") { model.includeAllVisible() }
                Button("Exclude Billed") { model.excludeBilledVisible() }
                    .disabled(!model.hasBilledVisible)
            }
            let included = rows.filter { !model.excluded.contains($0.id) }
            let billedIncluded = included.filter { $0.billedOn != nil }.count
            HStack {
                countLine(rows: rows, included: included)
                    .font(Ledger.smallFigure).foregroundStyle(.foundrySecondary)
                if billedIncluded > 0 {
                    Label {
                        Text(BillableCount.includedBilled(billedIncluded))
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                    }
                    .font(.callout)
                }
            }
        }
        .padding(12)
        .background(Ledger.paper)
        .overlay(alignment: .bottom) { LedgerRule() }
    }

    /// "2 shown of 4 entries ·" is prefixed while a search is active; the rest of the line is unchanged.
    /// Built from Text literals so every phrase stays localizable.
    private func countLine(rows: [EntryRow], included: [EntryRow]) -> Text {
        let tracked = Ledger.hours(included.reduce(0) { $0 + $1.entry.seconds })
        let base = Text("\(included.count) of \(BillableCount.entries(rows.count)) · \(tracked) h tracked")
        guard model.isJournalSearchActive else { return base }
        let total = model.clientEntries(in: model.period).count
        return Text("\(rows.count) shown of \(BillableCount.entries(total)) · ") + base
    }

    @ViewBuilder private func status(_ row: EntryRow) -> some View {
        if let number = row.billedOn {
            Label {
                Text("Billed on \(number)")
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            }
            .font(.caption)
            .accessibilityLabel("Already billed on invoice \(number)")
        } else {
            Text("Unbilled").font(.caption).foregroundStyle(.foundrySecondary)
        }
    }

    private func include(_ id: String) -> Binding<Bool> {
        Binding(get: { !model.excluded.contains(id) },
                set: { model.setIncluded(id, $0) })
    }

    /// Runs a selection intent on the context-menu rows, adopting them as the selection first when there are any.
    private func journal(_ ids: Set<String>, _ action: () -> Void) {
        if !ids.isEmpty { model.journalSelection = ids }
        action()
    }
}
