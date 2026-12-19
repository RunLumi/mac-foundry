import XCTest
import FoundryCompare
@testable import Redline

/// Compare › Export Change List as CSV… hands every change to a save panel, whatever the filter or search.
@MainActor
final class CSVExportModelTests: RedlineTestCase {
    private let oldText = "The fee is ten.\n\nDelete this sentence entirely now.\n\nKeep this line."
    private let newText = "The fee is twelve.\n\nKeep this line.\n\nA brand new closing paragraph."

    func testExportWithoutResultDoesNothing() {
        let model = CompareModel()
        model.exportCSV()
        XCTAssertNil(model.csvDocument)
        XCTAssertFalse(model.exportingCSV)
    }

    func testExportOffersEveryChangeEvenWhenFiltered() async throws {
        let model = try await comparedModel(oldText, newText)
        let result = try XCTUnwrap(model.result)
        XCTAssertGreaterThan(result.changes.count, 1)
        model.filter = .insertion
        model.searchText = "brand"

        model.exportCSV()

        XCTAssertTrue(model.exportingCSV)
        XCTAssertEqual(model.csvDocument?.data, ChangeListCSV.data(for: result))
        let text = try XCTUnwrap(String(data: try XCTUnwrap(model.csvDocument?.data).dropFirst(3), encoding: .utf8))
        XCTAssertEqual(text.components(separatedBy: "\r\n").filter { !$0.isEmpty }.count, result.changes.count + 1)
    }

    func testExportNameUsesBothDraftNamesWithoutExtensions() async throws {
        let model = try await comparedModel(oldText, newText)
        let name = model.csvExportName
        XCTAssertTrue(name.hasPrefix("Redline – "), name)
        XCTAssertTrue(name.hasSuffix(".csv"), name)
        XCTAssertFalse(name.contains(".txt"), name)
    }

    func testChangingAnOptionDiscardsAPendingCSV() async throws {
        let model = try await comparedModel(oldText, newText)
        model.exportCSV()
        XCTAssertNotNil(model.csvDocument)

        model.foldQuotes.toggle()

        XCTAssertNil(model.csvDocument)
        XCTAssertFalse(model.exportingCSV)
    }
}
