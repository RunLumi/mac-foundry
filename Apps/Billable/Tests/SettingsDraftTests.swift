import XCTest
import FoundryInvoice
@testable import Billable

final class SettingsDraftTests: XCTestCase {
    private func sampleStore() -> BillableStore {
        BillableStore(
            profile: BusinessProfile(name: "Example Consulting (fictitious)", address: "1 Sample Street"),
            rates: RateCard(defaultRate: Decimal(string: "95.5")!, overrides: [
                RateOverride(client: "Northwind", rate: 120),
                RateOverride(client: "Northwind", project: "Audit", rate: 150),
            ]),
            preferences: Preferences(paymentTermsDays: 14, numberPattern: "{yy}-{seq:4}", defaultTax: TaxLine(label: "GST", percent: 10)),
            nextSequence: 7)
    }

    func testDraftMirrorsTheStoreAsText() {
        let store = sampleStore()
        let draft = SettingsDraft(store)
        XCTAssertEqual(draft.profile, store.profile)
        XCTAssertEqual(draft.defaultRate, "95.5")
        XCTAssertEqual(draft.overrides.map(\.client), ["Northwind", "Northwind"])
        XCTAssertEqual(draft.overrides.map(\.project), ["", "Audit"])
        XCTAssertEqual(draft.overrides.map(\.rate), ["120", "150"])
        XCTAssertEqual(draft.currencyCode, "USD")
        XCTAssertEqual(draft.termsDays, 14)
        XCTAssertEqual(draft.pattern, "{yy}-{seq:4}")
        XCTAssertEqual(draft.nextSequence, 7)
        XCTAssertTrue(draft.taxDefault)
        XCTAssertEqual(draft.taxLabel, "GST")
        XCTAssertEqual(draft.taxPercent, "10")
    }

    func testDraftWithoutTaxUsesPlaceholderFields() {
        let draft = SettingsDraft(BillableStore())
        XCTAssertFalse(draft.taxDefault)
        XCTAssertEqual(draft.taxLabel, "VAT")
        XCTAssertEqual(draft.taxPercent, "20")
        XCTAssertEqual(SettingsDraft().pattern, InvoiceNumberPattern.defaultPattern)
    }

    func testUnchangedDraftAppliesToAnEqualStore() throws {
        let store = sampleStore()
        XCTAssertEqual(try SettingsDraft(store).applied(to: store), store)
    }

    func testAppliedKeepsTheLedgerAndAddressesUntouched() throws {
        var store = sampleStore()
        store.clientAddresses = ["Northwind": "2 Example Road"]
        var draft = SettingsDraft(store)
        draft.defaultRate = "$110"
        let next = try draft.applied(to: store)
        XCTAssertEqual(next.rates.defaultRate, 110)
        XCTAssertEqual(next.clientAddresses, store.clientAddresses)
        XCTAssertEqual(next.ledger, store.ledger)
    }

    func testBlankProjectBecomesAWholeClientRateAndNewRowsAreApplied() throws {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "100"
        draft.overrides = [.init(client: "Bluebird", project: "", rate: "80"), .init(client: "Bluebird", project: "Web", rate: "90")]
        let rates = try draft.applied(to: BillableStore()).rates
        XCTAssertEqual(rates.overrides.map(\.project), [nil, "Web"])
        XCTAssertEqual(rates.overrides.map(\.rate), [80, 90])
        XCTAssertEqual(rates.overrides.map(\.id), draft.overrides.map(\.id))
    }

    func testInvalidRatesAreRejectedWithTheFieldName() {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "abc"
        XCTAssertThrowsError(try draft.applied(to: BillableStore())) { error in
            XCTAssertTrue(error.localizedDescription.contains("Default rate"), error.localizedDescription)
        }
        draft.defaultRate = "100"
        draft.overrides = [.init(client: "Bluebird", project: "", rate: "x")]
        XCTAssertThrowsError(try draft.applied(to: BillableStore())) { error in
            XCTAssertTrue(error.localizedDescription.contains("Rate for Bluebird"), error.localizedDescription)
        }
    }

    func testNegativeAndAbsurdRatesAreRejectedByTheEngine() {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "-5"
        XCTAssertThrowsError(try draft.applied(to: BillableStore()))
        draft.defaultRate = "2000000"
        XCTAssertThrowsError(try draft.applied(to: BillableStore()))
    }

    func testBadPatternAndCurrencyAreRejected() {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "0"
        draft.pattern = "INV-{nope}"
        XCTAssertThrowsError(try draft.applied(to: BillableStore())) { XCTAssertTrue($0 is InvoiceError) }
        draft.pattern = InvoiceNumberPattern.defaultPattern
        draft.currencyCode = "ZZZ"
        XCTAssertThrowsError(try draft.applied(to: BillableStore())) { error in
            XCTAssertEqual(error as? InvoiceError, .unknownCurrency("ZZZ"))
        }
    }

    func testCurrencyIsUppercasedAndKeepsItsLocale() throws {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "0"
        draft.currencyCode = "eur"
        draft.localeIdentifier = "de_DE"
        let currency = try draft.applied(to: BillableStore()).preferences.currency
        XCTAssertEqual(currency.code, "EUR")
        XCTAssertEqual(currency.localeIdentifier, "de_DE")
    }

    func testTermsAndSequenceAreClamped() throws {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "0"
        draft.termsDays = 400
        draft.nextSequence = 0
        var next = try draft.applied(to: BillableStore())
        XCTAssertEqual(next.preferences.paymentTermsDays, 365)
        XCTAssertEqual(next.nextSequence, 1)
        draft.termsDays = -3
        draft.nextSequence = 42
        next = try draft.applied(to: BillableStore())
        XCTAssertEqual(next.preferences.paymentTermsDays, 0)
        XCTAssertEqual(next.nextSequence, 42)
    }

    func testTaxDefaultOnlyAppliesWhenEnabled() throws {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "0"
        draft.taxLabel = "Sales tax"
        draft.taxPercent = "7.25"
        XCTAssertNil(try draft.applied(to: BillableStore()).preferences.defaultTax)
        draft.taxDefault = true
        XCTAssertEqual(try draft.applied(to: BillableStore()).preferences.defaultTax,
                       TaxLine(label: "Sales tax", percent: Decimal(string: "7.25")!))
        draft.taxPercent = "seven"
        XCTAssertThrowsError(try draft.applied(to: BillableStore())) { error in
            XCTAssertTrue(error.localizedDescription.contains("Tax percent"), error.localizedDescription)
        }
    }

    func testDisabledTaxWithGarbagePercentStillSaves() throws {
        var draft = SettingsDraft(BillableStore())
        draft.defaultRate = "0"
        draft.taxPercent = "garbage"
        XCTAssertNoThrow(try draft.applied(to: BillableStore()))
    }

    func testNumberParsesCurrencyAndReportsReason() throws {
        XCTAssertEqual(try SettingsDraft.number("$1,250.50", field: "Rate"), Decimal(string: "1250.5")!)
        XCTAssertThrowsError(try SettingsDraft.number("", field: "Rate")) { error in
            XCTAssertTrue(error.localizedDescription.contains("Rate"), error.localizedDescription)
        }
    }

    func testEditingOneFieldMakesTheDraftUnequal() {
        let original = SettingsDraft(sampleStore())
        var edited = original
        XCTAssertEqual(original, edited)
        edited.profile.name = "Other"
        XCTAssertNotEqual(original, edited)
    }
}
