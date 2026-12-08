import XCTest
import UniformTypeIdentifiers
import FoundryCore
import FoundryInvoice
@testable import Billable

@MainActor
final class BillableModelTests: XCTestCase {
    // MARK: Init and store

    func testFreshStartHasDefaultsAndNoProblem() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        XCTAssertNil(model.storeProblem)
        XCTAssertEqual(model.store, BillableStore())
        XCTAssertEqual(model.grouping, .project)
        XCTAssertFalse(model.taxEnabled)
        XCTAssertEqual(model.taxLabel, "VAT")
        XCTAssertEqual(model.taxPercentText, "20")
        XCTAssertNil(model.selectedClient)
        XCTAssertTrue(model.clients.isEmpty)
        XCTAssertEqual(model.lastIssuedNumber, nil)
    }

    func testStartLoadsSavedPreferencesIntoControls() throws {
        let dir = try Support.tempDir(self)
        let prefs = Preferences(rounding: RoundingRule(increment: .fifteen, direction: .nearest, scope: .perLine),
                                grouping: .perEntry, useCSVRates: true, defaultTax: TaxLine(label: "GST", percent: Decimal(string: "8.5")!))
        try BillableStore(preferences: prefs).save(to: Support.storeFile(in: dir))
        let model = try Support.makeModel(in: dir)
        XCTAssertNil(model.storeProblem)
        XCTAssertEqual(model.grouping, .perEntry)
        XCTAssertEqual(model.rounding, prefs.rounding)
        XCTAssertTrue(model.useCSVRates)
        XCTAssertTrue(model.taxEnabled)
        XCTAssertEqual(model.taxLabel, "GST")
        XCTAssertEqual(model.taxPercentText, "8.5")
    }

    func testUnreadableStoreBlocksSavingAndLeavesTheFileUntouched() throws {
        let dir = try Support.tempDir(self)
        let file = Support.storeFile(in: dir)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("{ not json".utf8).write(to: file)
        let model = try Support.makeModel(in: dir)
        let problem = try XCTUnwrap(model.storeProblem)
        XCTAssertTrue(problem.contains("could not be read"))
        XCTAssertThrowsError(try model.commit(BillableStore())) { error in
            XCTAssertEqual(error as? InvoiceError, .storeUnreadable(problem))
        }
        XCTAssertEqual(try Data(contentsOf: file), Data("{ not json".utf8))
        XCTAssertFalse(model.canIssue)
    }

    func testCommitPersistsAndPublishesTheNewStore() throws {
        let dir = try Support.tempDir(self)
        let model = try Support.makeModel(in: dir)
        var next = model.store
        next.rates = RateCard(defaultRate: 90)
        try model.commit(next)
        XCTAssertEqual(model.store.rates.defaultRate, 90)
        XCTAssertEqual(try BillableStore.load(from: Support.storeFile(in: dir)).rates.defaultRate, 90)
    }

    func testFailedWriteKeepsTheOldStore() throws {
        let dir = try Support.tempDir(self)
        // A file where the "Billable" folder should be: load sees no store, but saving cannot create the folder.
        try Data().write(to: dir.appendingPathComponent("Billable"))
        let model = try Support.makeModel(in: dir)
        XCTAssertNil(model.storeProblem)
        var next = model.store
        next.rates = RateCard(defaultRate: 90)
        XCTAssertThrowsError(try model.commit(next))
        XCTAssertEqual(model.store.rates.defaultRate, 0)
    }

    // MARK: Import

    func testReadParsesTheFileAndOffersMappingWithoutApplyingIt() async throws {
        let dir = try Support.tempDir(self)
        let model = try Support.makeModel(in: dir)
        model.read(try Support.writeCSV(in: dir))
        XCTAssertTrue(model.reading)
        await model.readTask?.value
        XCTAssertFalse(model.reading)
        let pending = try XCTUnwrap(model.pending)
        XCTAssertEqual(pending.fileName, "export.csv")
        XCTAssertEqual(pending.table.headers, Support.headers)
        XCTAssertEqual(pending.mapping[.client], 1)
        XCTAssertNil(pending.dateOrder)
        XCTAssertNil(model.imported)
        XCTAssertNil(model.error)
    }

    func testReadOffersTheSavedDateOrder() async throws {
        let dir = try Support.tempDir(self)
        let model = try Support.makeModel(in: dir)
        try model.commit(BillableStore(preferences: Preferences(dateOrder: .dayFirst)))
        model.read(try Support.writeCSV(in: dir))
        await model.readTask?.value
        XCTAssertEqual(model.pending?.dateOrder, .dayFirst)
    }

    func testReadingAMissingFileReportsAndChangesNothing() async throws {
        let dir = try Support.tempDir(self)
        let model = try Support.makeModel(in: dir)
        model.read(dir.appendingPathComponent("missing.csv"))
        await model.readTask?.value
        let error = try XCTUnwrap(model.error)
        XCTAssertTrue(error.hasPrefix("Could not read missing.csv:"))
        XCTAssertTrue(error.hasSuffix("The file was not changed."))
        XCTAssertNil(model.pending)
        XCTAssertFalse(model.reading)
    }

    func testCancellingARunningReadIsSilent() async throws {
        let dir = try Support.tempDir(self)
        let model = try Support.makeModel(in: dir)
        model.read(try Support.writeCSV(in: dir))
        model.readTask?.cancel()
        await model.readTask?.value
        XCTAssertNil(model.pending)
        XCTAssertNil(model.error)
        XCTAssertFalse(model.reading)
    }

    func testANewReadSupersedesTheOneInFlight() async throws {
        let dir = try Support.tempDir(self)
        let model = try Support.makeModel(in: dir)
        model.read(try Support.writeCSV(in: dir, name: "first.csv"))
        let first = model.readTask
        model.read(try Support.writeCSV(in: dir, name: "second.csv"))
        await first?.value
        await model.readTask?.value
        XCTAssertEqual(model.pending?.fileName, "second.csv")
        XCTAssertNil(model.error)
    }

    func testPreviewReportsRowProblemsAndMissingColumns() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.read(try Support.writeCSV(in: dir))
        await model.readTask?.value
        var pending = try XCTUnwrap(model.pending)
        let result = try model.preview(pending).get()
        XCTAssertEqual(result.entries.count, 3)
        XCTAssertEqual(result.skippedRows.count, 1)
        XCTAssertEqual(result.skippedRows.first?.row, 5)

        pending.mapping = pending.mapping.assigning(.date, to: nil)
        guard case .failure(let error) = model.preview(pending) else { return XCTFail("expected a missing-column failure") }
        XCTAssertEqual(error as? InvoiceError, .missingRequiredColumn("Date"))
    }

    func testAcceptResetsInvoiceStateAndSelectsTheFirstClient() async throws {
        let (model, dir) = try await Support.importedModel(self)
        XCTAssertEqual(model.sourceName, "export.csv")
        XCTAssertNil(model.pending)
        XCTAssertEqual(model.selectedClient, Support.bluebird)
        XCTAssertEqual(model.message, model.imported?.summary)

        model.select(Support.northwind)
        let invoice = try Support.issueAndSave(model)
        XCTAssertFalse(model.excluded.isEmpty)
        XCTAssertEqual(model.lastIssued, invoice)

        model.read(try Support.writeCSV(in: dir, name: "again.csv"))
        await model.readTask?.value
        let pending = try XCTUnwrap(model.pending)
        model.accept(try model.preview(pending).get(), from: pending)
        XCTAssertTrue(model.excluded.isEmpty)
        XCTAssertNil(model.lastIssued)
        XCTAssertNil(model.pending)
        XCTAssertEqual(model.sourceName, "again.csv")
    }

    func testApplyDefaultsRestoresSavedControlsAndKeepsTaxFieldsWhenTaxIsOff() async throws {
        let prefs = Preferences(rounding: RoundingRule(increment: .six, direction: .up, scope: .perEntry), grouping: .perEntry)
        let (model, _) = try await Support.importedModel(self, preferences: prefs)
        model.grouping = .project
        model.rounding = .none
        model.useCSVRates = true
        model.taxEnabled = true
        model.taxLabel = "Sales tax"
        model.taxPercentText = "7"
        model.applyDefaults()
        XCTAssertEqual(model.grouping, .perEntry)
        XCTAssertEqual(model.rounding, prefs.rounding)
        XCTAssertFalse(model.useCSVRates)
        XCTAssertFalse(model.taxEnabled)
        XCTAssertEqual(model.taxLabel, "Sales tax", "typed tax fields survive when the default has no tax")
        XCTAssertEqual(model.taxPercentText, "7")
    }

    func testApplyDefaultsLoadsTheDefaultTaxLine() async throws {
        let prefs = Preferences(defaultTax: TaxLine(label: "VAT", percent: 19))
        let (model, _) = try await Support.importedModel(self, preferences: prefs)
        model.taxLabel = "x"
        model.taxPercentText = "1"
        model.applyDefaults()
        XCTAssertTrue(model.taxEnabled)
        XCTAssertEqual(model.taxLabel, "VAT")
        XCTAssertEqual(model.taxPercentText, "19")
    }

    // MARK: Clients and entries

    func testClientsAreSortedNaturallyWithUnbilledFigures() async throws {
        let rows = [["2026-11-01", "Client 10", "P", "a", "1:00:00"], ["2026-11-01", "Client 2", "P", "b", "0:30:00"]]
        let (model, _) = try await Support.importedModel(self, rows: rows)
        XCTAssertEqual(model.clients.map(\.name), ["Client 2", "Client 10"])
        XCTAssertEqual(model.clients.map(\.id), ["Client 2", "Client 10"])
        XCTAssertEqual(model.clients.map(\.unbilledSeconds), [1800, 3600])
        XCTAssertEqual(model.clients.map(\.unbilledAmount), [50, 100])
    }

    func testClientSummaryExcludesBilledEntriesAndCountsThem() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        XCTAssertEqual(model.clients.first { $0.name == Support.northwind }?.unbilledAmount, 250)
        try Support.issueAndSave(model)
        let northwind = try XCTUnwrap(model.clients.first { $0.name == Support.northwind })
        XCTAssertEqual(northwind.unbilledSeconds, 0)
        XCTAssertEqual(northwind.unbilledAmount, 0)
        XCTAssertEqual(northwind.billedEntries, 2)
        let bluebird = try XCTUnwrap(model.clients.first { $0.name == Support.bluebird })
        XCTAssertEqual(bluebird.billedEntries, 0)
        XCTAssertEqual(bluebird.unbilledAmount, 50)
    }

    func testSelectSetsThePeriodToTheClientsEntries() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        XCTAssertEqual(model.selectedClient, Support.northwind)
        XCTAssertEqual(model.period.from, try Support.day(2026, 11, 3))
        XCTAssertEqual(model.period.to, try Support.day(2026, 11, 4))
        XCTAssertEqual(model.clientEntries(in: model.period).count, 2)
        XCTAssertEqual(model.clientEntries(in: DayRange(from: try Support.day(2026, 11, 4), to: nil)).map(\.description), ["Review"])
    }

    func testDeselectingLeavesNoEntriesAndKeepsThePeriod() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        let before = model.period
        model.select(nil)
        XCTAssertNil(model.selectedClient)
        XCTAssertTrue(model.clientEntries(in: DayRange()).isEmpty)
        XCTAssertEqual(model.period, before)
    }

    func testClientEntriesAreEmptyBeforeAnyImport() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        model.selectedClient = "Anyone"
        XCTAssertTrue(model.clientEntries(in: DayRange()).isEmpty)
    }

    func testLocalDateRoundTripsADay() throws {
        let day = try Support.day(2026, 2, 28)
        XCTAssertEqual(DayDate(BillableModel.localDate(day)), day)
    }

    func testBilledOnMapsEntriesInTheRangeToTheirInvoice() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        XCTAssertTrue(model.billedOn.isEmpty)
        let invoice = try Support.issueAndSave(model)
        XCTAssertEqual(Set(model.billedOn.keys), Set(invoice.draft.entries.map(\.id)))
        XCTAssertEqual(Set(model.billedOn.values), [invoice.number])
        XCTAssertEqual(model.lastIssuedNumber, invoice.number)
    }

    func testCurrencyFollowsPreferences() async throws {
        let (model, _) = try await Support.importedModel(self)
        XCTAssertEqual(model.currency.code, "USD")
    }

    func testDiscountKindLabels() {
        XCTAssertEqual(DiscountKind.allCases.map(\.label), ["None", "Percent", "Amount"])
        XCTAssertEqual(DiscountKind.percent.id, "percent")
    }

    // MARK: Draft

    func testRequestFailsWithoutAClient() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        guard case .failure(let error) = model.request else { return XCTFail("expected failure") }
        XCTAssertEqual(error as? InvoiceError, .noEntries(client: "the selected client"))
        XCTAssertNil(model.doubleBilling)
        XCTAssertFalse(model.canIssue)
    }

    func testDraftTotalsApplyDiscountAndTax() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.discountKind = .percent
        model.discountText = "10"
        model.taxEnabled = true
        model.taxLabel = "VAT"
        model.taxPercentText = "20"
        let draft = try model.draft.get()
        XCTAssertEqual(draft.totals.subtotal, 250)
        XCTAssertEqual(draft.totals.discount, 25)
        XCTAssertEqual(draft.totals.tax, 45)
        XCTAssertEqual(draft.totals.total, 270)
        XCTAssertEqual(draft.request.tax, TaxLine(label: "VAT", percent: 20))
    }

    func testFixedDiscountAcceptsCurrencyText() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.discountKind = .fixed
        model.discountText = "$50.00"
        XCTAssertEqual(try model.request.get().discount, .fixed(50))
        XCTAssertEqual(try model.draft.get().totals.total, 200)
    }

    func testInvalidDiscountAndTaxTextFailTheRequest() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.discountKind = .percent
        model.discountText = "ten"
        guard case .failure(let discountError) = model.draft else { return XCTFail("expected failure") }
        XCTAssertEqual(discountError as? InvoiceError, .invalidDiscount("\"ten\" is not a number"))
        XCTAssertFalse(model.canIssue)

        model.discountKind = .none
        model.taxEnabled = true
        model.taxPercentText = "lots"
        guard case .failure(let taxError) = model.request else { return XCTFail("expected failure") }
        XCTAssertEqual(taxError as? InvoiceError, .invalidTax("\"lots\" is not a percentage"))
    }

    func testDraftRespectsExclusionsAndPeriod() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        let first = try XCTUnwrap(model.clientEntries(in: model.period).first)
        model.excluded = [first.id]
        XCTAssertEqual(try model.draft.get().entries.count, 1)
        model.excluded = Set(model.clientEntries(in: model.period).map(\.id))
        guard case .failure(let error) = model.draft else { return XCTFail("everything excluded should fail") }
        XCTAssertEqual(error as? InvoiceError, .noEntries(client: Support.northwind))
    }

    func testDoubleBillingWarnsOnlyAfterTheLedgerHoldsTheEntries() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        XCTAssertEqual(model.doubleBilling?.isClear, true)
        try Support.issueAndSave(model)
        model.excluded = []
        XCTAssertEqual(model.doubleBilling?.conflicts.count, 2)
        XCTAssertNotNil(model.doubleBilling?.warning)
    }

    func testPreviewNumberUsesThePatternAndFlagsAnInvalidOne() async throws {
        let (model, _) = try await Support.importedModel(self)
        XCTAssertEqual(model.previewNumber(on: try Support.day(2026, 3, 1)), "INV-2026-001")
        var bad = model.store
        bad.preferences.numberPattern = "{nope}"
        try model.commit(bad)
        XCTAssertEqual(model.previewNumber(on: try Support.day(2026, 3, 1)), "invalid pattern — fix it in Settings")
    }

    func testCanIssueNeedsADraftAndNoPendingExport() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        XCTAssertTrue(model.canIssue)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        XCTAssertNotNil(model.exportItem)
        XCTAssertFalse(model.canIssue, "a save panel is already waiting")
    }

    func testSafeFileNameReplacesSeparatorsAndTruncates() {
        XCTAssertEqual(BillableModel.safe("A/B:C\\D"), "A-B-C-D")
        XCTAssertEqual(BillableModel.safe(String(repeating: "x", count: 90)).count, 60)
        XCTAssertEqual(BillableModel.safe(""), "")
    }

    // MARK: Issue and export

    func testIssueBuildsAPDFItemButRecordsNothingYet() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.issuing = true
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "1 Client Way", acknowledgeRebilling: false)
        let item = try XCTUnwrap(model.exportItem)
        XCTAssertEqual(item.fileName, "INV-2026-001 Northwind.pdf")
        XCTAssertEqual(item.type, .pdf)
        XCTAssertEqual(item.data.prefix(5), Data("%PDF-".utf8))
        XCTAssertTrue(model.exporterShown)
        XCTAssertFalse(model.issuing)
        XCTAssertNil(model.error)
        XCTAssertTrue(model.store.ledger.isEmpty)
        XCTAssertTrue(try BillableStore.load(from: Support.storeFile(in: dir)).ledger.isEmpty)
    }

    func testIssueIsRefusedWhileTheLedgerIsUnreadable() throws {
        let dir = try Support.tempDir(self)
        let file = Support.storeFile(in: dir)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("garbage".utf8).write(to: file)
        let model = try Support.makeModel(in: dir)
        model.dismissedItem = ExportItem(kind: .linesCSV, data: Data(), type: .commaSeparatedText, fileName: "old.csv")
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        XCTAssertTrue(try XCTUnwrap(model.error).hasPrefix("Invoices cannot be issued while the saved ledger is unreadable"))
        XCTAssertNil(model.exportItem)
        XCTAssertNil(model.dismissedItem)
    }

    func testIssueWithoutADraftReportsTheReason() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(nil)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        XCTAssertNotNil(model.error)
        XCTAssertNil(model.exportItem)
    }

    func testReissuingNeedsAcknowledgement() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        try Support.issueAndSave(model)
        model.excluded = []
        let day = try Support.day(2026, 12, 1)
        model.issue(on: day, clientAddress: "", acknowledgeRebilling: false)
        XCTAssertTrue(try XCTUnwrap(model.error).contains("already billed on INV-2026-001"))
        XCTAssertNil(model.exportItem)
        model.error = nil
        model.issue(on: day, clientAddress: "", acknowledgeRebilling: true)
        XCTAssertNil(model.error)
        XCTAssertEqual(model.exportItem?.fileName, "INV-2026-002 Northwind.pdf")
    }

    func testSavingThePDFRecordsTheInvoiceAndExcludesItsEntries() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.select(Support.northwind)
        let invoice = try Support.issueAndSave(model, address: "1 Client Way")
        XCTAssertEqual(model.lastIssued, invoice)
        XCTAssertNil(model.exportItem)
        XCTAssertFalse(model.exporterShown)
        XCTAssertEqual(model.excluded, Set(invoice.draft.entries.map(\.id)))
        XCTAssertEqual(model.store.nextSequence, 2)
        XCTAssertEqual(model.store.clientAddresses[Support.northwind], "1 Client Way")
        let message = try XCTUnwrap(model.message)
        XCTAssertTrue(message.contains("INV-2026-001 issued for $250.00 and saved as INV-2026-001 Northwind.pdf."), message)
        let onDisk = try BillableStore.load(from: Support.storeFile(in: dir))
        XCTAssertEqual(onDisk.ledger.map(\.number), ["INV-2026-001"])
        XCTAssertEqual(onDisk, model.store)
    }

    func testCancellingTheSavePanelUsesNoNumber() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        model.finishExport(.failure(CocoaError(.userCancelled)))
        XCTAssertEqual(model.message, "Not issued: the PDF was not saved. INV-2026-001 was not used.")
        XCTAssertTrue(model.store.ledger.isEmpty)
        XCTAssertNil(model.lastIssued)
        XCTAssertNil(model.exportItem)
        XCTAssertEqual(model.previewNumber(on: try Support.day(2026, 11, 30)), "INV-2026-001")
        XCTAssertTrue(try BillableStore.load(from: Support.storeFile(in: dir)).ledger.isEmpty)
    }

    func testALedgerWriteFailureAfterSavingTheFileIsReportedHonestly() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        let folder = dir.appendingPathComponent("Billable")
        try FileManager.default.removeItem(at: folder)
        try Data().write(to: folder)
        model.finishExport(.success(URL(fileURLWithPath: "/tmp/x.pdf")))
        let error = try XCTUnwrap(model.error)
        XCTAssertTrue(error.hasPrefix("The PDF was saved as x.pdf, but the ledger could not be updated:"), error)
        XCTAssertTrue(error.hasSuffix("Treat INV-2026-001 as not recorded."), error)
        XCTAssertTrue(model.store.ledger.isEmpty)
        XCTAssertNil(model.lastIssued)
    }

    func testFinishExportWithNothingPendingDoesNothing() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        model.finishExport(.success(URL(fileURLWithPath: "/tmp/x.pdf")))
        XCTAssertNil(model.message)
        XCTAssertNil(model.error)
    }

    func testPanelDismissedBeforeLateSuccessStillRecordsTheInvoice() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        model.exporterDismissed()
        XCTAssertNil(model.exportItem)
        XCTAssertNotNil(model.dismissedItem)
        XCTAssertEqual(model.message, "Not issued unless the PDF was saved. INV-2026-001 is used only after a save.")
        model.finishExport(.success(URL(fileURLWithPath: "/tmp/late.pdf")))
        XCTAssertNil(model.dismissedItem)
        XCTAssertEqual(model.store.ledger.count, 1)
        XCTAssertNotNil(model.lastIssued)
    }

    func testDismissingWithoutAPendingItemIsANoOp() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        model.exporterDismissed()
        XCTAssertNil(model.dismissedItem)
        XCTAssertNil(model.message)
    }

    func testDismissingANonInvoiceExportStaysQuiet() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        try Support.issueAndSave(model)
        model.exportLines()
        model.message = nil
        model.exporterDismissed()
        XCTAssertNotNil(model.dismissedItem)
        XCTAssertNil(model.message)
    }

    func testExportsAreUnavailableUntilAnInvoiceIsIssued() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.exportLines()
        model.exportSnapshot()
        XCTAssertNil(model.exportItem)
    }

    func testLinesCSVExport() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        try Support.issueAndSave(model)
        model.exportLines()
        let item = try XCTUnwrap(model.exportItem)
        XCTAssertEqual(item.fileName, "INV-2026-001 lines.csv")
        XCTAssertEqual(item.type, .commaSeparatedText)
        XCTAssertTrue(String(decoding: item.data, as: UTF8.self).contains("INV-2026-001"))
        XCTAssertTrue(model.exporterShown)
        model.finishExport(.success(URL(fileURLWithPath: "/tmp/lines.csv")))
        XCTAssertEqual(model.message, "Saved lines.csv.")
        XCTAssertFalse(model.exporterShown)
    }

    func testSnapshotExportDecodesBackToTheSameInvoice() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        let invoice = try Support.issueAndSave(model)
        model.exportSnapshot()
        let item = try XCTUnwrap(model.exportItem)
        XCTAssertEqual(item.fileName, "INV-2026-001 snapshot.json")
        XCTAssertEqual(item.type, .json)
        XCTAssertEqual(try InvoiceSnapshot.decode(item.data).invoice, invoice)
    }

    func testNonInvoiceExportFailuresAreShownExceptCancellation() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        try Support.issueAndSave(model)
        model.exportLines()
        model.finishExport(.failure(CocoaError(.userCancelled)))
        XCTAssertNil(model.error)
        model.exportLines()
        model.finishExport(.failure(CocoaError(.fileWriteOutOfSpace)))
        XCTAssertNotNil(model.error)
    }
}
