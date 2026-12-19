import XCTest
import FoundryCore
import FoundryMerge
@testable import FormMerge

@MainActor
final class InputDropTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws { directory = try Fixtures.directory() }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    // MARK: Routing

    func testNoFilesIsEmpty() {
        XCTAssertEqual(InputDrop.route([]), .failure(.empty))
    }

    func testMoreThanTwoFilesIsTooMany() {
        let urls = ["a.pdf", "b.csv", "c.csv"].map { directory.appendingPathComponent($0) }
        XCTAssertEqual(InputDrop.route(urls), .failure(.tooMany))
    }

    func testAFolderIsRefusedEvenWhenItsNameLooksLikeAPDF() throws {
        let folder = directory.appendingPathComponent("Forms.pdf", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        XCTAssertEqual(InputDrop.route([folder]), .failure(.folder))
        let plain = directory.appendingPathComponent("Plain", isDirectory: true)
        try FileManager.default.createDirectory(at: plain, withIntermediateDirectories: true)
        XCTAssertEqual(InputDrop.route([plain]), .failure(.folder))
    }

    func testAPDFIsTheTemplateWhateverItsCase() {
        let url = directory.appendingPathComponent("FORM.PDF")
        XCTAssertEqual(InputDrop.route([url]), .success(InputDrop.Plan(template: url, spreadsheet: nil)))
    }

    func testCSVTSVAndTXTAreTheSpreadsheet() {
        for name in ["people.csv", "people.TSV", "people.txt"] {
            let url = directory.appendingPathComponent(name)
            XCTAssertEqual(InputDrop.route([url]), .success(InputDrop.Plan(template: nil, spreadsheet: url)), name)
        }
    }

    func testAPDFAndACSVAreAcceptedInEitherOrder() {
        let pdf = directory.appendingPathComponent("form.pdf")
        let csv = directory.appendingPathComponent("people.csv")
        let both = InputDrop.Plan(template: pdf, spreadsheet: csv)
        XCTAssertEqual(InputDrop.route([pdf, csv]), .success(both))
        XCTAssertEqual(InputDrop.route([csv, pdf]), .success(both))
    }

    func testTwoPDFsAreRefused() {
        let urls = ["a.pdf", "b.pdf"].map { directory.appendingPathComponent($0) }
        XCTAssertEqual(InputDrop.route(urls), .failure(.twoTemplates))
    }

    func testTwoSpreadsheetsAreRefused() {
        let urls = ["a.csv", "b.txt"].map { directory.appendingPathComponent($0) }
        XCTAssertEqual(InputDrop.route(urls), .failure(.twoSpreadsheets))
    }

    func testAnotherFileTypeIsUnsupportedAndNamed() {
        let url = directory.appendingPathComponent("budget.numbers")
        XCTAssertEqual(InputDrop.route([url]), .failure(.unsupported("budget.numbers")))
    }

    func testAnUnsupportedFileAlongsideAGoodOneIsRefused() {
        let urls = [directory.appendingPathComponent("form.pdf"), directory.appendingPathComponent("notes.docx")]
        XCTAssertEqual(InputDrop.route(urls), .failure(.unsupported("notes.docx")))
    }

    // MARK: Messages

    func testErrorMessagesAreTheSentencesShownToThePerson() {
        XCTAssertEqual(InputDropError.empty.message, "Drop a fillable PDF or a CSV file.")
        XCTAssertEqual(InputDropError.tooMany.message, "Drop at most two files: one PDF and one CSV.")
        XCTAssertEqual(InputDropError.folder.message, "Drop files, not a folder.")
        XCTAssertEqual(InputDropError.twoTemplates.message, "Drop one template PDF at a time.")
        XCTAssertEqual(InputDropError.twoSpreadsheets.message, "Drop one spreadsheet at a time.")
        XCTAssertEqual(
            InputDropError.unsupported("notes.docx").message,
            "“notes.docx” is not a PDF or a CSV file. Export spreadsheets from Numbers or Excel as CSV."
        )
    }

    // MARK: Model

    func testDroppingNothingSetsAnAlertAndLoadsNothing() {
        let model = WorkspaceModel()
        XCTAssertFalse(model.handleDrop([]))
        XCTAssertEqual(model.alert, InputDropError.empty.message)
        XCTAssertNil(model.template)
        XCTAssertNil(model.table)
    }

    func testDroppingATemplateAndACSVLoadsBoth() async throws {
        let model = WorkspaceModel()
        let template = try Fixtures.templateFile(in: directory)
        let csv = try Fixtures.csvFile(in: directory)
        XCTAssertTrue(model.handleDrop([csv, template]))
        await waitUntil("template, csv, report and preview") {
            model.template != nil && model.table != nil && !model.isLoading && model.report != nil && model.previewDocument != nil
        }
        XCTAssertEqual(model.templateName, "form.pdf")
        XCTAssertEqual(model.csvName, "people.csv")
        XCTAssertEqual(model.rowCount, 3)
        XCTAssertNil(model.alert)
    }

    func testARefusedDropLeavesLoadedInputsAlone() async throws {
        let model = try await loadedModel(in: directory)
        let first = try Fixtures.templateFile(in: directory, named: "a.pdf")
        let second = try Fixtures.templateFile(in: directory, named: "b.pdf")
        XCTAssertFalse(model.handleDrop([first, second]))
        XCTAssertEqual(model.alert, InputDropError.twoTemplates.message)
        XCTAssertEqual(model.templateName, "form.pdf")
        XCTAssertEqual(model.csvName, "people.csv")
        XCTAssertEqual(model.rowCount, 3)
    }

    func testADropWhileAFileIsStillLoadingIsRefused() async throws {
        let model = WorkspaceModel()
        model.importChosen(try Fixtures.templateFile(in: directory), as: .template)
        XCTAssertTrue(model.isLoading)
        let csv = try Fixtures.csvFile(in: directory)
        XCTAssertFalse(model.handleDrop([csv]))
        XCTAssertEqual(model.alert, "Wait for the current job to finish before adding files.")
        await waitUntil("template") { model.template != nil && !model.isLoading }
        XCTAssertNil(model.table)
    }
}
