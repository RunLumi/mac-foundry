import Foundation
import Testing
import FoundryCore
@testable import FoundryInvoice

/// Synthetic data only. Clients, people and addresses are fictitious.
enum Fixture {
    static let northwind = "Northwind Studio (fictitious)"
    static let bluebird = "Bluebird Labs (fictitious)"

    static func day(_ iso: String) throws -> DayDate {
        try #require(DateParser.iso(iso))
    }

    static func decimal(_ text: String) throws -> Decimal {
        try #require(Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")))
    }

    static func entry(_ client: String = northwind, project: String = "Website", description: String = "Design",
                      minutes: Int, date: String = "2026-11-03", rate: Decimal? = nil, row: Int = 2) throws -> TimeEntry {
        let day = try day(date)
        let raw = [date, client, project, description, String(minutes), "\(row)"]
        let id = TimeEntry.fingerprint(date: day, client: client, project: project, description: description,
                                       seconds: minutes * 60, rawRow: raw)
        return TimeEntry(id: id, row: row, date: day, client: client, project: project, description: description,
                         seconds: minutes * 60, user: "Sam Example", csvRate: rate)
    }

    static func rates() throws -> RateCard {
        RateCard(defaultRate: 100, overrides: [
            RateOverride(client: northwind, rate: 120),
            RateOverride(client: northwind, project: "Audit", rate: 150)
        ])
    }

    static func profile() -> BusinessProfile {
        BusinessProfile(name: "Example Consulting (fictitious)", address: "1 Sample Street\nTestville 00000",
                        taxID: "XX-000000", email: "billing@example.invalid",
                        paymentInstructions: "Bank transfer to account 0000 0000 (synthetic).\nReference the invoice number.",
                        footerNote: "Thank you. Synthetic demo invoice, not a real bill.")
    }

    /// A Clockify-style export (best-effort header names) with `count` billable rows plus extras.
    static func clockifyCSV(count: Int, clients: [String] = [northwind, bluebird]) -> String {
        let headers = ["Project", "Client", "Description", "Task", "User", "Group", "Email", "Tags", "Billable",
                       "Start Date", "Start Time", "End Date", "End Time", "Duration (h)", "Duration (decimal)",
                       "Billable Rate (USD)", "Billable Amount (USD)"]
        let projects = ["Website", "Audit", "Brand refresh"]
        let tasks = ["Wireframes", "Stakeholder call", "Accessibility review", "Copy edits", "QA pass"]
        let rows: [[String]] = (0..<count).map { index in
            let day = 1 + index % 28, minutes = 30 + (index * 17) % 150
            let date = String(format: "2026-11-%02d", day)
            let duration = String(format: "%d:%02d:00", minutes / 60, minutes % 60)
            return [projects[index % projects.count], clients[index % clients.count], tasks[index % tasks.count],
                    "", "Sam Example", "", "sam@example.invalid", "", "Yes", date, "09:00:00", date, "",
                    duration, "", "", ""]
        }
        return CSVTable.encode(headers: headers, rows: rows)
    }

    static func importCSV(_ text: String, order: DateOrder? = nil) throws -> ImportResult {
        let table = try CSVTable.parse(text)
        return try TimeImporter.run(table, mapping: ColumnDetector.detect(headers: table.headers),
                                    options: ImportOptions(dateOrder: order))
    }

    static func invoice(lines: Int, grouping: LineGrouping = .perEntry, description: String? = nil) throws -> Invoice {
        let entries = try (0..<lines).map { index in
            try entry(project: ["Website", "Audit"][index % 2], description: description ?? "Task \(index + 1)",
                      minutes: 45 + index, date: String(format: "2026-11-%02d", 1 + index % 28), row: index + 2)
        }
        let request = InvoiceRequest(client: northwind, grouping: grouping, tax: TaxLine(label: "VAT", percent: 20))
        let draft = try InvoiceBuilder.build(entries: entries, request: request, rates: rates())
        let store = BillableStore(profile: profile(), rates: try rates(),
                                  clientAddresses: [northwind: "Attn: Accounts\n2 Example Road\nSampletown 11111"])
        return try store.prepareInvoice(draft, issueDate: try day("2026-12-08"),
                                        clientAddress: store.clientAddresses[northwind] ?? "")
    }
}
