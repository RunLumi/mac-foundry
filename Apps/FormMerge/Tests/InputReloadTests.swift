import Foundation
import XCTest
import FoundryMerge
@testable import FormMerge

/// Inputs that change on disk after Form Merge read them: merge refuses, and Reload Inputs reads them again.
@MainActor
final class InputReloadTests: XCTestCase {
    private static let changedCSV = "first_name,Amount,member\nAda,120,yes\nAlan,99,no\nGrace,123,yes\nLinus,7,no\n"

    func testReloadIsOnlyAvailableOnceAnInputIsLoaded() async throws {
        XCTAssertFalse(WorkspaceModel().canReload)
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(in: directory)
        XCTAssertTrue(model.canReload)
        XCTAssertNil(model.staleInputMessage())
    }

    func testMergeWithUnchangedInputsStillWritesAndRaisesNoNotice() async throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(csv: "first_name,Amount,member\nAda,1,yes\nAlan,2,no\n", in: directory)
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        model.merge()
        await waitUntil("summary") { model.summary != nil && !model.isRunning }
        XCTAssertEqual(try XCTUnwrap(model.summary).succeededCount, 2)
        XCTAssertNil(model.staleNotice)
        XCTAssertNil(model.alert)
    }

    func testMergeRefusesWhenTheSpreadsheetChangedAfterItWasRead() async throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(in: directory)
        model.excludeRowsWithProblems()
        await waitUntil("clean report") { model.report?.canMerge == true }
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        try Data(Self.changedCSV.utf8).write(to: directory.appendingPathComponent("people.csv"))

        model.merge()

        XCTAssertFalse(model.isRunning)
        XCTAssertNil(model.summary)
        XCTAssertTrue(model.alert?.hasPrefix("“people.csv” changed after Form Merge read it.") == true, model.alert ?? "no alert")
        XCTAssertEqual(model.staleNotice, model.alert)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: output.path), [])
    }

    func testMergeRefusesWhenTheTemplateWasDeleted() async throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(in: directory)
        model.excludeRowsWithProblems()
        await waitUntil("clean report") { model.report?.canMerge == true }
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        try FileManager.default.removeItem(at: directory.appendingPathComponent("form.pdf"))

        model.merge()

        XCTAssertFalse(model.isRunning)
        XCTAssertEqual(model.alert, "“form.pdf” can no longer be found. Choose it again before merging.")
        XCTAssertEqual(model.staleNotice, model.alert)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: output.path), [])
    }

    func testReloadSeesNewRowsKeepsManualMappingAndClearsExclusions() async throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(in: directory)
        model.assign("Amount", to: "First Name")
        model.setIncluded(false, row: 2)
        model.excludeRowsWithProblems()
        await waitUntil("clean report") { model.report?.canMerge == true }
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        try Data(Self.changedCSV.utf8).write(to: directory.appendingPathComponent("people.csv"))
        model.merge()
        XCTAssertNotNil(model.staleNotice)
        model.alert = nil

        model.reloadInputs()
        XCTAssertTrue(model.isLoading)
        await waitUntil("reloaded report") {
            !model.isLoading && model.rowCount == 4 && model.report?.includedRows == [1, 2, 3, 4]
        }

        XCTAssertEqual(model.mapping.column(for: "First Name"), "Amount")
        XCTAssertFalse(model.mapping.isAutomatic("First Name"))
        XCTAssertEqual(model.mapping.column(for: "Member"), "member")
        XCTAssertTrue(model.excludedRows.isEmpty)
        XCTAssertTrue(model.alert?.contains("Row exclusions were cleared") == true)
        XCTAssertNil(model.staleNotice)
        XCTAssertNil(model.staleInputMessage())
    }

    func testReloadedInputsMergeAsBefore() async throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(in: directory)
        try Data(Self.changedCSV.utf8).write(to: directory.appendingPathComponent("people.csv"))
        model.reloadInputs()
        await waitUntil("reloaded") { !model.isLoading && model.rowCount == 4 }
        model.excludeRowsWithProblems()
        await waitUntil("clean report") { model.report?.canMerge == true }
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)

        model.merge()

        await waitUntil("summary") { model.summary != nil && !model.isRunning }
        XCTAssertNil(model.staleNotice)
        XCTAssertEqual(try XCTUnwrap(model.summary).succeededCount, 4)
    }

    func testReloadKeepsAFieldThePersonLeftUnfilled() async throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(in: directory)
        model.assign(nil, to: "Member")
        model.reloadInputs()
        await waitUntil("reloaded") { !model.isLoading }
        await waitUntil("report without Member") { model.report?.unmappedFields.contains("Member") == true }
        XCTAssertNil(model.mapping.column(for: "Member"))
    }

    func testReloadWithAMissingTemplateKeepsTheOldOneAndSaysItCannotBeFound() async throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = try await loadedModel(in: directory)
        try FileManager.default.removeItem(at: directory.appendingPathComponent("form.pdf"))
        model.reloadInputs()
        await waitUntil("reload finished") { !model.isLoading && model.alert != nil }

        XCTAssertTrue(model.alert?.hasPrefix("Cannot use “form.pdf”: ") == true)
        XCTAssertNotNil(model.template, "the template already in memory is kept")
        XCTAssertEqual(model.staleNotice, "“form.pdf” can no longer be found. Choose it again before merging.")
    }
}
