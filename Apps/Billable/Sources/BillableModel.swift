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
    var label: String {
        switch self {
        case .none: String(localized: "None")
        case .percent: String(localized: "Percent")
        case .fixed: String(localized: "Amount")
        }
    }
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
    /// Entry ids selected in the ledger table. Journal intents act only on the ones that are visible.
    var journalSelection: Set<String> = []
    /// Text typed in the journal's search field. It narrows the table and the journal intents only, never the invoice.
    var journalSearch = ""
    /// Set by Find Entries (⌘F); the journal focuses its search field and clears the request.
    var findEntriesRequested = false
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
    /// Where the last issued invoice PDF was saved. In memory only; cleared by a new import.
    var lastSavedPDF: URL?
    /// Shows or opens saved files. Tests replace it with a spy.
    @ObservationIgnored var revealer: any FileRevealer = WorkspaceRevealer()
    /// Receives undo registrations for journal include and exclude changes. The window supplies it.
    @ObservationIgnored weak var undoManager: UndoManager?
    /// Whether a saved file is still on disk. Tests replace it.
    @ObservationIgnored var fileExists: (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) }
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
            storeProblem = String(localized: "Application Support is unavailable; settings and the ledger cannot be saved.")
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
            throw InvoiceError.storeUnreadable(storeProblem ?? String(localized: "no location"))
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
                self.error = String(localized: "Could not read \(url.lastPathComponent): \(error.localizedDescription) The file was not changed.")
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
        clearJournalUndo()
        excluded = []
        journalSelection = []
        journalSearch = ""
        lastIssued = nil
        lastSavedPDF = nil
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
        journalSelection = []
        journalSearch = ""
        let days = clientEntries(in: DayRange()).map(\.date)
        if let first = days.min(), let last = days.max() {
            periodFrom = Self.localDate(first)
            periodTo = Self.localDate(last)
        }
    }

    /// Moves to the next or previous client in the sorted list. The ends do not wrap.
    /// With no client selected, +1 selects the first client and -1 does nothing.
    func selectAdjacentClient(offset: Int) {
        guard let name = adjacentClientName(offset: offset) else { return }
        select(name)
    }

    var canSelectNextClient: Bool { adjacentClientName(offset: 1) != nil }

    var canSelectPreviousClient: Bool { adjacentClientName(offset: -1) != nil }

    private func adjacentClientName(offset: Int) -> String? {
        let names = clients.map(\.name)
        guard let current = selectedClient, let index = names.firstIndex(of: current) else {
            return offset > 0 ? names.first : nil
        }
        let target = index + offset
        return names.indices.contains(target) ? names[target] : nil
    }

    var period: DayRange { DayRange(from: DayDate(periodFrom), to: DayDate(periodTo)) }

    /// Sets the period to a preset's range over the selected client's entries.
    /// Custom, and presets with no entries to measure, change nothing.
    func applyPeriod(_ preset: PeriodPreset, today: DayDate = DayDate(Date())) {
        let days = clientEntries(in: DayRange()).map(\.date)
        guard let range = PeriodPreset.range(for: preset, entryDays: days, today: today) else { return }
        periodFrom = Self.localDate(range.from)
        periodTo = Self.localDate(range.to)
    }

    /// The preset that matches the current date pickers, or `.custom` when none does.
    var currentPreset: PeriodPreset {
        PeriodPreset.matching(from: DayDate(periodFrom), to: DayDate(periodTo),
                              entryDays: clientEntries(in: DayRange()).map(\.date), today: DayDate(Date()))
    }

    func clientEntries(in range: DayRange) -> [TimeEntry] {
        guard let client = selectedClient, let entries = imported?.entries else { return [] }
        return InvoiceBuilder.candidates(entries, client: client, period: range)
    }

    var billedOn: [String: String] { store.billedOn(clientEntries(in: period).map(\.id)) }

    // MARK: Journal selection

    /// True when the journal search has a term to match (a whitespace-only query is not a search).
    /// Find Entries needs a journal on screen, which only exists while a client is selected.
    var canFindEntries: Bool { selectedClient != nil }

    /// Asks the journal to focus its search field. Does nothing without a selected client.
    func findEntries() {
        guard canFindEntries else { return }
        findEntriesRequested = true
    }

    var isJournalSearchActive: Bool {
        !journalSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The selected client's entries in the period that match the journal search, in table order.
    var searchedEntries: [TimeEntry] {
        clientEntries(in: period).filter { JournalSearch.matches($0, query: journalSearch) }
    }

    /// Ids of the entries shown in the ledger table (selected client, period and search).
    var visibleEntryIDs: [String] { searchedEntries.map(\.id) }

    /// The selected ids that are on screen. Selection never reaches entries outside the table.
    private var visibleSelection: Set<String> { journalSelection.intersection(visibleEntryIDs) }

    var hasVisibleSelection: Bool { !visibleSelection.isEmpty }

    var hasVisibleEntries: Bool { !visibleEntryIDs.isEmpty }

    var hasBilledVisible: Bool {
        let billed = billedOn
        return visibleEntryIDs.contains { billed[$0] != nil }
    }

    /// The single choke point for changing which journal entries are excluded. Every change that can be undone goes
    /// through here. A change that leaves the set as it is registers nothing. The undo handler calls this again, so
    /// redo works without extra code.
    func setExcluded(_ next: Set<String>, actionName: String) {
        guard next != excluded else { return }
        let previous = excluded
        excluded = next
        guard let undoManager else { return }
        undoManager.registerUndo(withTarget: self) { model in
            MainActor.assumeIsolated { model.setExcluded(previous, actionName: actionName) }
        }
        undoManager.setActionName(actionName)
    }

    /// Includes or excludes one entry (the row checkbox), as one undoable step.
    func setIncluded(_ id: String, _ included: Bool) {
        var next = excluded
        if included { next.remove(id) } else { next.insert(id) }
        setExcluded(next, actionName: included ? String(localized: "Include Entry") : String(localized: "Exclude Entry"))
    }

    /// Drops the undo history for journal changes. Used when the ledger changes under it (an import, or a billed invoice),
    /// so undo cannot re-include entries that were just billed.
    func clearJournalUndo() {
        undoManager?.removeAllActions(withTarget: self)
    }

    /// Includes the selected entries.
    func includeSelected() {
        setExcluded(excluded.subtracting(visibleSelection), actionName: String(localized: "Include Entries"))
    }

    /// Excludes the selected entries.
    func excludeSelected() {
        setExcluded(excluded.union(visibleSelection), actionName: String(localized: "Exclude Entries"))
    }

    /// Excludes the selection when every selected entry is included; otherwise includes them all.
    func toggleSelected() {
        let selected = visibleSelection
        guard !selected.isEmpty else { return }
        let next = selected.isDisjoint(with: excluded) ? excluded.union(selected) : excluded.subtracting(selected)
        setExcluded(next, actionName: String(localized: "Toggle Entries"))
    }

    /// Includes every entry in the ledger table.
    func includeAllVisible() {
        setExcluded(excluded.subtracting(visibleEntryIDs), actionName: String(localized: "Include All"))
    }

    /// Excludes the visible entries that are already on an issued invoice.
    func excludeBilledVisible() {
        let billed = billedOn
        setExcluded(excluded.union(visibleEntryIDs.filter { billed[$0] != nil }),
                    actionName: String(localized: "Exclude Already Billed"))
    }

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
