import Foundation
import Testing
import FoundryCore
@testable import FoundryInvoice

// MARK: Numbering

@Test func invoiceNumberPattern() throws {
    let day = try Fixture.day("2026-12-08")
    #expect(try InvoiceNumberPattern.format("INV-{yyyy}-{seq:3}", sequence: 7, date: day) == "INV-2026-007")
    #expect(try InvoiceNumberPattern.format("{yy}{MM}{dd}/{seq}", sequence: 12, date: day) == "261208/12")
    #expect(try InvoiceNumberPattern.format("INV-{seq:3}", sequence: 1234, date: day) == "INV-1234")
    for bad in ["INV-{yyyy}", "{seq}-{seq}", "INV-{week}-{seq}", "{seq:0}", "INV\u{0}{seq}", "INV-{seq", ""] {
        #expect(throws: InvoiceError.self, "\(bad) should be rejected") { try InvoiceNumberPattern.validate(bad) }
    }
}

@Test func issuingAdvancesSequenceAndSetsDueDate() throws {
    let entries = [try Fixture.entry(minutes: 60, row: 2), try Fixture.entry(minutes: 30, date: "2026-11-04", row: 3)]
    let store = BillableStore(profile: Fixture.profile(), rates: try Fixture.rates())
    let first = try store.prepareInvoice(
        try InvoiceBuilder.build(entries: [entries[0]], request: InvoiceRequest(client: Fixture.northwind), rates: store.rates),
        issueDate: try Fixture.day("2026-12-08"), clientAddress: "2 Example Road")
    #expect(first.number == "INV-2026-001")
    #expect(first.dueDate == (try Fixture.day("2027-01-07")))
    let after = try store.recording(first)
    #expect(after.nextSequence == 2 && store.nextSequence == 1)
    #expect(after.ledger.map(\.number) == ["INV-2026-001"])
    #expect(after.ledger.first?.total == 120)
    #expect(after.clientAddresses[Fixture.northwind] == "2 Example Road")
    #expect(try after.nextNumber(on: try Fixture.day("2026-12-09")) == "INV-2026-002")
    // Re-recording the same number is refused.
    #expect(throws: InvoiceError.numberAlreadyIssued("INV-2026-001")) { try after.recording(first) }
    var rewound = after
    rewound.nextSequence = 1
    let draft = try InvoiceBuilder.build(entries: [entries[1]], request: InvoiceRequest(client: Fixture.northwind), rates: store.rates)
    #expect(throws: InvoiceError.numberAlreadyIssued("INV-2026-001")) {
        try rewound.prepareInvoice(draft, issueDate: try Fixture.day("2026-12-10"), clientAddress: "")
    }
}

// MARK: Double billing

@Test func doubleBillingIsWarnedAndBlockedUntilConfirmed() throws {
    let csv = Fixture.clockifyCSV(count: 12)
    let first = try Fixture.importCSV(csv)
    let store = BillableStore(profile: Fixture.profile(), rates: try Fixture.rates())
    let request = InvoiceRequest(client: Fixture.northwind)
    let draft = try InvoiceBuilder.build(entries: first.entries, request: request, rates: store.rates)
    #expect(store.check(draft).isClear)
    let issued = try store.prepareInvoice(draft, issueDate: try Fixture.day("2026-12-08"), clientAddress: "")
    let after = try store.recording(issued)

    // Importing the same export again yields the same fingerprints, so the ledger recognizes them.
    let again = try Fixture.importCSV(csv)
    let redraft = try InvoiceBuilder.build(entries: again.entries, request: request, rates: after.rates)
    let check = after.check(redraft)
    #expect(check.conflicts.count == draft.entries.count)
    #expect(check.invoiceNumbers == ["INV-2026-001"])
    #expect(check.warning?.contains("already billed on INV-2026-001") == true)
    #expect(throws: InvoiceError.alreadyBilled(entries: draft.entries.count, invoices: ["INV-2026-001"])) {
        try after.prepareInvoice(redraft, issueDate: try Fixture.day("2026-12-09"), clientAddress: "")
    }
    let confirmed = try after.prepareInvoice(redraft, issueDate: try Fixture.day("2026-12-09"), clientAddress: "",
                                             acknowledgeRebilling: true)
    #expect(confirmed.number == "INV-2026-002")
    // Excluding the billed entries clears the warning.
    let other = try Fixture.entry(minutes: 60, date: "2026-11-29", row: 99)
    let clean = try InvoiceBuilder.build(entries: again.entries + [other],
                                         request: InvoiceRequest(client: Fixture.northwind, excluded: Set(check.conflicts.keys)),
                                         rates: after.rates)
    #expect(after.check(clean).isClear)
}

@Test func fingerprintChangesWithContent() throws {
    let a = try Fixture.entry(minutes: 60), b = try Fixture.entry(minutes: 61), c = try Fixture.entry(description: "Other", minutes: 60)
    #expect(Set([a.id, b.id, c.id]).count == 3)
    #expect(a.id == (try Fixture.entry(minutes: 60)).id)
}

// MARK: Store

@Test func storeSaveLoadRoundTrip() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("billable-store-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = folder.appendingPathComponent("Billable/store.json")
    #expect(try BillableStore.load(from: url) == BillableStore())

    var store = BillableStore(profile: Fixture.profile(), rates: try Fixture.rates(), nextSequence: 42)
    store.rates.defaultRate = try Fixture.decimal("0.1")
    store.preferences = Preferences(currency: try CurrencyFormat(code: "EUR", localeIdentifier: "de_DE"),
                                    rounding: RoundingRule(increment: .six, direction: .nearest, scope: .perLine),
                                    grouping: .projectAndDescription, paymentTermsDays: 14, numberPattern: "B-{seq:4}",
                                    dateOrder: .dayFirst, useCSVRates: true,
                                    defaultTax: TaxLine(label: "VAT", percent: try Fixture.decimal("20.5")), paperSize: .a4)
    store.ledger = [IssuedInvoice(number: "B-0041", client: Fixture.bluebird, total: try Fixture.decimal("1234567.891"),
                                  currencyCode: "EUR", issueDate: try Fixture.day("2026-11-30"), entryFingerprints: ["abc", "def#2"])]
    store.clientAddresses = [Fixture.bluebird: "9 Fiction Lane"]
    try store.save(to: url)
    let loaded = try BillableStore.load(from: url)
    #expect(loaded == store)
    #expect(loaded.rates.defaultRate == (try Fixture.decimal("0.1")))
}

@Test func damagedOrNewerStoreIsNotLoaded() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("billable-bad-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let damaged = folder.appendingPathComponent("damaged.json"), newer = folder.appendingPathComponent("newer.json")
    try Data("{not json".utf8).write(to: damaged)
    try Data(#"{"version": 99}"#.utf8).write(to: newer)
    #expect(throws: InvoiceError.storeUnreadable("unexpected content")) { try BillableStore.load(from: damaged) }
    #expect(throws: InvoiceError.unsupportedStoreVersion(99)) { try BillableStore.load(from: newer) }
    #expect(try Data(contentsOf: damaged) == Data("{not json".utf8))
}
