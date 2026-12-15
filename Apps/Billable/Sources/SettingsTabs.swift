import SwiftUI
import FoundryUI
import FoundryInvoice

struct ProfileTab: View {
    @Binding var edit: SettingsDraft

    var body: some View {
        Form {
            TextField("Business name", text: $edit.profile.name)
            TextField("Address", text: $edit.profile.address, axis: .vertical).lineLimit(2...5)
            TextField("Tax ID", text: $edit.profile.taxID)
            TextField("Email", text: $edit.profile.email)
            TextField("Payment instructions", text: $edit.profile.paymentInstructions, axis: .vertical).lineLimit(2...6)
            TextField("Footer note", text: $edit.profile.footerNote, axis: .vertical).lineLimit(1...4)
            Text("Printed on every invoice. Billable does not check whether your invoices meet local legal requirements.")
                .font(.caption).foregroundStyle(.foundrySecondary)
        }
        .formStyle(.grouped)
    }
}

struct RatesTab: View {
    @Binding var edit: SettingsDraft

    var body: some View {
        Form {
            Section {
                TextField("Default hourly rate", text: $edit.defaultRate).font(Ledger.figure)
            } footer: {
                Text("Most specific wins: project rate, then client rate, then this default. A CSV rate column is used only when you turn it on for an invoice.")
            }
            Section("Client and project rates") {
                ForEach($edit.overrides) { $row in
                    HStack {
                        TextField("Client", text: $row.client)
                        TextField("Project (blank = whole client)", text: $row.project)
                        TextField("Rate", text: $row.rate).font(Ledger.figure).frame(width: 90)
                        Button("Remove", systemImage: "minus.circle") { edit.overrides.removeAll { $0.id == row.id } }
                            .labelStyle(.iconOnly).buttonStyle(.borderless)
                            .accessibilityLabel("Remove rate for \(row.client)")
                    }
                }
                Button("Add Rate", systemImage: "plus") { edit.overrides.append(.init()) }
            }
        }
        .formStyle(.grouped)
    }
}

struct DefaultsTab: View {
    @Binding var edit: SettingsDraft

    var body: some View {
        Form {
            Section("Money") {
                TextField("Currency (ISO code)", text: $edit.currencyCode)
                TextField("Number format locale", text: $edit.localeIdentifier)
                Toggle("Add a tax line by default", isOn: $edit.taxDefault)
                HStack {
                    TextField("Tax label", text: $edit.taxLabel)
                    TextField("Percent", text: $edit.taxPercent).frame(width: 80)
                }
                .disabled(!edit.taxDefault)
            }
            Section("Numbering and terms") {
                TextField("Number pattern", text: $edit.pattern).font(Ledger.figure)
                Stepper("Next sequence: \(edit.nextSequence)", value: $edit.nextSequence, in: 1...999_999)
                Stepper("Payment terms: \(edit.termsDays) days", value: $edit.termsDays, in: 0...365)
                Text("Tokens: {yyyy} {yy} {MM} {dd} {seq} {seq:3}. Numbers already in the ledger are refused.")
                    .font(.caption).foregroundStyle(.foundrySecondary)
            }
            Section("Defaults") {
                Picker("Rounding", selection: $edit.preferences.rounding.increment) {
                    ForEach(RoundingRule.Increment.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                Picker("Direction", selection: $edit.preferences.rounding.direction) {
                    ForEach(RoundingRule.Direction.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                Picker("Apply", selection: $edit.preferences.rounding.scope) {
                    ForEach(RoundingRule.Scope.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                Picker("Lines", selection: $edit.preferences.grouping) {
                    ForEach(LineGrouping.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                Picker("Numeric dates", selection: $edit.preferences.dateOrder) {
                    Text("Ask each import").tag(DateOrder?.none)
                    ForEach(DateOrder.allCases, id: \.self) { Text($0.label).tag(DateOrder?.some($0)) }
                }
                Picker("Paper", selection: $edit.preferences.paperSize) {
                    ForEach(PaperSize.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                Toggle("Use CSV rates by default", isOn: $edit.preferences.useCSVRates)
            }
        }
        .formStyle(.grouped)
    }
}
