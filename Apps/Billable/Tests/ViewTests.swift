import AppKit
import SwiftUI
import XCTest
import FoundryCore
import FoundryInvoice
@testable import Billable

/// Views are hosted off-screen and laid out so their bodies run for every state; the assertions check the
/// logic the views read from the model (rows, flags, notices) rather than pixels.
@MainActor
final class ViewTests: XCTestCase {
    private func render<V: View>(_ view: V, size: CGSize = CGSize(width: 1280, height: 800)) {
        let host = NSHostingView(rootView: view)
        host.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.15))
        host.layoutSubtreeIfNeeded()
        window.close()
    }

    private func northwindModel(prefs: Preferences = Preferences()) async throws -> BillableModel {
        let (model, _) = try await Support.importedModel(self, preferences: prefs)
        model.select(Support.northwind)
        return model
    }

    // MARK: Desk

    func testDeskShowsTheImportInvitationBeforeAnyFile() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        XCTAssertNil(model.selectedClient)
        render(LedgerDesk(model: model))
        model.reading = true
        render(LedgerDesk(model: model))
    }

    func testDeskRendersImportedClientsIssuedInvoicesAndStatusMessages() async throws {
        let model = try await northwindModel()
        try Support.issueAndSave(model)
        XCTAssertNotNil(model.message)
        render(LedgerDesk(model: model))
        model.message = nil
        render(LedgerDesk(model: model))
    }

    func testDeskShowsTheStoreProblemInsteadOfAMessage() throws {
        let dir = try Support.tempDir(self)
        let file = Support.storeFile(in: dir)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("nope".utf8).write(to: file)
        let model = try Support.makeModel(in: dir)
        XCTAssertNotNil(model.storeProblem)
        render(LedgerDesk(model: model))
    }

    func testPendingBoxIdentifiesTheSheetByFileName() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.read(try Support.writeCSV(in: dir, name: "next.csv"))
        await model.readTask?.value
        XCTAssertEqual(PendingBox(pending: try XCTUnwrap(model.pending)).id, "next.csv")
    }

    // MARK: Columns

    func testEntryRowsCarryTheInvoiceTheyWereBilledOn() async throws {
        let model = try await northwindModel()
        let view = EntryLedger(model: model)
        XCTAssertEqual(view.rows.count, 2)
        XCTAssertTrue(view.rows.allSatisfy { $0.billedOn == nil })
        let invoice = try Support.issueAndSave(model)
        XCTAssertEqual(view.rows.compactMap(\.billedOn), [invoice.number, invoice.number])
        XCTAssertEqual(Set(view.rows.map(\.id)), Set(model.clientEntries(in: model.period).map(\.id)))
        render(view)
        model.excluded = []
        render(view)
    }

    func testEntryLedgerRendersSearchMatchesTheNoMatchStateAndAFindRequest() async throws {
        let model = try await northwindModel()
        let view = EntryLedger(model: model)
        model.journalSearch = "design"
        XCTAssertEqual(view.rows.count, 1)
        render(view)
        model.journalSearch = "no such entry"
        XCTAssertTrue(view.rows.isEmpty)
        XCTAssertTrue(model.isJournalSearchActive)
        render(view)
        model.journalSearch = ""
        model.findEntries()
        XCTAssertTrue(model.findEntriesRequested)
        render(view)
        XCTAssertFalse(model.findEntriesRequested, "the journal consumes the focus request")
    }

    func testEntryLedgerRendersWithNoClientSelected() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        XCTAssertTrue(EntryLedger(model: model).rows.isEmpty)
        render(EntryLedger(model: model))
    }

    func testClientColumnRendersEmptyImportedAndIssuedStates() async throws {
        let empty = try Support.makeModel(in: try Support.tempDir(self))
        render(ClientColumn(model: empty), size: CGSize(width: 260, height: 600))
        let model = try await northwindModel()
        render(ClientColumn(model: model), size: CGSize(width: 260, height: 600))
        try Support.issueAndSave(model)
        XCTAssertEqual(model.store.ledger.count, 1)
        render(ClientColumn(model: model), size: CGSize(width: 260, height: 600))
    }

    // MARK: Invoice preview

    func testPreviewOffersShowInFinderAfterTheInvoicePDFIsSaved() async throws {
        let model = try await northwindModel()
        render(InvoicePreview(model: model), size: CGSize(width: 420, height: 900))
        try Support.issueAndSave(model)
        XCTAssertTrue(model.canRevealSavedPDF)
        render(InvoicePreview(model: model), size: CGSize(width: 420, height: 900))
    }


    func testPreviewExplainsWhyThereIsNoDraft() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        guard case .failure = model.draft else { return XCTFail("no client means no draft") }
        render(InvoicePreview(model: model), size: CGSize(width: 420, height: 800))
    }

    func testPreviewShowsDraftWithDiscountTaxRoundingAndRebillingWarning() async throws {
        let prefs = Preferences(rounding: RoundingRule(increment: .fifteen, direction: .up, scope: .perLine), grouping: .perEntry)
        let model = try await northwindModel(prefs: prefs)
        model.discountKind = .fixed
        model.discountText = "10"
        model.taxEnabled = true
        let draft = try model.draft.get()
        XCTAssertGreaterThan(draft.totals.discount, 0)
        XCTAssertNotNil(draft.request.tax)
        render(InvoicePreview(model: model), size: CGSize(width: 420, height: 1000))
        try Support.issueAndSave(model)
        model.excluded = []
        XCTAssertNotNil(model.doubleBilling?.warning)
        render(InvoicePreview(model: model), size: CGSize(width: 420, height: 1000))
    }

    func testPreviewShowsTaxWithoutDiscountAndCSVRates() async throws {
        let model = try await northwindModel()
        model.taxEnabled = true
        model.useCSVRates = true
        XCTAssertEqual(try model.draft.get().totals.discount, 0)
        render(InvoicePreview(model: model), size: CGSize(width: 420, height: 800))
    }

    func testPreviewInvalidDiscountShowsTheEngineMessage() async throws {
        let model = try await northwindModel()
        model.discountKind = .percent
        model.discountText = "abc"
        guard case .failure(let error) = model.draft else { return XCTFail("expected failure") }
        XCTAssertTrue(error.localizedDescription.hasPrefix("Invalid discount"))
        render(InvoicePreview(model: model), size: CGSize(width: 420, height: 800))
    }

    // MARK: Sheets

    func testMappingSheetRendersCleanAndProblemImports() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.read(try Support.writeCSV(in: dir))
        await model.readTask?.value
        render(MappingSheet(model: model), size: CGSize(width: 800, height: 600))
        // Unmapped required column: the preview fails and no Import button is offered.
        let unmapped = try XCTUnwrap(model.pending).mapping.assigning(.date, to: nil)
        model.pending?.mapping = unmapped
        render(MappingSheet(model: model), size: CGSize(width: 800, height: 600))
    }

    func testMappingSheetHandlesManyProblemsAmbiguousDatesAndAllReadRows() async throws {
        let (model, dir) = try await Support.importedModel(self)
        let broken = (0..<520).map { _ in ["bad", Support.northwind, "P", "d", "1:00:00"] }
        model.read(try Support.writeCSV(in: dir, name: "broken.csv", rows: broken))
        await model.readTask?.value
        let result = try model.preview(try XCTUnwrap(model.pending)).get()
        XCTAssertEqual(result.issues.count, 520)
        XCTAssertTrue(result.entries.isEmpty)
        render(MappingSheet(model: model), size: CGSize(width: 800, height: 600))

        let ambiguous = [["03/04/2026", Support.northwind, "P", "d", "1:00:00"]]
        model.read(try Support.writeCSV(in: dir, name: "ambiguous.csv", rows: ambiguous))
        await model.readTask?.value
        XCTAssertTrue(TimeImporter.dateReport(try XCTUnwrap(model.pending).table, mapping: try XCTUnwrap(model.pending).mapping).needsChoice)
        render(MappingSheet(model: model), size: CGSize(width: 800, height: 600))
        model.pending?.dateOrder = .dayFirst
        render(MappingSheet(model: model), size: CGSize(width: 800, height: 600))

        let clean = [["2026-11-03", Support.northwind, "P", "d", "1:00:00"]]
        model.read(try Support.writeCSV(in: dir, name: "clean.csv", rows: clean))
        await model.readTask?.value
        XCTAssertTrue(try model.preview(try XCTUnwrap(model.pending)).get().issues.isEmpty)
        render(MappingSheet(model: model), size: CGSize(width: 800, height: 600))
    }

    func testMappingSheetRendersNothingWithoutAPendingImport() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        XCTAssertNil(model.pending)
        render(MappingSheet(model: model), size: CGSize(width: 800, height: 600))
    }

    func testIssueSheetStatesForCleanRebillingAndMissingProfile() async throws {
        let model = try await northwindModel()
        render(IssueSheet(model: model), size: CGSize(width: 520, height: 700))
        try Support.issueAndSave(model, address: "1 Client Way")
        model.excluded = []
        XCTAssertNotNil(model.doubleBilling?.warning)
        render(IssueSheet(model: model), size: CGSize(width: 520, height: 700))
        var emptyProfile = model.store
        emptyProfile.profile = BusinessProfile()
        try model.commit(emptyProfile)
        XCTAssertTrue(model.store.profile.isEmpty)
        render(IssueSheet(model: model), size: CGSize(width: 520, height: 700))
    }

    func testIssueSheetWithoutADraftStillRenders() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        render(IssueSheet(model: model), size: CGSize(width: 520, height: 400))
    }

    // MARK: Settings

    func testSettingsRendersEveryTab() async throws {
        let model = try await northwindModel()
        render(SettingsView(model: model), size: CGSize(width: 620, height: 520))
        var edit = SettingsDraft(model.store)
        edit.overrides = [.init(client: "Northwind", project: "Audit", rate: "150")]
        let binding = Binding(get: { edit }, set: { edit = $0 })
        render(ProfileTab(edit: binding), size: CGSize(width: 620, height: 520))
        render(RatesTab(edit: binding), size: CGSize(width: 620, height: 520))
        render(DefaultsTab(edit: binding), size: CGSize(width: 620, height: 800))
    }

    func testSettingsDraftRoundTripsThroughTheModelStore() async throws {
        let model = try await northwindModel()
        var draft = SettingsDraft(model.store)
        draft.profile.name = "Renamed (fictitious)"
        try model.commit(try draft.applied(to: model.store))
        XCTAssertEqual(SettingsDraft(model.store).profile.name, "Renamed (fictitious)")
    }
}
