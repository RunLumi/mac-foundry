import Foundation
import XCTest
import FoundryCore
import FoundryInvoice
@testable import Billable

/// Synthetic fixtures and sandboxed-store helpers. No test touches the real Application Support folder.
@MainActor
enum Support {
    static let northwind = "Northwind"
    static let bluebird = "Bluebird"

    /// A fresh, empty temporary directory that is removed when the test ends.
    static func tempDir(_ test: XCTestCase) throws -> URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("BillableTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        test.addTeardownBlock { try? FileManager.default.removeItem(at: dir) }
        return dir
    }

    static func storeFile(in dir: URL) -> URL {
        dir.appendingPathComponent("Billable", isDirectory: true).appendingPathComponent("store.json")
    }

    /// Builds a model whose store lives in `dir` (FOUNDRY_STORE_DIR, honoured by Debug builds).
    /// Refuses to continue if the override did not take effect, so the real ledger is never read or written.
    static func makeModel(in dir: URL) throws -> BillableModel {
        setenv("FOUNDRY_STORE_DIR", dir.path, 1)
        defer { unsetenv("FOUNDRY_STORE_DIR") }
        try XCTUnwrap(ProcessInfo.processInfo.environment["FOUNDRY_STORE_DIR"] == dir.path ? true : nil,
                      "FOUNDRY_STORE_DIR override is not visible; refusing to touch the real store")
        return BillableModel()
    }

    static let headers = ["Date", "Client", "Project", "Description", "Duration"]
    static let rows = [
        ["2026-11-03", northwind, "Website", "Design", "1:00:00"],
        ["2026-11-04", northwind, "Audit", "Review", "1:30:00"],
        ["2026-11-10", bluebird, "Website", "Copy", "0:30:00"],
        ["not a date", northwind, "Website", "Broken", "1:00:00"],
    ]

    static func writeCSV(in dir: URL, name: String = "export.csv", rows: [[String]] = rows) throws -> URL {
        let url = dir.appendingPathComponent(name)
        try CSVTable.encode(headers: headers, rows: rows).write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    static func profile() -> BusinessProfile {
        BusinessProfile(name: "Example Consulting (fictitious)", address: "1 Sample Street", email: "billing@example.invalid")
    }

    /// A model with a saved profile and 100/h default rate that has imported `rows` and selected nothing yet.
    static func importedModel(_ test: XCTestCase, preferences: Preferences = Preferences(),
                              rows: [[String]] = rows) async throws -> (BillableModel, URL) {
        let dir = try tempDir(test)
        let model = try makeModel(in: dir)
        try model.commit(BillableStore(profile: profile(), rates: RateCard(defaultRate: 100), preferences: preferences))
        model.applyDefaults()
        model.read(try writeCSV(in: dir, rows: rows))
        await model.readTask?.value
        let pending = try XCTUnwrap(model.pending)
        model.accept(try model.preview(pending).get(), from: pending)
        return (model, dir)
    }

    static func day(_ y: Int, _ m: Int, _ d: Int) throws -> DayDate {
        try XCTUnwrap(DayDate(year: y, month: m, day: d))
    }

    /// Issues and records one invoice for Northwind, as the save panel would after a successful save.
    @discardableResult
    static func issueAndSave(_ model: BillableModel, on day: DayDate? = nil, address: String = "") throws -> Invoice {
        let day = try day ?? Support.day(2026, 11, 30)
        model.issue(on: day, clientAddress: address, acknowledgeRebilling: false)
        let item = try XCTUnwrap(model.exportItem)
        guard case .invoicePDF(let invoice) = item.kind else { throw XCTSkip("not a PDF item") }
        model.finishExport(.success(URL(fileURLWithPath: "/tmp/\(item.fileName)")))
        return invoice
    }
}
