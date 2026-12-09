import SwiftUI
import Observation
import UniformTypeIdentifiers
import FoundryCore
import FoundryInvoice

/// A CSV that has been read and is waiting for the user to confirm its column mapping.
struct PendingImport {
    let fileName: String
    let table: CSVTable
    var mapping: ColumnMapping
    var dateOrder: DateOrder?
}

/// One file the app is about to hand to the system save panel.
struct ExportItem {
    enum Kind { case invoicePDF(Invoice), linesCSV, snapshotJSON }
    let kind: Kind
    let data: Data
    let type: UTType
    let fileName: String
}

enum DiscountKind: String, CaseIterable, Identifiable {
    case none, percent, fixed
    var id: String { rawValue }
    var label: String { self == .none ? "None" : self == .percent ? "Percent" : "Amount" }
}

/// Single source of state for the ledger desk. All figures come from FoundryInvoice.
@MainActor @Observable final class BillableModel {
    private(set) var store: BillableStore
    /// Set when the data file could not be read. Saving is then blocked so the file is not overwritten.
    private(set) var storeProblem: String?
    private let storeURL: URL?

    var pending: PendingImport?
    private(set) var imported: ImportResult?
    private(set) var sourceName = ""
    var reading = false
    var readTask: Task<Void, Never>?

    var selectedClient: String?
    var periodFrom = Date()
    var periodTo = Date()
    var excluded: Set<String> = []
    var grouping: LineGrouping
    var rounding: RoundingRule
    var useCSVRates: Bool
    var discountKind = DiscountKind.none
    var discountText = ""
    var taxEnabled: Bool
    var taxLabel: String
    var taxPercentText: String

    var issuing = false
    var requestImport = false
    var exportItem: ExportItem? { didSet { exporterShown = exportItem != nil } }
    var exporterShown = false
    /// The item whose save panel was dismissed without a completion yet (see exporterDismissed).
    var dismissedItem: ExportItem?
    var lastIssued: Invoice?
    var message: String?
    var error: String?

    init() {
        var support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        #if DEBUG
        // Demo/snapshot runs use a throwaway store instead of the real ledger.
        if let dir = ProcessInfo.processInfo.environment["FOUNDRY_STORE_DIR"] { support = URL(fileURLWithPath: dir) }
        #endif
        let url = support?.appendingPathComponent("Billable", isDirectory: true).appendingPathComponent("store.json")
        storeURL = url
        var loaded = BillableStore()
        if let url {
            do { loaded = try BillableStore.load(from: url) } catch { storeProblem = error.localizedDescription }
        } else {
            storeProblem = "Application Support is unavailable; settings and the ledger cannot be saved."
        }
        store = loaded
        grouping = loaded.preferences.grouping
        rounding = loaded.preferences.rounding
        useCSVRates = loaded.preferences.useCSVRates
        taxEnabled = loaded.preferences.defaultTax != nil
        taxLabel = loaded.preferences.defaultTax?.label ?? "VAT"
        taxPercentText = loaded.preferences.defaultTax.map { DecimalMath.plain($0.percent) } ?? "20"
    }

    // MARK: Store

    /// Applies a new store (Settings or a recorded invoice) and writes it to disk.
    func commit(_ next: BillableStore) throws {
        guard storeProblem == nil, let storeURL else {
            throw InvoiceError.storeUnreadable(storeProblem ?? "no location")
        }
        try next.save(to: storeURL)
        store = next
    }

    // MARK: Import

    func read(_ url: URL) {
        readTask?.cancel()
        reading = true
        readTask = Task {
            defer { reading = false }
            do {
                let table = try await Task.detached(priority: .userInitiated) { try CSVTable.read(url) }.value
                try Task.checkCancellation()
                // The saved preference is shown in the mapping sheet; a suggestion is never applied silently.
                pending = PendingImport(fileName: url.lastPathComponent, table: table,
                                        mapping: ColumnDetector.detect(headers: table.headers),
                                        dateOrder: store.preferences.dateOrder)
            } catch is CancellationError {
            } catch {
                self.error = "Could not read \(url.lastPathComponent): \(error.localizedDescription) The file was not changed."
            }
        }
    }

    func preview(_ pending: PendingImport) -> Result<ImportResult, Error> {
        Result { try TimeImporter.run(pending.table, mapping: pending.mapping, options: ImportOptions(dateOrder: pending.dateOrder)) }
    }

    func accept(_ result: ImportResult, from pending: PendingImport) {
        imported = result
        sourceName = pending.fileName
        self.pending = nil
        excluded = []
        lastIssued = nil
        applyDefaults()
        select(clients.first?.name)
        message = result.summary
    }

    /// Resets the invoice controls to the saved defaults (Settings).
    func applyDefaults() {
        let prefs = store.preferences
        grouping = prefs.grouping
        rounding = prefs.rounding
        useCSVRates = prefs.useCSVRates
        taxEnabled = prefs.defaultTax != nil
        if let tax = prefs.defaultTax {
            taxLabel = tax.label
            taxPercentText = DecimalMath.plain(tax.percent)
        }
    }

    // MARK: Clients and entries

    struct ClientSummary: Identifiable {
        let name: String
        let unbilledSeconds: Int
        let unbilledAmount: Decimal
        let billedEntries: Int
        var id: String { name }
    }

    var clients: [ClientSummary] {
        guard let entries = imported?.entries else { return [] }
        let billed = store.billedOn(entries.map(\.id))
        let grouped = Dictionary(grouping: entries, by: \.client)
        return grouped.keys.sorted { $0.localizedStandardCompare($1) == .orderedAscending }.map { name in
            let open = (grouped[name] ?? []).filter { billed[$0.id] == nil }
            // Same arithmetic as the invoice (rounded line hours), so the sidebar matches the total due.
            let request = InvoiceRequest(client: name, grouping: grouping, rounding: rounding,
                                         useCSVRates: useCSVRates, currency: currency)
            let amount = InvoiceBuilder.estimatedSubtotal(open, request: request, rates: store.rates)
            return ClientSummary(name: name, unbilledSeconds: open.reduce(0) { $0 + $1.seconds },
                                 unbilledAmount: amount, billedEntries: (grouped[name]?.count ?? 0) - open.count)
        }
    }

    func select(_ client: String?) {
        selectedClient = client
        let days = clientEntries(in: DayRange()).map(\.date)
        if let first = days.min(), let last = days.max() {
            periodFrom = Self.localDate(first)
            periodTo = Self.localDate(last)
        }
    }

    var period: DayRange { DayRange(from: DayDate(periodFrom), to: DayDate(periodTo)) }

    func clientEntries(in range: DayRange) -> [TimeEntry] {
        guard let client = selectedClient, let entries = imported?.entries else { return [] }
        return InvoiceBuilder.candidates(entries, client: client, period: range)
    }

    var billedOn: [String: String] { store.billedOn(clientEntries(in: period).map(\.id)) }

    nonisolated static func localDate(_ day: DayDate) -> Date {
        Calendar.current.date(from: DateComponents(year: day.year, month: day.month, day: day.day)) ?? Date()
    }

    var currency: CurrencyFormat { store.preferences.currency }

    var lastIssuedNumber: String? { lastIssued?.number }

    /// Issuing needs a readable ledger: an unreadable store would mean no double-billing check and a reused number.
    var canIssue: Bool {
        guard storeProblem == nil else { return false }
        if case .success = draft { return exportItem == nil }
        return false
    }
}
