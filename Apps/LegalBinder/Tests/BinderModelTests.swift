import PDFKit
import XCTest
import FoundryDocuments
import FoundryUI
@testable import LegalBinder

@MainActor
final class BinderModelTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws { folder = try makeFolder() }

    private func pdf(_ name: String, _ pages: [String?] = ["Plain synthetic page"]) throws -> URL {
        try Fixtures.write(pages, named: name, in: folder)
    }

    private func scanned(_ model: BinderModel) async {
        model.scan()
        await settle { model.busy }
    }

    /// Alpha (clean + one SSN-like page) and Beta (one scanned page): two findings.
    private func flaggedModel() async throws -> BinderModel {
        let model = BinderModel()
        model.add([try pdf("Alpha.pdf", ["Clean page", "Ref \(Fixtures.ssn) filed"]), try pdf("Beta.pdf", [nil])])
        await scanned(model)
        XCTAssertNil(model.error)
        return model
    }

    private func cleanModel(_ names: [String] = ["Alpha.pdf", "Beta.pdf"]) async throws -> BinderModel {
        let model = BinderModel()
        model.add(try names.map { try pdf($0, ["Page one", "Page two"]) })
        await scanned(model)
        return model
    }

    // MARK: Value types

    func testExhibitNameStripsExtensionAndEqualityTracksScan() async throws {
        let url = try pdf("Smith Complaint.pdf")
        let a = Exhibit(url: url, granted: false)
        XCTAssertEqual(a.name, "Smith Complaint")
        XCTAssertEqual(a, a)
        XCTAssertNotEqual(a, Exhibit(url: url, granted: false), "each exhibit is its own identity")
        let scan = try await ExhibitEngine().scan([url])[0]
        var b = a
        b.scan = scan
        XCTAssertNotEqual(a, b, "a new scan changes the exhibit so the UI refreshes")
    }

    func testExhibitDetailStates() async throws {
        let url = try pdf("A.pdf", ["x", "y"])
        var exhibit = Exhibit(url: url, granted: false)
        XCTAssertEqual(exhibit.detail(range: nil, prefix: "EX-"), "Not scanned")
        exhibit.scan = try await ExhibitEngine().scan([url])[0]
        XCTAssertEqual(exhibit.detail(range: nil, prefix: "EX-"), "2 pages")
        let range = ExhibitRange.plan(names: ["A"], pageCounts: [2], start: 5)[0]
        XCTAssertEqual(exhibit.detail(range: range, prefix: "EX-"), "2 pages · EX-000005 – EX-000006")
        let single = try pdf("S.pdf", ["x"])
        var one = Exhibit(url: single, granted: false)
        one.scan = try await ExhibitEngine().scan([single])[0]
        XCTAssertEqual(one.detail(range: nil, prefix: "EX-"), "1 page")
    }

    func testFindingIdentityIsStablePerPageAndKind() {
        let id = UUID()
        let a = Finding(exhibitID: id, page: 3, kind: .possibleIdentifier)
        let b = Finding(exhibitID: id, page: 3, kind: .noText)
        XCTAssertNotEqual(a.id, b.id)
        XCTAssertEqual(a.id, Finding(exhibitID: id, page: 3, kind: .possibleIdentifier).id)
        XCTAssertEqual(Finding.Kind.noText.rawValue, "No text layer")
        XCTAssertEqual(Finding.Kind.possibleIdentifier.rawValue, "Possible identifier")
    }

    // MARK: Adding and removing

    func testAddKeepsOnlyNewPDFsAndSelectsFirst() throws {
        let model = BinderModel()
        let one = try pdf("One.pdf"), two = try pdf("Two.PDF")
        let note = folder.appendingPathComponent("notes.txt")
        try Data("x".utf8).write(to: note)
        model.add([note, one, two])
        XCTAssertEqual(model.exhibits.map(\.name), ["One", "Two"], "non-PDFs and duplicates are ignored, extension case-insensitive")
        XCTAssertEqual(model.selection, model.exhibits.first?.id)
        XCTAssertEqual(model.selected?.name, "One")
        model.add([one, note])
        XCTAssertEqual(model.exhibits.count, 2, "re-adding a known file changes nothing")
    }

    func testAddRecognisesTheSameFileThroughADifferentPath() throws {
        let model = BinderModel()
        let one = try pdf("One.pdf")
        model.add([one])
        model.add([folder.appendingPathComponent("../\(folder.lastPathComponent)/One.pdf")])
        XCTAssertEqual(model.exhibits.count, 1)
    }

    func testAddKeepsExistingSelection() throws {
        let model = BinderModel()
        model.add([try pdf("One.pdf")])
        let first = model.selection
        model.add([try pdf("Two.pdf")])
        XCTAssertEqual(model.selection, first)
    }

    func testAddInvalidatesScanReviewAcknowledgementAndOutput() async throws {
        let model = try await flaggedModel()
        let finding = try XCTUnwrap(model.findings.first)
        model.toggleReviewed(finding)
        model.acknowledged = true
        model.output = ExportDocument(data: Data([1]))
        model.add([try pdf("Gamma.pdf")])
        XCTAssertFalse(model.scanned)
        XCTAssertTrue(model.reviewed.isEmpty)
        XCTAssertFalse(model.acknowledged)
        XCTAssertNil(model.output)
        XCTAssertTrue(model.exhibits.allSatisfy { $0.scan == nil })
        XCTAssertFalse(model.canBuild)
    }

    func testRemoveReselectsAndInvalidates() async throws {
        let model = try await cleanModel(["A.pdf", "B.pdf", "C.pdf"])
        let ids = model.exhibits.map(\.id)
        model.acknowledged = true
        model.remove([ids[0]])
        XCTAssertEqual(model.exhibits.map(\.name), ["B", "C"])
        XCTAssertEqual(model.selection, ids[1], "removing the selected exhibit selects the next first one")
        XCTAssertFalse(model.scanned)
        XCTAssertFalse(model.acknowledged)
        model.selection = ids[2]
        model.remove([ids[1]])
        XCTAssertEqual(model.selection, ids[2], "removing another exhibit keeps the selection")
        model.remove([ids[2]])
        XCTAssertNil(model.selection)
        XCTAssertTrue(model.exhibits.isEmpty)
        XCTAssertEqual(model.ledgerStatus, "Add exhibits to begin.")
    }

    func testRemoveOfUnknownIDsChangesNothing() async throws {
        let model = try await cleanModel()
        model.remove([UUID()])
        XCTAssertTrue(model.scanned, "an unknown id must not throw away reviewed scans")
        XCTAssertEqual(model.exhibits.count, 2)
    }

    func testRemoveNeverDeletesTheSourceFile() async throws {
        let model = BinderModel()
        let url = try pdf("Keep.pdf")
        model.add([url])
        model.remove([model.exhibits[0].id])
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
    }

    func testRemoveReleasesGrantedAccess() throws {
        let model = BinderModel()
        model.exhibits = [Exhibit(url: try pdf("G.pdf"), granted: true)]
        model.remove([model.exhibits[0].id])
        XCTAssertTrue(model.exhibits.isEmpty)
    }

    // MARK: Ordering

    func testMoveAndMoveSelectedReorderAndDiscardOutputButKeepScans() async throws {
        let model = try await cleanModel(["A.pdf", "B.pdf", "C.pdf"])
        model.output = ExportDocument(data: Data([1]))
        model.move(from: IndexSet(integer: 0), to: 3)
        XCTAssertEqual(model.exhibits.map(\.name), ["B", "C", "A"])
        XCTAssertNil(model.output, "a reorder makes any built output stale")
        XCTAssertTrue(model.scanned, "reorder does not require a rescan")

        model.selection = model.exhibits[2].id
        model.moveSelected(by: -1)
        XCTAssertEqual(model.exhibits.map(\.name), ["B", "A", "C"])
        model.moveSelected(by: -1)
        XCTAssertEqual(model.exhibits.map(\.name), ["A", "B", "C"])
        model.moveSelected(by: -1)
        XCTAssertEqual(model.exhibits.map(\.name), ["A", "B", "C"], "moving past the top is a no-op")
        model.selection = model.exhibits[2].id
        model.moveSelected(by: 1)
        XCTAssertEqual(model.exhibits.map(\.name), ["A", "B", "C"], "moving past the bottom is a no-op")
        model.selection = nil
        model.moveSelected(by: 1)
        XCTAssertEqual(model.exhibits.map(\.name), ["A", "B", "C"], "without a selection nothing moves")
    }

    func testReorderingChangesPlannedBatesRanges() async throws {
        let model = BinderModel()
        model.add([try pdf("Long.pdf", ["a", "b", "c"]), try pdf("Short.pdf", ["a"])])
        await scanned(model)
        XCTAssertEqual(model.ranges.map(\.name), ["Long", "Short"])
        XCTAssertEqual(model.ranges.map(\.firstNumber), [1, 4])
        model.selection = model.exhibits[1].id
        model.moveSelected(by: -1)
        XCTAssertEqual(model.ranges.map(\.name), ["Short", "Long"])
        XCTAssertEqual(model.ranges.map(\.firstNumber), [1, 2])
    }

    func testEditsAreBlockedWhileBusy() async throws {
        let model = try await cleanModel(["A.pdf", "B.pdf"])
        let extra = try pdf("Extra.pdf")
        let finding = Finding(exhibitID: model.exhibits[0].id, page: 1, kind: .noText)
        model.busy = true
        model.add([extra])
        model.remove([model.exhibits[0].id])
        model.move(from: IndexSet(integer: 0), to: 2)
        model.selection = model.exhibits[1].id
        model.moveSelected(by: -1)
        model.toggleReviewed(finding)
        model.scan()
        model.build()
        XCTAssertEqual(model.exhibits.map(\.name), ["A", "B"])
        XCTAssertTrue(model.reviewed.isEmpty)
        XCTAssertTrue(model.scanned, "a blocked edit must not discard scans")
        model.busy = false
    }

    // MARK: Scanning and findings

    func testScanFlagsIdentifiersAndTextlessPages() async throws {
        let model = try await flaggedModel()
        XCTAssertTrue(model.scanned)
        XCTAssertEqual(model.totalPages, 3)
        let alpha = model.exhibits[0].id, beta = model.exhibits[1].id
        XCTAssertEqual(model.findings.map(\.exhibitID), [alpha, beta])
        XCTAssertEqual(model.findings.map(\.page), [2, 1])
        XCTAssertEqual(model.findings.map(\.kind), [.possibleIdentifier, .noText])
        XCTAssertEqual(model.openFindings, 2)
        XCTAssertFalse(model.busy)
    }

    func testScanReportsUnreadableSourceAndLeavesNothingScanned() async throws {
        let model = BinderModel()
        let bad = folder.appendingPathComponent("Broken.pdf")
        try Data("not a pdf".utf8).write(to: bad)
        model.add([try pdf("Fine.pdf"), bad])
        await scanned(model)
        XCTAssertEqual(model.error, ReportError.invalidInput.errorDescription)
        XCTAssertFalse(model.scanned, "a partial scan is never treated as scanned")
        XCTAssertEqual(model.ledgerStatus, "Not scanned. Scan text (⌘R) to list possible identifiers and text-less pages.")
        XCTAssertFalse(model.busy)
    }

    func testScanWithoutExhibitsDoesNothing() {
        let model = BinderModel()
        model.scan()
        XCTAssertFalse(model.busy)
        XCTAssertFalse(model.scanned)
    }

    func testCancelledScanLeavesNoErrorAndNoScan() async throws {
        let model = BinderModel()
        model.add([try pdf("A.pdf"), try pdf("B.pdf")])
        model.scan()
        model.cancel()
        await settle { model.busy }
        XCTAssertNil(model.error, "cancelling is not an error")
        XCTAssertFalse(model.scanned)
    }

    func testRescanResetsEveryReviewDisposition() async throws {
        let model = try await flaggedModel()
        model.findings.forEach { model.toggleReviewed($0) }
        model.acknowledged = true
        XCTAssertEqual(model.openFindings, 0)
        await scanned(model)
        XCTAssertTrue(model.reviewed.isEmpty, "a new scan is new evidence")
        XCTAssertFalse(model.acknowledged)
        XCTAssertEqual(model.openFindings, 2)
    }

    func testLedgerStatusNeverTreatsNoFlagsAsAssurance() async throws {
        let model = BinderModel()
        XCTAssertEqual(model.ledgerStatus, "Add exhibits to begin.")
        model.add([try pdf("A.pdf")])
        XCTAssertTrue(model.ledgerStatus.hasPrefix("Not scanned."))
        await scanned(model)
        XCTAssertEqual(model.ledgerStatus, "No flags found. That is not assurance: review every page yourself.")
        let flagged = try await flaggedModel()
        XCTAssertEqual(flagged.ledgerStatus, "2 of 2 items still to review · ⌘] next")
        flagged.toggleReviewed(flagged.findings[0])
        XCTAssertEqual(flagged.ledgerStatus, "1 of 2 items still to review · ⌘] next")
    }

    func testToggleReviewedFlipsAndOpenCountFollows() async throws {
        let model = try await flaggedModel()
        let first = model.findings[0]
        model.toggleReviewed(first)
        XCTAssertTrue(model.reviewed.contains(first.id))
        XCTAssertEqual(model.openFindings, 1)
        model.toggleReviewed(first)
        XCTAssertFalse(model.reviewed.contains(first.id))
        XCTAssertEqual(model.openFindings, 2)
    }

    func testFindingsIgnoreUnscannedExhibits() throws {
        let model = BinderModel()
        model.add([try pdf("A.pdf")])
        XCTAssertTrue(model.findings.isEmpty)
        XCTAssertEqual(model.openFindings, 0)
        XCTAssertEqual(model.totalPages, 0)
        XCTAssertTrue(model.ranges.isEmpty)
    }

    // MARK: Navigation

    func testJumpSelectsExhibitAndZeroBasedPage() async throws {
        let model = try await flaggedModel()
        model.jump(to: model.findings[0])
        XCTAssertEqual(model.selection, model.exhibits[0].id)
        XCTAssertEqual(model.focusedPage, 1)
    }

    func testStepCyclesOpenFindingsBothWays() async throws {
        let model = try await flaggedModel()
        model.selection = nil
        model.step(finding: 1)
        XCTAssertEqual(model.selection, model.exhibits[0].id)
        XCTAssertEqual(model.focusedPage, 1)
        model.step(finding: 1)
        XCTAssertEqual(model.selection, model.exhibits[1].id)
        XCTAssertEqual(model.focusedPage, 0)
        model.step(finding: 1)
        XCTAssertEqual(model.selection, model.exhibits[0].id, "wraps forward")
        model.step(finding: -1)
        XCTAssertEqual(model.selection, model.exhibits[1].id, "wraps backward")
    }

    func testStepBackwardFromNoCurrentFindingStartsAtFirst() async throws {
        let model = try await flaggedModel()
        model.selection = model.exhibits[0].id
        model.focusedPage = 0
        model.step(finding: -1)
        XCTAssertEqual(model.selection, model.exhibits[1].id, "from no current finding, previous wraps to the last")
    }

    func testStepSkipsReviewedFindingsThenFallsBackToAll() async throws {
        let model = try await flaggedModel()
        model.toggleReviewed(model.findings[0])
        model.step(finding: 1)
        XCTAssertEqual(model.selection, model.exhibits[1].id, "only the open finding is visited")
        model.toggleReviewed(model.findings[1])
        model.selection = model.exhibits[0].id
        model.focusedPage = 1
        model.step(finding: 1)
        XCTAssertEqual(model.selection, model.exhibits[1].id, "with all reviewed, stepping walks every finding")
    }

    func testStepWithoutFindingsDoesNothing() async throws {
        let model = try await cleanModel()
        let before = (model.selection, model.focusedPage)
        model.step(finding: 1)
        XCTAssertEqual(model.selection, before.0)
        XCTAssertEqual(model.focusedPage, before.1)
    }

    // MARK: Export gating and plan

    func testPrefixValidationRules() {
        let model = BinderModel()
        XCTAssertTrue(model.prefixValid)
        for good in ["A", "EX-", "smith_2026", String(repeating: "a", count: 24)] {
            model.prefix = good
            XCTAssertTrue(model.prefixValid, good)
        }
        for bad in ["", " ", "EX 1", "a/b", "é", "../x", String(repeating: "a", count: 25), "A\n"] {
            model.prefix = bad
            XCTAssertFalse(model.prefixValid, bad)
        }
    }

    func testBuildIsGatedByEveryReviewCondition() async throws {
        let model = try await flaggedModel()
        XCTAssertFalse(model.canBuild, "open findings and no acknowledgement")
        model.findings.forEach { model.toggleReviewed($0) }
        XCTAssertFalse(model.canBuild, "reviewed but not acknowledged")
        model.acknowledged = true
        XCTAssertTrue(model.canBuild)
        model.prefix = "bad prefix"
        XCTAssertFalse(model.canBuild)
        model.prefix = "SMITH-"
        for start in [0, -1, 999_500] {
            model.start = start
            XCTAssertFalse(model.canBuild, "start \(start)")
        }
        for start in [1, 999_499] {
            model.start = start
            XCTAssertTrue(model.canBuild, "start \(start)")
        }
        model.busy = true
        XCTAssertFalse(model.canBuild)
        model.busy = false
        model.start = 1
        model.build()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertNotNil(model.output)
    }

    func testCannotBuildBeforeScanning() throws {
        let model = BinderModel()
        model.add([try pdf("A.pdf")])
        model.acknowledged = true
        XCTAssertFalse(model.canBuild)
        model.build()
        XCTAssertNil(model.output)
        XCTAssertFalse(model.busy)
        XCTAssertFalse(BinderModel().canBuild, "an empty binder cannot build")
    }

    func testPlanSummaryAndRanges() async throws {
        let model = BinderModel()
        XCTAssertEqual(model.planSummary, "Scan to plan Bates numbers.")
        model.add([try pdf("A.pdf", ["a", "b"]), try pdf("B.pdf", ["c"])])
        XCTAssertEqual(model.planSummary, "Scan to plan Bates numbers.")
        await scanned(model)
        model.prefix = "SMITH-"
        model.start = 40
        XCTAssertEqual(model.planSummary, "2 exhibits · 3 pages\nSMITH-000040 – SMITH-000042")
        model.options.labelStyle = .numbers
        XCTAssertEqual(model.ranges.map(\.label), ["1", "2"])
        model.options.labelStyle = .letters
        XCTAssertEqual(model.ranges.map(\.label), ["A", "B"])
    }

    // MARK: Building

    func testBuildProducesBookmarkedBatesNumberedPDFAndLeavesSourcesUntouched() async throws {
        let model = try await cleanModel(["Alpha.pdf", "Beta.pdf"])
        let hashes = try model.exhibits.map { try Fixtures.sha256($0.url) }
        model.prefix = "SMITH-"
        model.start = 10
        model.acknowledged = true
        XCTAssertTrue(model.canBuild)
        model.build()
        XCTAssertTrue(model.busy)
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertTrue(model.exporting, "the save panel is requested only after a successful build")
        let data = try XCTUnwrap(model.output?.data)
        let doc = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertEqual(doc.pageCount, 5, "index page plus four exhibit pages")
        XCTAssertEqual(doc.outlineRoot?.numberOfChildren, 3)
        XCTAssertEqual(doc.page(at: 1)?.string?.contains("SMITH-000010"), true)
        XCTAssertEqual(doc.page(at: 4)?.string?.contains("SMITH-000013"), true)
        XCTAssertEqual(try model.exhibits.map { try Fixtures.sha256($0.url) }, hashes, "originals are never modified")
        model.invalidateOutput()
        XCTAssertNil(model.output)
    }

    func testBuildHonoursNoIndexNoLabelOptions() async throws {
        let model = try await cleanModel(["Alpha.pdf"])
        model.options = BinderOptions(labelExhibits: false, includeIndex: false, labelStyle: .numbers)
        model.acknowledged = true
        model.build()
        await settle { model.busy }
        let doc = try XCTUnwrap(PDFDocument(data: try XCTUnwrap(model.output?.data)))
        XCTAssertEqual(doc.pageCount, 2)
        XCTAssertEqual(doc.outlineRoot?.child(at: 0)?.label, "Alpha")
    }

    func testBuildAfterSourceChangedReportsErrorAndRequiresRescan() async throws {
        let model = try await cleanModel(["Alpha.pdf", "Beta.pdf"])
        model.acknowledged = true
        try Fixtures.pdf(["Tampered after review"]).write(to: model.exhibits[0].url)
        model.build()
        await settle { model.busy }
        XCTAssertEqual(model.error, ReportError.sourceChanged.errorDescription)
        XCTAssertNil(model.output, "no output from changed evidence")
        XCTAssertFalse(model.exporting)
        XCTAssertFalse(model.scanned, "reviewed scans are discarded")
        XCTAssertFalse(model.acknowledged)
        XCTAssertFalse(model.canBuild)
    }

    func testBuildTooManyPagesReportsErrorWithoutOutput() async throws {
        let model = BinderModel()
        model.add([try pdf("Big.pdf", Array(repeating: "page", count: 501))])
        await scanned(model)
        model.acknowledged = true
        model.build()
        await settle { model.busy }
        XCTAssertEqual(model.error, ReportError.tooManyPages.errorDescription)
        XCTAssertNil(model.output)
        XCTAssertFalse(model.exporting)
    }

    func testCancelledBuildProducesNothingAndNoError() async throws {
        let model = try await cleanModel()
        model.acknowledged = true
        model.build()
        model.cancel()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertNil(model.output)
        XCTAssertFalse(model.exporting)
    }

    func testBuildDiscardsPreviousOutputImmediately() async throws {
        let model = try await cleanModel()
        model.acknowledged = true
        model.output = ExportDocument(data: Data([9]))
        model.build()
        XCTAssertNil(model.output)
        await settle { model.busy }
        XCTAssertNotNil(model.output)
    }

    func testAnUnreviewedBuildCannotBeRequested() async throws {
        let model = try await flaggedModel()
        model.acknowledged = true
        model.build()
        XCTAssertFalse(model.busy)
        XCTAssertNil(model.output, "open findings block export even when acknowledged")
    }

    // MARK: Panel and drop outcomes

    private struct Boom: LocalizedError { var errorDescription: String? { "Synthetic panel failure" } }

    func testImportFinishedAddsChosenFilesOrReportsFailure() throws {
        let model = BinderModel()
        model.importFinished(.success([try pdf("A.pdf")]))
        XCTAssertEqual(model.exhibits.map(\.name), ["A"])
        XCTAssertNil(model.error)
        model.importFinished(.failure(Boom()))
        XCTAssertEqual(model.error, "Synthetic panel failure")
        XCTAssertEqual(model.exhibits.count, 1)
    }

    func testExportFinishedAlwaysDiscardsOutputAndReportsOnlyFailures() {
        let model = BinderModel()
        model.output = ExportDocument(data: Data([1]))
        model.exportFinished(.success(folder))
        XCTAssertNil(model.output)
        XCTAssertNil(model.error)
        model.output = ExportDocument(data: Data([1]))
        model.exportFinished(.failure(Boom()))
        XCTAssertNil(model.output)
        XCTAssertEqual(model.error, "Synthetic panel failure")
    }

    func testErrorShownMirrorsErrorAndDismissalClearsIt() {
        let model = BinderModel()
        XCTAssertFalse(model.errorShown)
        model.error = "x"
        XCTAssertTrue(model.errorShown)
        model.errorShown = true
        XCTAssertEqual(model.error, "x")
        model.errorShown = false
        XCTAssertNil(model.error)
    }

    func testDropAddsFilesUnlessBusy() throws {
        let model = BinderModel()
        XCTAssertTrue(model.drop([try pdf("A.pdf")]))
        XCTAssertEqual(model.exhibits.count, 1)
        model.busy = true
        XCTAssertFalse(model.drop([try pdf("B.pdf")]))
        XCTAssertEqual(model.exhibits.count, 1)
        model.busy = false
    }

    #if DEBUG
    func testLoadDemoAddsSortedPDFsSkipsBinderOutputsAndScans() async throws {
        let dir = try makeFolder()
        try Fixtures.write(["b"], named: "02 B.pdf", in: dir)
        try Fixtures.write(["a"], named: "01 A.pdf", in: dir)
        try Fixtures.write(["x"], named: "Smith Binder.pdf", in: dir)
        try Data("n".utf8).write(to: dir.appendingPathComponent("readme.txt"))
        let model = BinderModel()
        model.loadDemo(from: dir.path)
        await settle { model.busy }
        XCTAssertEqual(model.exhibits.map(\.name), ["01 A", "02 B"])
        XCTAssertEqual(model.prefix, "SMITH")
        XCTAssertTrue(model.scanned)
    }

    func testLoadDemoWithMissingFolderIsANoOp() {
        let model = BinderModel()
        model.loadDemo(from: "/nonexistent/legalbinder-demo")
        XCTAssertTrue(model.exhibits.isEmpty)
        XCTAssertEqual(model.prefix, "EX-")
    }
    #endif
}
