import SwiftUI
import FoundryUI
import FoundryInvoice

/// Confirms the number, dates and client address. Already-billed entries need an explicit tick.
struct IssueSheet: View {
    @Bindable var model: BillableModel
    @State private var issueDate = Date()
    @State private var address = ""
    @State private var acknowledged = false

    var body: some View {
        let day = DayDate(issueDate)
        let check = model.doubleBilling
        VStack(alignment: .leading, spacing: 14) {
            Text("Issue invoice").font(Ledger.heading).foregroundStyle(Ledger.ink)
            if case .success(let draft) = model.draft {
                summary(draft, day: day)
            }
            Text("Client billing address").font(.callout.weight(.semibold))
            TextEditor(text: $address).font(.body).frame(height: 80)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Ledger.rule))
                .accessibilityLabel("Client billing address")
            if model.store.profile.isEmpty {
                Label {
                    Text("Your business name is empty. Add your details in Settings (⌘,).")
                } icon: {
                    Image(systemName: "exclamationmark.circle").foregroundStyle(.orange)
                }
            }
            if let warning = check?.warning {
                Label {
                    Text(warning)
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                }
                Toggle("I mean to bill these entries again", isOn: $acknowledged)
            }
            ProductNotice(String(localized: "The number is recorded in the ledger only after the PDF is saved. Not tax or legal advice."))
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { model.issuing = false }.keyboardShortcut(.cancelAction)
                Button("Issue and Save PDF…") {
                    model.issue(on: day, clientAddress: address, acknowledgeRebilling: acknowledged)
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!(check?.isClear ?? false) && !acknowledged)
            }
        }
        .padding(20)
        .frame(width: 480)
        .onAppear { address = model.selectedClient.flatMap { model.store.clientAddresses[$0] } ?? "" }
    }

    private func summary(_ draft: InvoiceDraft, day: DayDate) -> some View {
        let terms = model.store.preferences.paymentTermsDays
        return Grid(alignment: .leading, verticalSpacing: 6) {
            GridRow { Text("Number"); Text(model.previewNumber(on: day)).font(Ledger.figure) }
            GridRow {
                Text("Issue date")
                DatePicker("Issue date", selection: $issueDate, displayedComponents: .date).labelsHidden()
            }
            GridRow { Text("Due"); Text("\(Ledger.day(day.adding(days: terms))) (\(terms) days)").font(Ledger.figure) }
            GridRow { Text("Client"); Text(draft.request.client) }
            GridRow {
                Text("Total")
                Text(draft.request.currency.format(draft.totals.total)).font(Ledger.total).foregroundStyle(Ledger.ink)
            }
        }
    }
}
