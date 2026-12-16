import FoundryCore
import SwiftUI
import FoundryUI
import FoundryInvoice

/// Left column: clients with their unbilled hours and amount at the current invoice settings, before discount and tax.
struct ClientColumn: View {
    @Bindable var model: BillableModel

    var body: some View {
        List(selection: Binding(get: { model.selectedClient }, set: { model.select($0) })) {
            if let imported = model.imported {
                Section {
                    ForEach(model.clients) { client in
                        ClientRow(client: client, currency: model.currency).tag(client.name)
                    }
                } header: {
                    Text("Unbilled").font(Ledger.columnLabel).accessibilityAddTraits(.isHeader)
                } footer: {
                    Text("\(model.sourceName) · \(BillableCount.entries(imported.entries.count)). Amounts use the current invoice settings, before discount and tax.")
                        .font(.caption).foregroundStyle(.foundrySecondary)
                }
            }
            if !model.store.ledger.isEmpty {
                Section {
                    ForEach(model.store.ledger.suffix(8).reversed()) { issued in
                        IssuedRow(issued: issued)
                    }
                } header: {
                    Text("Issued (\(model.store.ledger.count))").font(Ledger.columnLabel).accessibilityAddTraits(.isHeader)
                }
                .selectionDisabled()
            }
        }
        .overlay {
            if model.imported == nil && model.store.ledger.isEmpty {
                Text("No clients yet").foregroundStyle(.foundrySecondary)
            }
        }
    }
}

private struct ClientRow: View {
    let client: BillableModel.ClientSummary
    let currency: CurrencyFormat

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(client.name).lineLimit(2)
            HStack {
                Text(String(localized: "\(Ledger.hours(client.unbilledSeconds)) h")).font(Ledger.smallFigure)
                Spacer()
                Text(currency.format(client.unbilledAmount)).font(Ledger.smallFigure)
            }
            .foregroundStyle(.foundrySecondary)
            if client.billedEntries > 0 {
                Label("\(client.billedEntries) already billed", systemImage: "checkmark.seal")
                    .font(.caption).foregroundStyle(.foundrySecondary)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(LedgerAccessibility.clientRow(name: client.name, unbilledSeconds: client.unbilledSeconds,
                                                          amount: currency.format(client.unbilledAmount),
                                                          billedEntries: client.billedEntries))
    }
}

private struct IssuedRow: View {
    let issued: IssuedInvoice

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(issued.number).font(Ledger.smallFigure)
            Text("\(issued.client) · \(DecimalMath.plain(issued.total)) \(issued.currencyCode) · \(issued.issueDate.iso)")
                .font(.caption).foregroundStyle(.foundrySecondary).lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(LedgerAccessibility.issuedRow(issued))
    }
}
