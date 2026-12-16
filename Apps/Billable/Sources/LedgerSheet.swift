import SwiftUI
import FoundryUI
import FoundryInvoice

/// The live invoice as a ledger page: ruled lines, tabular figures, a single rule above the
/// totals and a double rule under the total due.
struct LedgerSheet: View {
    let model: BillableModel
    let draft: InvoiceDraft
    var currency: CurrencyFormat { draft.request.currency }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Invoice").font(Ledger.heading).foregroundStyle(Ledger.ink).accessibilityAddTraits(.isHeader)
                Spacer()
                Text("next: \(model.previewNumber(on: DayDate(Date())))").font(Ledger.smallFigure).foregroundStyle(.foundrySecondary)
            }
            Text(draft.request.client).font(Ledger.subheading).accessibilityAddTraits(.isHeader)
            columnHeader
            ForEach(draft.lines) { line in
                LineRow(line: line, currency: currency)
                LedgerRule()
            }
            totals
            rounding
            if let warning = model.doubleBilling?.warning {
                Label {
                    Text(String(localized: "\(warning) Issuing will ask you to confirm."))
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                }
                .font(.callout)
            }
            ForEach(draft.notices, id: \.self) { notice in
                Label(notice, systemImage: "exclamationmark.circle").font(.callout).foregroundStyle(.foundrySecondary)
            }
        }
    }

    private var columnHeader: some View {
        HStack {
            Text("Description")
            Spacer()
            Text("Hours").frame(width: 56, alignment: .trailing)
            Text("Rate").frame(width: 72, alignment: .trailing)
            Text("Amount").frame(width: 88, alignment: .trailing)
        }
        .font(Ledger.columnLabel).foregroundStyle(.foundrySecondary)
        .overlay(alignment: .bottom) { LedgerRule(color: Ledger.ink).offset(y: 4) }
        .padding(.bottom, 4)
        .accessibilityHidden(true)
    }

    private var totals: some View {
        let t = draft.totals
        let summary = LedgerAccessibility.totalsSummary(
            subtotal: currency.format(t.subtotal),
            discount: t.discount > 0 ? currency.format(t.discount) : nil,
            taxTitle: draft.request.tax?.title,
            tax: draft.request.tax == nil ? nil : currency.format(t.tax),
            total: currency.format(t.total))
        return VStack(alignment: .trailing, spacing: 5) {
            FigureRow(label: String(localized: "Subtotal"), value: currency.format(t.subtotal))
            if t.discount > 0 { FigureRow(label: String(localized: "Discount"), value: "−" + currency.format(t.discount)) }
            if let tax = draft.request.tax {
                if t.discount > 0 { FigureRow(label: String(localized: "Taxable amount"), value: currency.format(t.taxable)) }
                FigureRow(label: tax.title, value: currency.format(t.tax))
            }
            LedgerRule(color: Ledger.ink)
            FigureRow(label: String(localized: "Total due"), value: currency.format(t.total), emphasized: true)
            LedgerRule(double: true, color: Ledger.ink).frame(width: 140)
        }
        .padding(.leading, 60)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary)
    }

    /// The rounding difference, always shown explicitly.
    private var rounding: some View {
        let t = draft.totals
        return VStack(alignment: .leading, spacing: 3) {
            Text(draft.request.rounding.summary)
            Text("Tracked \(Ledger.hours(t.trackedSeconds)) h · billed \(Ledger.hours(t.billedSeconds)) h · rounding \(Ledger.signedHours(t.roundingSeconds)) h = \(t.roundingAmount >= 0 ? "+" : "")\(currency.format(t.roundingAmount))")
                .font(Ledger.smallFigure)
        }
        .font(.callout).foregroundStyle(.foundrySecondary)
        .accessibilityElement(children: .combine)
    }
}

private struct LineRow: View {
    let line: InvoiceLine
    let currency: CurrencyFormat

    /// " · rounding +0:15" for a line whose hours were rounded; empty otherwise.
    private var roundingNote: String {
        line.roundingSeconds != 0 ? String(localized: " · rounding \(Ledger.signedHours(line.roundingSeconds))") : ""
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 1) {
                Text(line.title).lineLimit(3)
                Text("\(line.detail) · \(line.rateSource.label)\(roundingNote)")
                    .font(.caption).foregroundStyle(.foundrySecondary)
            }
            Spacer(minLength: 6)
            Text(currency.formatHours(line.hours)).frame(width: 56, alignment: .trailing)
            Text(currency.format(line.rate)).frame(width: 72, alignment: .trailing)
            Text(currency.format(line.amount)).frame(width: 88, alignment: .trailing)
        }
        .font(Ledger.figure)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(line.title): \(currency.formatHours(line.hours)) hours at \(currency.format(line.rate)), \(currency.format(line.amount))")
    }
}
