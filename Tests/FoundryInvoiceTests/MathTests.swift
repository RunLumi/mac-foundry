import Foundation
import Testing
@testable import FoundryInvoice

// MARK: Rates

@Test func ratePrecedenceMostSpecificWins() throws {
    let card = try Fixture.rates()
    #expect(card.rate(client: Fixture.bluebird, project: "Website") == (100, .standard))
    #expect(card.rate(client: Fixture.northwind, project: "Website") == (120, .client))
    #expect(card.rate(client: Fixture.northwind, project: "Audit") == (150, .project))
    #expect(card.rate(client: "  northwind studio (FICTITIOUS) ", project: "audit") == (150, .project))
    let csvEntry = try Fixture.entry(project: "Audit", minutes: 60, rate: 175)
    #expect(card.resolve(csvEntry, useCSVRates: false) == (150, .project))
    #expect(card.resolve(csvEntry, useCSVRates: true) == (175, .csv))
    let noCSV = try Fixture.entry(project: "Audit", minutes: 60)
    #expect(card.resolve(noCSV, useCSVRates: true) == (150, .project))
}

@Test func negativeRatesAreRejected() throws {
    let request = InvoiceRequest(client: Fixture.northwind)
    #expect(throws: InvoiceError.self) {
        try InvoiceBuilder.build(entries: [try Fixture.entry(minutes: 60)], request: request, rates: RateCard(defaultRate: -1))
    }
}

// MARK: Rounding

@Test(arguments: [
    (RoundingRule.Increment.none, RoundingRule.Direction.up, 420, 420),
    (.six, .up, 420, 720), (.six, .up, 360, 360), (.six, .nearest, 420, 360), (.six, .nearest, 540, 720),
    (.ten, .up, 420, 600), (.ten, .nearest, 240, 0), (.ten, .nearest, 300, 600),
    (.fifteen, .up, 61, 900), (.fifteen, .nearest, 449, 0), (.fifteen, .nearest, 450, 900), (.fifteen, .up, 1800, 1800)
])
func roundingModes(increment: RoundingRule.Increment, direction: RoundingRule.Direction, seconds: Int, expected: Int) {
    #expect(RoundingRule(increment: increment, direction: direction).apply(seconds) == expected)
}

@Test func perEntryVersusPerLineRounding() throws {
    let entries = [try Fixture.entry(project: "Website", minutes: 7, row: 2),
                   try Fixture.entry(project: "Website", minutes: 8, row: 3)]
    func line(_ scope: RoundingRule.Scope) throws -> InvoiceDraft {
        let request = InvoiceRequest(client: Fixture.northwind, rounding: RoundingRule(increment: .fifteen, direction: .up, scope: scope))
        return try InvoiceBuilder.build(entries: entries, request: request, rates: RateCard(defaultRate: 100))
    }
    let perEntry = try line(.perEntry), perLine = try line(.perLine)
    #expect(perEntry.lines[0].billedSeconds == 1800 && perEntry.lines[0].hours == Decimal(string: "0.5"))
    #expect(perLine.lines[0].billedSeconds == 900 && perLine.lines[0].hours == Decimal(string: "0.25"))
    #expect(perEntry.totals.subtotal == 50 && perLine.totals.subtotal == 25)
    // The rounding difference is explicit in time and money.
    #expect(perEntry.totals.roundingSeconds == 900 && perEntry.totals.roundingAmount == 25)
    #expect(perLine.totals.roundingSeconds == 0 && perLine.totals.roundingAmount == 0)
}

// MARK: Totals

func totalsDraft(_ discount: Discount?) throws -> InvoiceDraft {
    let entries = [try Fixture.entry(project: "Website", minutes: 90, row: 2),
                   try Fixture.entry(project: "Website", minutes: 45, row: 3),
                   try Fixture.entry(project: "Audit", description: "Review", minutes: 100, row: 4)]
    let request = InvoiceRequest(client: Fixture.northwind, discount: discount, tax: TaxLine(label: "VAT", percent: 20))
    return try InvoiceBuilder.build(entries: entries, request: request, rates: try Fixture.rates())
}

@Test func totalsWithPercentDiscountAndTax() throws {
    let draft = try totalsDraft(.percent(10))
    // Website 2.25 h × 120 = 270.00; Audit 100 min = 1.67 h × 150 = 250.50.
    #expect(draft.lines.map(\.amount) == [270, try Fixture.decimal("250.5")])
    #expect(draft.totals.subtotal == (try Fixture.decimal("520.50")))
    #expect(draft.totals.discount == (try Fixture.decimal("52.05")))
    #expect(draft.totals.taxable == (try Fixture.decimal("468.45")))
    #expect(draft.totals.tax == (try Fixture.decimal("93.69")))
    #expect(draft.totals.total == (try Fixture.decimal("562.14")))
    #expect(draft.totals.billedHours == (try Fixture.decimal("3.92")))
}

