import PDFKit
import XCTest
import FoundryCore
import FoundryMerge
@testable import FormMerge

@MainActor
final class WorkspaceModelTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws { directory = try Fixtures.directory() }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    // MARK: Small types

    func testImportTargetsAcceptTheRightTypes() {
        XCTAssertEqual(ImportTarget.template.types, [.pdf])
        XCTAssertTrue(ImportTarget.csv.types.contains(.commaSeparatedText))
        XCTAssertTrue(ImportTarget.csv.types.contains(.tabSeparatedText))
        XCTAssertTrue(ImportTarget.csv.types.contains(.plainText))
        XCTAssertEqual(ImportTarget.folder.types, [.folder])
        XCTAssertEqual(ImportTarget.csv.id, .csv)
    }

    func testInspectorTabsHaveStableTitlesAndIds() {
        XCTAssertEqual(InspectorTab.allCases.map(\.rawValue), ["Mapping", "Rows", "Check", "Results"])
        XCTAssertEqual(InspectorTab.check.id, "Check")
    }

    func testFreshModelIsEmptyAndCannotMerge() {
        let model = WorkspaceModel()
        XCTAssertNil(model.template)
        XCTAssertNil(model.plan)
        XCTAssertEqual(model.rowCount, 0)
        XCTAssertFalse(model.canMerge)
        XCTAssertNil(model.previewFileName())
        XCTAssertNil(model.logDocumentData())
        XCTAssertEqual(model.inspectorTab, .mapping)
    }

    // MARK: Loading

    func testLoadingATemplateShowsItWithoutAPlanOrReport() async throws {
        let model = WorkspaceModel()
        model.importChosen(try Fixtures.templateFile(in: directory, named: "Enrolment.pdf"), as: .template)
        XCTAssertTrue(model.isLoading)
        await waitUntil("template and preview") { model.template != nil && model.previewDocument != nil }
        XCTAssertFalse(model.isLoading)
        XCTAssertEqual(model.templateName, "Enrolment.pdf")
        XCTAssertEqual(model.template?.fields.map(\.name), ["First Name", "Amount", "Member"])
        XCTAssertNil(model.plan)
        XCTAssertNil(model.report)
        XCTAssertTrue(model.previewIssues.isEmpty)
        XCTAssertEqual(model.mapping, FieldMapping())
        XCTAssertNil(model.alert)
    }

    func testAnUnreadableTemplateRaisesAnAlertNamingTheFileAndKeepsTheModelEmpty() async throws {
        let model = WorkspaceModel()
        let bad = try Fixtures.write(Data("not a pdf".utf8), named: "broken.pdf", in: directory)
        model.importChosen(bad, as: .template)
        await waitUntil("alert") { model.alert != nil }
        XCTAssertTrue(model.alert?.hasPrefix("Cannot use “broken.pdf”: ") == true)
        XCTAssertNil(model.template)
        XCTAssertEqual(model.templateName, "")
        XCTAssertFalse(model.isLoading)
    }

    func testAMissingTemplateFileRaisesAnAlert() async {
        let model = WorkspaceModel()
        model.importChosen(directory.appendingPathComponent("gone.pdf"), as: .template)
        await waitUntil("alert") { model.alert != nil }
        XCTAssertTrue(model.alert?.contains("gone.pdf") == true)
        XCTAssertNil(model.template)
    }

    func testAPDFWithoutFieldsIsRefused() async throws {
        let blank = PDFDocument()
        blank.insert(PDFPage(), at: 0)
        let url = try Fixtures.write(try XCTUnwrap(blank.dataRepresentation()), named: "blank.pdf", in: directory)
        let model = WorkspaceModel()
        model.importChosen(url, as: .template)
        await waitUntil("alert") { model.alert != nil }
        XCTAssertNil(model.template)
    }

    func testLoadingACSVNumbersRowsFromOneAndMapsAutomatically() async throws {
        let model = try await loadedModel(in: directory)
        XCTAssertEqual(model.csvName, "people.csv")
        XCTAssertEqual(model.rowCount, 3)
        XCTAssertEqual(model.rowItems.map(\.id), [1, 2, 3])
        XCTAssertEqual(model.rowItems[1].values, ["Alan", "99", "no"])
        XCTAssertEqual(model.mapping.column(for: "First Name"), "first_name")
        XCTAssertTrue(model.mapping.isAutomatic("First Name"))
        XCTAssertEqual(model.mapping.column(for: "Member"), "member")
        XCTAssertEqual(model.inspectorTab, .mapping)
        XCTAssertEqual(model.previewRow, 1)
        XCTAssertNotNil(model.plan)
    }

    func testLoadingACSVSwitchesBackToTheMappingTray() async throws {
        let model = WorkspaceModel()
        model.inspectorTab = .results
        model.importChosen(try Fixtures.csvFile(in: directory), as: .csv)
        await waitUntil("csv") { model.table != nil }
        XCTAssertEqual(model.inspectorTab, .mapping)
        XCTAssertNil(model.plan, "no template yet, so no plan")
        XCTAssertNil(model.report)
    }

    func testAnUnreadableCSVRaisesAnAlertAndKeepsThePreviousTable() async throws {
        let model = try await loadedModel(in: directory)
        model.importChosen(directory.appendingPathComponent("missing.csv"), as: .csv)
        await waitUntil("alert") { model.alert != nil }
        XCTAssertTrue(model.alert?.hasPrefix("Cannot read “missing.csv”: ") == true)
        XCTAssertEqual(model.csvName, "people.csv")
        XCTAssertEqual(model.rowCount, 3)
        XCTAssertFalse(model.isLoading)
    }

    func testReplacingTheCSVResetsMappingExclusionsPreviewAndSummary() async throws {
        let model = try await loadedModel(in: directory)
        model.setIncluded(false, row: 2)
        model.showRow(3)
        XCTAssertEqual(model.previewRow, 3)
        let replacement = try Fixtures.csvFile("first_name,Amount,member\nZed,1,yes\n", in: directory, named: "other.csv")
        model.importChosen(replacement, as: .csv)
        await waitUntil("new csv") { model.csvName == "other.csv" && model.report?.includedRows == [1] }
        XCTAssertEqual(model.rowCount, 1)
        XCTAssertTrue(model.excludedRows.isEmpty)
        XCTAssertEqual(model.previewRow, 1)
        XCTAssertNil(model.summary)
    }

    func testChoosingAFolderStoresIt() {
        let model = WorkspaceModel()
        model.importChosen(directory, as: .folder)
        XCTAssertEqual(model.folder, directory)
    }

    // MARK: Mapping and row inclusion

    func testAssigningAColumnReplacesTheAutomaticMatchAndRevalidates() async throws {
        let model = try await loadedModel(in: directory)
        model.assign("Amount", to: "First Name")
        XCTAssertEqual(model.mapping.column(for: "First Name"), "Amount")
        XCTAssertFalse(model.mapping.isAutomatic("First Name"))
        model.assign(nil, to: "Amount")
        XCTAssertNil(model.mapping.column(for: "Amount"))
        await waitUntil("report to list Amount as unmapped") { model.report?.unmappedFields.contains("Amount") == true }
    }

    func testExcludingAndIncludingRowsUpdatesTheReport() async throws {
        let model = try await loadedModel(in: directory)
        model.setIncluded(false, row: 2)
        XCTAssertEqual(model.excludedRows, [2])
        await waitUntil("report without row 2") { model.report?.includedRows == [1, 3] }
        model.setIncluded(true, row: 2)
        XCTAssertTrue(model.excludedRows.isEmpty)
        await waitUntil("report with row 2") { model.report?.includedRows == [1, 2, 3] }
    }

    func testExcludeRowsWithProblemsRemovesOnlyTheBadRowsAndMakesTheJobMergeable() async throws {
        let model = try await loadedModel(in: directory)
        // Row 3's Amount is 8 characters in a field limited to 5.
        XCTAssertEqual(model.report?.rowsWithErrors, [3])
        XCTAssertFalse(model.report?.canMerge ?? true)
        model.excludeRowsWithProblems()
        XCTAssertEqual(model.excludedRows, [3])
        await waitUntil("clean report") { model.report?.canMerge == true }
        XCTAssertEqual(model.report?.includedRows, [1, 2])
    }

    func testExcludeRowsWithProblemsDoesNothingWhenThereAreNone() async throws {
        let model = try await loadedModel(csv: "first_name,Amount,member\nAda,1,yes\n", in: directory)
        model.excludeRowsWithProblems()
        XCTAssertTrue(model.excludedRows.isEmpty)
        let empty = WorkspaceModel()
        empty.excludeRowsWithProblems()
        XCTAssertTrue(empty.excludedRows.isEmpty)
    }

    func testIncludeAllRowsClearsExclusions() async throws {
        let model = try await loadedModel(in: directory)
        model.setIncluded(false, row: 1)
        model.setIncluded(false, row: 2)
        model.includeAllRows()
        XCTAssertTrue(model.excludedRows.isEmpty)
        await waitUntil("all rows back") { model.report?.includedRows == [1, 2, 3] }
    }

    // MARK: Preview

    func testShowRowClampsToTheValidRange() async throws {
        let model = try await loadedModel(in: directory)
        model.showRow(2)
        XCTAssertEqual(model.previewRow, 2)
        model.showRow(99)
        XCTAssertEqual(model.previewRow, 3)
        model.showRow(-4)
        XCTAssertEqual(model.previewRow, 1)
    }

    func testShowRowIgnoredWithoutRows() {
        let model = WorkspaceModel()
        model.showRow(5)
        XCTAssertEqual(model.previewRow, 1)
    }

    func testStepMovesByDeltaAndStopsAtTheEnds() async throws {
        let model = try await loadedModel(in: directory)
        model.step(-1)
        XCTAssertEqual(model.previewRow, 1)
        model.step(1)
        model.step(1)
        model.step(1)
        XCTAssertEqual(model.previewRow, 3)
    }

    func testPreviewShowsTheFilledValuesAndLocksTheFields() async throws {
        let model = try await loadedModel(in: directory)
        await waitUntil("row 1 preview") { Self.value("First Name", in: model.previewDocument) == "Ada" }
        XCTAssertEqual(Self.value("Amount", in: model.previewDocument), "120")
        XCTAssertTrue(model.previewIssues.isEmpty)
        let annotations = model.previewDocument?.page(at: 0)?.annotations ?? []
        XCTAssertFalse(annotations.isEmpty)
        XCTAssertTrue(annotations.allSatisfy(\.isReadOnly), "preview fields must be locked")
        model.showRow(2)
        await waitUntil("row 2 preview") { Self.value("First Name", in: model.previewDocument) == "Alan" }
    }

    func testPreviewOfAProblemRowListsTheIssueAndLeavesTheValueBlank() async throws {
        let model = try await loadedModel(in: directory)
        model.showRow(3)
        await waitUntil("issues for row 3") { !model.previewIssues.isEmpty }
        XCTAssertEqual(model.previewIssues.first?.field, "Amount")
        XCTAssertEqual(model.previewIssues.first?.row, 3)
        await waitUntil("blank Amount") { Self.value("Amount", in: model.previewDocument).isEmpty }
        XCTAssertEqual(Self.value("First Name", in: model.previewDocument), "Grace")
    }

    func testOnlyTheLatestPreviewRequestIsPublished() async throws {
        let model = try await loadedModel(in: directory)
        model.showRow(2)
        model.showRow(1)
        model.showRow(2)
        await waitUntil("row 2 preview") { Self.value("First Name", in: model.previewDocument) == "Alan" }
        try await Task.sleep(for: .milliseconds(300))
        XCTAssertEqual(Self.value("First Name", in: model.previewDocument), "Alan")
        XCTAssertEqual(model.previewRow, 2)
    }

    func testTemplateOnlyPreviewIsTheBlankTemplate() async throws {
        let model = WorkspaceModel()
        model.importChosen(try Fixtures.templateFile(in: directory), as: .template)
        await waitUntil("preview") { model.previewDocument != nil }
        XCTAssertEqual(Self.value("First Name", in: model.previewDocument), "")
    }

    func testPreviewFileNameFollowsThePatternAndOutputMode() async throws {
        let model = try await loadedModel(in: directory)
        model.settings.namePattern = "{first_name}"
        XCTAssertEqual(model.previewFileName(), "Ada.pdf")
        model.showRow(2)
        XCTAssertEqual(model.previewFileName(), "Alan.pdf")
        model.showRow(1)
        model.setIncluded(false, row: 1)
        XCTAssertNil(model.previewFileName(), "an excluded row has no file")
        model.settings.output = .combinedPDF
        XCTAssertNil(model.previewFileName(), "combined output has no per-row names")
    }

    func testChangingSettingsRevalidatesButSettingTheSameValueDoesNot() async throws {
        let model = try await loadedModel(in: directory)
        model.settings.combinedFileName = ""
        model.settings.output = .combinedPDF
        await waitUntil("combined name problem") { model.report?.planErrors.isEmpty == false }
        model.settings.output = .combinedPDF // unchanged: no work, state stays
        XCTAssertEqual(model.settings.output, .combinedPDF)
        model.settings.combinedFileName = "All"
        await waitUntil("plan errors cleared") { model.report?.planErrors.isEmpty == true }
    }

    // MARK: Merge

    func testMergeIsRefusedUntilAFolderIsChosenAndTheChecksPass() async throws {
        let model = try await loadedModel(in: directory)
        XCTAssertFalse(model.canMerge)
        model.merge()
        XCTAssertFalse(model.isRunning)
        XCTAssertNil(model.summary)
        model.excludeRowsWithProblems()
        await waitUntil("clean report") { model.report?.canMerge == true }
        XCTAssertFalse(model.canMerge, "still no folder")
        model.importChosen(directory, as: .folder)
        XCTAssertTrue(model.canMerge)
    }

    func testMergeWritesOneFilePerIncludedRowAndPublishesTheSummary() async throws {
        let model = try await loadedModel(in: directory)
        model.excludeRowsWithProblems()
        await waitUntil("clean report") { model.report?.canMerge == true }
        model.settings.namePattern = "{first_name}"
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        model.inspectorTab = .check
        model.merge()
        XCTAssertTrue(model.isRunning)
        XCTAssertEqual(model.progress, JobProgress(completed: 0, total: 2))
        XCTAssertEqual(model.inspectorTab, .results)
        XCTAssertFalse(model.canMerge, "cannot start a second merge while running")
        await waitUntil("summary") { model.summary != nil && !model.isRunning }
        let summary = try XCTUnwrap(model.summary)
        XCTAssertEqual(summary.succeededCount, 2)
        XCTAssertEqual(summary.failedCount, 0)
        XCTAssertFalse(summary.wasCancelled)
        let names = try FileManager.default.contentsOfDirectory(atPath: output.path).sorted()
        XCTAssertEqual(names, ["Ada.pdf", "Alan.pdf"])
        let ada = try XCTUnwrap(PDFDocument(url: output.appendingPathComponent("Ada.pdf")))
        XCTAssertEqual(Self.value("First Name", in: ada), "Ada")
        XCTAssertNil(model.alert)
        let log = try XCTUnwrap(model.logDocumentData())
        XCTAssertTrue(String(decoding: log, as: UTF8.self).contains("Ada.pdf") || !log.isEmpty)
        XCTAssertEqual(String(decoding: log, as: UTF8.self), summary.logCSV())
    }

    func testMergeToAFolderThatDisappearedRaisesAnAlertAndStopsRunning() async throws {
        let model = try await loadedModel(in: directory)
        model.excludeRowsWithProblems()
        await waitUntil("clean report") { model.report?.canMerge == true }
        let gone = directory.appendingPathComponent("vanished")
        model.importChosen(gone, as: .folder)
        model.merge()
        await waitUntil("alert") { model.alert != nil && !model.isRunning }
        XCTAssertNil(model.summary)
        XCTAssertFalse(model.alert?.isEmpty ?? true)
    }

    func testCancelStopsTheRunBeforeEveryRowIsWritten() async throws {
        let rows = (1...150).map { "Person\($0),\($0),yes" }.joined(separator: "\n")
        let model = try await loadedModel(csv: "first_name,Amount,member\n" + rows + "\n", in: directory)
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        XCTAssertTrue(model.canMerge)
        model.merge()
        model.cancel()
        await waitUntil("run to finish") { !model.isRunning }
        let summary = try XCTUnwrap(model.summary)
        XCTAssertTrue(summary.wasCancelled)
        XCTAssertGreaterThan(summary.notRunCount, 0)
        XCTAssertLessThan(summary.succeededCount, 150)
    }

    func testCancelWithoutARunIsHarmless() {
        let model = WorkspaceModel()
        model.cancel()
        XCTAssertFalse(model.isRunning)
    }

    func testStartingAnotherMergeClearsThePreviousSummary() async throws {
        let model = try await loadedModel(csv: "first_name,Amount,member\nAda,1,yes\n", in: directory)
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        model.merge()
        await waitUntil("first summary") { model.summary != nil && !model.isRunning }
        model.merge()
        XCTAssertNil(model.summary)
        await waitUntil("second summary") { model.summary != nil && !model.isRunning }
        let names = try FileManager.default.contentsOfDirectory(atPath: output.path).filter { $0.hasSuffix(".pdf") }
        XCTAssertEqual(names.count, 2, "an existing file is never replaced")
    }

    // MARK: Importer and exporter results

    func testFinishImportRoutesTheChosenFileToThePendingTarget() async throws {
        let model = WorkspaceModel()
        model.pendingImport = .csv
        model.finishImport(.success(try Fixtures.csvFile(in: directory)))
        XCTAssertNil(model.pendingImport)
        await waitUntil("csv") { model.table != nil }
        XCTAssertEqual(model.csvName, "people.csv")
        model.pendingImport = .folder
        model.finishImport(.success(directory))
        XCTAssertEqual(model.folder, directory)
    }

    /// SwiftUI's fileImporter sets `isPresented` to false — clearing `pendingImport` through the
    /// binding — before it delivers the chosen file. The choice must still reach its target.
    func testFinishImportSurvivesThePanelClearingThePendingTargetFirst() async throws {
        let model = WorkspaceModel()
        model.pendingImport = .csv
        model.pendingImport = nil
        model.finishImport(.success(try Fixtures.csvFile(in: directory)))
        await waitUntil("csv") { model.table != nil }
        XCTAssertEqual(model.csvName, "people.csv")
        model.pendingImport = .folder
        model.pendingImport = nil
        model.finishImport(.success(directory))
        XCTAssertEqual(model.folder, directory)
        model.finishImport(.success(directory.appendingPathComponent("again")))
        XCTAssertEqual(model.folder, directory, "a delivered result is consumed once")
    }

    func testFinishImportFailureShowsTheErrorAndClearsThePendingTarget() {
        let model = WorkspaceModel()
        model.pendingImport = .template
        model.finishImport(.failure(CocoaError(.userCancelled)))
        XCTAssertNil(model.pendingImport)
        XCTAssertFalse(model.alert?.isEmpty ?? true)
        XCTAssertNil(model.template)
    }

    func testFinishImportWithNothingPendingIsIgnored() throws {
        let model = WorkspaceModel()
        model.finishImport(.success(directory))
        XCTAssertNil(model.folder)
        model.finishImport(.failure(CocoaError(.fileNoSuchFile)))
        XCTAssertNil(model.alert)
    }

    func testOnlyAFailedExportRaisesAnAlert() {
        let model = WorkspaceModel()
        model.reportExportResult(.success(directory))
        XCTAssertNil(model.alert)
        model.reportExportResult(.failure(CocoaError(.fileWriteNoPermission)))
        XCTAssertFalse(model.alert?.isEmpty ?? true)
    }

    // MARK: Combined output and Finder reveal

    func testCombinedRunProducesOnePDFAndRevealsJustThatFile() async throws {
        let model = try await loadedModel(in: directory)
        model.excludeRowsWithProblems()
        model.settings.output = .combinedPDF
        model.settings.combinedFileName = "All people"
        await waitUntil("clean combined report") { model.report?.canMerge == true }
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        model.merge()
        await waitUntil("summary") { model.summary != nil && !model.isRunning }
        let summary = try XCTUnwrap(model.summary)
        XCTAssertTrue(summary.flattened)
        XCTAssertEqual(summary.combinedFile?.lastPathComponent, "All people.pdf")
        XCTAssertEqual(ResultsTray.revealTargets(for: summary), [summary.combinedFile].compactMap { $0 })
        let combined = try XCTUnwrap(PDFDocument(url: output.appendingPathComponent("All people.pdf")))
        XCTAssertEqual(combined.pageCount, 2)
    }

    func testRevealTargetsAreTheWrittenFilesOrTheFolderForHugeRuns() async throws {
        let small = try await loadedModel(csv: "first_name,Amount,member\nAda,1,yes\nAlan,2,no\n", in: directory)
        let smallOut = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: smallOut) }
        small.importChosen(smallOut, as: .folder)
        small.merge()
        await waitUntil("small summary") { small.summary != nil && !small.isRunning }
        let smallSummary = try XCTUnwrap(small.summary)
        XCTAssertEqual(ResultsTray.revealTargets(for: smallSummary).count, 2)

        let rows = (1...201).map { "P\($0),1,yes" }.joined(separator: "\n")
        let big = try await loadedModel(csv: "first_name,Amount,member\n" + rows + "\n", in: directory)
        let bigOut = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: bigOut) }
        big.settings.namePattern = "{row}"
        big.importChosen(bigOut, as: .folder)
        big.merge()
        await waitUntil("big summary", timeout: 120) { big.summary != nil && !big.isRunning }
        let bigSummary = try XCTUnwrap(big.summary)
        XCTAssertEqual(bigSummary.writtenFiles.count, 201)
        XCTAssertEqual(ResultsTray.revealTargets(for: bigSummary), [bigSummary.folder])
    }

    // MARK: Helpers

    private static func value(_ field: String, in document: PDFDocument?) -> String {
        guard let document else { return "<none>" }
        for index in 0..<document.pageCount {
            for annotation in document.page(at: index)?.annotations ?? [] where annotation.fieldName == field {
                return annotation.widgetStringValue ?? ""
            }
        }
        return "<missing>"
    }
}
