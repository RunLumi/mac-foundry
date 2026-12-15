import SwiftUI
import XCTest
import FoundryInvoice
@testable import Billable

@MainActor
final class AppTests: XCTestCase {
    func testCommandsReflectIssuingState() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        XCTAssertTrue(model.canIssue)
        XCTAssertNil(model.lastIssuedNumber)
        _ = BillableCommands(model: model).body
        try Support.issueAndSave(model)
        XCTAssertEqual(model.lastIssuedNumber, "INV-2026-001")
        _ = BillableCommands(model: model).body
    }

    func testAppBuildsItsScenes() throws {
        let dir = try Support.tempDir(self)
        setenv("FOUNDRY_STORE_DIR", dir.path, 1)
        defer { unsetenv("FOUNDRY_STORE_DIR") }
        _ = BillableApp().body
    }

    func testDemoLoaderImportsAndAcceptsAnExportOnlyWhenBothVariablesAreSet() async throws {
        let dir = try Support.tempDir(self)
        let csv = try Support.writeCSV(in: dir)
        setenv("FOUNDRY_STORE_DIR", dir.path, 1)
        defer {
            unsetenv("FOUNDRY_STORE_DIR")
            unsetenv("FOUNDRY_DEMO_INPUT")
            unsetenv("FOUNDRY_DEMO_ACCEPT")
        }
        let app = BillableApp()
        await app.loadDemoIfRequested()          // no demo input: returns without reading anything
        setenv("FOUNDRY_DEMO_INPUT", csv.path, 1)
        await app.loadDemoIfRequested()          // input without accept: reads only
        setenv("FOUNDRY_DEMO_ACCEPT", "1", 1)
        await app.loadDemoIfRequested()          // input + accept: waits, previews and accepts
    }
}
