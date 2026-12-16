import SwiftUI
import FoundryUI
import FoundryInvoice

/// Right column: invoice controls above a live ledger sheet of lines and totals.
struct InvoicePreview: View {
    @Bindable var model: BillableModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                InvoiceControls(model: model)
                LedgerRule()
                switch model.draft {
                case .success(let draft): LedgerSheet(model: model, draft: draft)
                case .failure(let failure): emptySheet(failure)
                }
                if let issued = model.lastIssuedNumber { issuedPanel(issued) }
                notices
            }
            .padding(16)
        }
        .background(Ledger.paper)
    }

    private func emptySheet(_ failure: Error) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Invoice preview").font(Ledger.heading).foregroundStyle(Ledger.ink)
            Text(model.selectedClient == nil ? String(localized: "Import a time export and choose a client.") : failure.localizedDescription)
                .foregroundStyle(.foundrySecondary)
        }
    }

    private func issuedPanel(_ number: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("\(number) is in the ledger", systemImage: "checkmark.seal.fill").foregroundStyle(Ledger.ink)
            HStack {
                Button("Lines CSV…") { model.exportLines() }
                Button("JSON Snapshot…") { model.exportSnapshot() }
            }
            .controlSize(.small)
            if model.canRevealSavedPDF {
                HStack {
                    Button("Show in Finder", systemImage: "folder") { model.revealSavedPDF() }
                        .help(String(localized: "Show the saved invoice PDF in Finder"))
                    Button("Open PDF", systemImage: "doc.richtext") { model.openSavedPDF() }
                        .help(String(localized: "Open the saved invoice PDF"))
                }
                .controlSize(.small)
            }
        }
    }

    private var notices: some View {
        VStack(alignment: .leading, spacing: 4) {
            ProductNotice(String(localized: "Not tax or legal advice. Check what an invoice must contain in your jurisdiction (tax IDs, VAT wording, numbering)."))
            ProductNotice(String(localized: "Billable does not track time. It bills the hours in the export you import."))
        }
    }
}

/// Rounding, grouping, rates, discount and tax. Every change recomputes the sheet below.
struct InvoiceControls: View {
    @Bindable var model: BillableModel

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 8) {
            GridRow {
                Text("Rounding").gridColumnAlignment(.trailing)
                HStack {
                    Picker("Increment", selection: $model.rounding.increment) {
                        ForEach(RoundingRule.Increment.allCases, id: \.self) { Text($0.label).tag($0) }
                    }
                    Picker("Direction", selection: $model.rounding.direction) {
                        ForEach(RoundingRule.Direction.allCases, id: \.self) { Text($0.label).tag($0) }
                    }
                    .disabled(model.rounding.increment == .none)
                }
                .labelsHidden()
            }
            GridRow {
                Text("Apply")
                Picker("Rounding scope", selection: $model.rounding.scope) {
                    ForEach(RoundingRule.Scope.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented).labelsHidden().disabled(model.rounding.increment == .none)
            }
            GridRow {
                Text("Lines")
                Picker("Grouping", selection: $model.grouping) {
                    ForEach(LineGrouping.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                .labelsHidden()
            }
            moneyRows
        }
        .font(.callout)
    }

    /// Discount, tax and CSV-rate rows.
    @ViewBuilder private var moneyRows: some View {
            GridRow {
                Text("Discount")
                HStack {
                    Picker("Discount type", selection: $model.discountKind) {
                        ForEach(DiscountKind.allCases) { Text($0.label).tag($0) }
                    }
                    .labelsHidden().frame(width: 100)
                    TextField(model.discountKind == .percent ? "%" : "Amount", text: $model.discountText)
                        .disabled(model.discountKind == .none).frame(width: 90)
                        .accessibilityLabel("Discount value")
                }
            }
            GridRow {
                Toggle("Tax", isOn: $model.taxEnabled)
                HStack {
                    TextField("Label", text: $model.taxLabel).frame(width: 90).accessibilityLabel("Tax label")
                    TextField("%", text: $model.taxPercentText).frame(width: 60).accessibilityLabel("Tax percent")
                    Text("%")
                }
                .disabled(!model.taxEnabled)
            }
            GridRow {
                Color.clear.frame(width: 1, height: 1)
                Toggle("Use rates from the CSV when present", isOn: $model.useCSVRates)
            }
    }
}