@Test func totalsWithFixedDiscount() throws {
    let draft = try totalsDraft(.fixed(try Fixture.decimal("20.50")))
    #expect(draft.totals.taxable == 500 && draft.totals.tax == 100 && draft.totals.total == 600)
    #expect(throws: InvoiceError.self) { try totalsDraft(.fixed(10_000)) }
    #expect(throws: InvoiceError.self) { try totalsDraft(.percent(101)) }
}

@Test func amountsRoundHalfUpToMinorUnits() throws {
    // 0.01 h (36 s) × 0.5 = 0.005 → 0.01 (half-up); JPY has no minor units.
    #expect(CurrencyFormat.usd.round(try Fixture.decimal("0.005")) == (try Fixture.decimal("0.01")))
    let yen = try CurrencyFormat(code: "JPY", localeIdentifier: "ja_JP")
    let half = try Fixture.decimal("1234.5")
    #expect(yen.minorUnits == 0 && yen.round(half) == 1235)
    #expect(try CurrencyFormat(code: "BHD").minorUnits == 3)
    #expect(throws: InvoiceError.self) { try CurrencyFormat(code: "XYZ1") }
}

// MARK: Grouping

@Test func groupingModes() throws {
    let entries = [try Fixture.entry(project: "Website", description: "Design", minutes: 60, row: 2),
                   try Fixture.entry(project: "Website", description: "Design", minutes: 30, date: "2026-11-05", row: 3),
                   try Fixture.entry(project: "Website", description: "Build", minutes: 45, row: 4),
                   try Fixture.entry(project: "Audit", description: "Review", minutes: 30, row: 5)]
    func lines(_ grouping: LineGrouping) throws -> [InvoiceLine] {
        try InvoiceBuilder.build(entries: entries, request: InvoiceRequest(client: Fixture.northwind, grouping: grouping),
                                 rates: try Fixture.rates()).lines
    }
    let byProject = try lines(.project)
    #expect(byProject.map(\.title) == ["Website", "Audit"])
    #expect(byProject.map(\.hours) == [try Fixture.decimal("2.25"), try Fixture.decimal("0.5")])
    #expect(byProject[0].detail == "2026-11-03 – 2026-11-05 · 3 entries")
    let byDescription = try lines(.projectAndDescription)
    #expect(byDescription.map(\.title) == ["Website — Design", "Website — Build", "Audit — Review"])
    #expect(try lines(.perEntry).count == 4)
}

@Test func differentRatesNeverShareALine() throws {
    let entries = [try Fixture.entry(minutes: 60, rate: 100, row: 2), try Fixture.entry(minutes: 60, rate: 200, row: 3)]
    let request = InvoiceRequest(client: Fixture.northwind, useCSVRates: true)
    let draft = try InvoiceBuilder.build(entries: entries, request: request, rates: try Fixture.rates())
    #expect(draft.lines.count == 2 && draft.totals.subtotal == 300)
}

@Test func filtersByClientPeriodAndExclusions() throws {
    let a = try Fixture.entry(minutes: 60, date: "2026-10-31", row: 2)
    let b = try Fixture.entry(minutes: 60, date: "2026-11-02", row: 3)
    let c = try Fixture.entry(minutes: 60, date: "2026-11-03", row: 4)
    let other = try Fixture.entry(Fixture.bluebird, minutes: 60, date: "2026-11-02", row: 5)
    let period = DayRange(from: try Fixture.day("2026-11-01"), to: try Fixture.day("2026-11-30"))
    let request = InvoiceRequest(client: Fixture.northwind, period: period, excluded: [c.id])
    let draft = try InvoiceBuilder.build(entries: [a, b, c, other], request: request, rates: try Fixture.rates())
    #expect(draft.entries.map(\.id) == [b.id])
    #expect(throws: InvoiceError.noEntries(client: Fixture.northwind)) {
        try InvoiceBuilder.build(entries: [a, other], request: request, rates: try Fixture.rates())
    }
}

// MARK: Unbilled estimate

@Test func unbilledEstimateMatchesTheInvoiceSubtotal() throws {
    // 10 entries of 101 minutes at $165: exact hours give $2,777.50, two-decimal line hours give $2,776.95.
    let entries = try (0..<10).map { try Fixture.entry(project: "Audit", minutes: 101, row: $0 + 2) }
    let request = InvoiceRequest(client: Fixture.northwind)
    let rates = RateCard(defaultRate: 165)
    let draft = try InvoiceBuilder.build(entries: entries, request: request, rates: rates)
    #expect(InvoiceBuilder.estimatedSubtotal(entries, request: request, rates: rates) == draft.totals.subtotal)
    #expect(draft.totals.subtotal == (try Fixture.decimal("2776.95")))
    #expect(InvoiceBuilder.estimatedSubtotal([], request: request, rates: rates) == 0)
}
