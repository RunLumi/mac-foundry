import SwiftUI
import TelemetryKit
import FoundryUI
import FoundryInvoice

/// Settings (⌘,): profile, rate card and invoice defaults. Edits apply with "Save Settings" after validation.
struct SettingsView: View {
    let model: BillableModel
    @State private var edit = SettingsDraft()
    @State private var problem: String?
    @State private var saved = false

    var body: some View {
        TabView {
            ProfileTab(edit: $edit).tabItem { Label("Profile", systemImage: "person.text.rectangle") }
            RatesTab(edit: $edit).tabItem { Label("Rates", systemImage: "dollarsign.circle") }
            DefaultsTab(edit: $edit).tabItem { Label("Invoices", systemImage: "doc.text") }
            TelemetrySettingsPane().tabItem { Label(TelemetryDisclosure.tabTitle, systemImage: "hand.raised") }
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                if let problem {
                    Label(problem, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                } else if saved {
                    Label("Saved", systemImage: "checkmark").foregroundStyle(.foundrySecondary)
                }
                Spacer()
                Button("Revert") { load() }
                Button("Save Settings") { save() }.keyboardShortcut("s", modifiers: .command)
            }
            .padding(12)
        }
        .frame(width: 620, height: 520)
        .onAppear(perform: load)
        .onChange(of: edit) { saved = false }
    }

    private func load() {
        edit = SettingsDraft(model.store)
        problem = nil
    }

    private func save() {
        do {
            try model.commit(try edit.applied(to: model.store))
            problem = nil
            saved = true
        } catch {
            problem = error.localizedDescription
        }
    }
}

/// Text-field state for Settings; converted to engine values only on save.
struct SettingsDraft: Equatable {
    var profile = BusinessProfile()
    var defaultRate = ""
    var overrides: [OverrideText] = []
    var currencyCode = "USD"
    var localeIdentifier = Locale.current.identifier
    var termsDays = 30
    var pattern = InvoiceNumberPattern.defaultPattern
    var nextSequence = 1
    var preferences = Preferences()
    var taxDefault = false
    var taxLabel = "VAT"
    var taxPercent = "20"

    struct OverrideText: Equatable, Identifiable {
        var id = UUID()
        var client = "", project = "", rate = ""
    }

    init() {}

    init(_ store: BillableStore) {
        profile = store.profile
        defaultRate = DecimalMath.plain(store.rates.defaultRate)
        overrides = store.rates.overrides.map {
            OverrideText(id: $0.id, client: $0.client, project: $0.project ?? "", rate: DecimalMath.plain($0.rate))
        }
        currencyCode = store.preferences.currency.code
        localeIdentifier = store.preferences.currency.localeIdentifier
        termsDays = store.preferences.paymentTermsDays
        pattern = store.preferences.numberPattern
        nextSequence = store.nextSequence
        preferences = store.preferences
        taxDefault = store.preferences.defaultTax != nil
        taxLabel = store.preferences.defaultTax?.label ?? "VAT"
        taxPercent = store.preferences.defaultTax.map { DecimalMath.plain($0.percent) } ?? "20"
    }

    func applied(to store: BillableStore) throws -> BillableStore {
        var next = store
        next.profile = profile
        next.rates = RateCard(defaultRate: try Self.number(defaultRate, field: String(localized: "Default rate")),
                              overrides: try overrides.map { row in
            RateOverride(id: row.id, client: row.client, project: row.project.isEmpty ? nil : row.project,
                         rate: try Self.number(row.rate, field: String(localized: "Rate for \(row.client)")))
        })
        try next.rates.validate()
        try InvoiceNumberPattern.validate(pattern)
        var prefs = preferences
        prefs.currency = try CurrencyFormat(code: currencyCode, localeIdentifier: localeIdentifier)
        prefs.paymentTermsDays = max(0, min(365, termsDays))
        prefs.numberPattern = pattern
        prefs.defaultTax = taxDefault ? TaxLine(label: taxLabel, percent: try Self.number(taxPercent, field: String(localized: "Tax percent"))) : nil
        next.preferences = prefs
        next.nextSequence = max(1, nextSequence)
        return next
    }

    static func number(_ text: String, field: String) throws -> Decimal {
        switch DecimalParser.parse(text, allowCurrency: true) {
        case .success(let value): return value
        case .failure(let failure): throw InvoiceError.invalidRate(String(localized: "\(field): \(failure.reason)"))
        }
    }
}
