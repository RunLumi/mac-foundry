import Foundation
import PDFKit
import Testing
import FoundryCore
@testable import FoundryInvoice

// MARK: PDF

@Test func pdfOpensAndContainsNumberTotalAndClient() throws {
    let invoice = try Fixture.invoice(lines: 6)
    let data = try InvoicePDF.render(invoice)
    let document = try #require(PDFDocument(data: data))
    let text = try #require(document.string)
    #expect(document.pageCount == 1)
    #expect(text.contains(invoice.number))
    #expect(text.contains(invoice.currency.format(invoice.totals.total)))
    #expect(text.contains(Fixture.northwind))
    #expect(text.contains("Example Consulting (fictitious)") && text.contains("Tax ID: XX-000000"))
    #expect(text.contains("VAT 20%") && text.contains("Page 1 of 1"))
    #expect(text.contains("Bank transfer to account"))
}

@Test func eightyLinesGoToTwoPages() throws {
    let invoice = try Fixture.invoice(lines: 80)
    #expect(invoice.lines.count == 80)
    let document = try #require(PDFDocument(data: try InvoicePDF.render(invoice)))
    #expect(document.pageCount == 2)
    #expect(InvoicePDF.pageCount(invoice) == 2)
    let first = document.page(at: 0)?.string ?? "", second = document.page(at: 1)?.string ?? ""
    #expect(first.contains("Page 1 of 2") && second.contains("Page 2 of 2"))
    #expect(second.contains("(continued)") && second.contains("DESCRIPTION"))
    #expect(second.contains(invoice.currency.format(invoice.totals.total)))
    #expect(first.contains("Task 1 ") && second.contains("Task 80"))
}

@Test func longDescriptionsWrapAcrossPages() throws {
    let long = String(repeating: "Detailed synthetic work description with several clauses, ", count: 8) + "ENDMARK"
    let invoice = try Fixture.invoice(lines: 30, description: long)
    let document = try #require(PDFDocument(data: try InvoicePDF.render(invoice)))
    #expect(document.pageCount > 2)
    let text = (document.string ?? "").replacingOccurrences(of: "\n", with: " ")
    #expect(text.components(separatedBy: "ENDMARK").count - 1 == 30)
}

// MARK: CSV

@Test func csvExportRoundTrips() throws {
    let tricky = "Workshop, \"discovery\"\nand notes"
    let invoice = try Fixture.invoice(lines: 3, grouping: .perEntry, description: tricky)
    let table = try CSVTable.parse(InvoiceCSV.encode(invoice))
    #expect(table.headers == InvoiceCSV.headers)
    #expect(table.rows.count == invoice.lines.count)
    for (row, line) in zip(table.rows, invoice.lines) {
        #expect(row[0] == invoice.number && row[1] == Fixture.northwind)
        #expect(row[3] == line.title && row[3].hasPrefix("Workshop, \"discovery\"\n"))
        #expect(Decimal(string: row[10], locale: Locale(identifier: "en_US_POSIX")) == line.hours)
        #expect(Decimal(string: row[11], locale: Locale(identifier: "en_US_POSIX")) == line.rate)
        #expect(Decimal(string: row[13], locale: Locale(identifier: "en_US_POSIX")) == line.amount)
        #expect(row[13].split(separator: ".").last?.count == 2 && row[14] == "USD")
    }
    let sum = table.rows.compactMap { Decimal(string: $0[13], locale: Locale(identifier: "en_US_POSIX")) }.reduce(0, +)
    #expect(sum == invoice.totals.subtotal)
}

// MARK: JSON snapshot

@Test func jsonSnapshotReproducesInvoice() throws {
    let invoice = try Fixture.invoice(lines: 12, grouping: .project)
    let data = try InvoiceSnapshot(invoice: invoice, rates: try Fixture.rates()).encoded()
    let decoded = try InvoiceSnapshot.decode(data)
    #expect(decoded.invoice == invoice)
    let rebuilt = try decoded.rebuild()
    #expect(rebuilt.lines == invoice.lines && rebuilt.totals == invoice.totals)
    #expect(String(decoding: data, as: UTF8.self).contains("\"schema\" : \"com.runlumi.billable.invoice/1\""))
}

// MARK: Demo output

/// `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoInvoice` writes a synthetic time export and the
/// invoice PDF, CSV and JSON produced from it.
@Test func demoInvoice() throws {
    let csv = Fixture.clockifyCSV(count: 60)
    let imported = try Fixture.importCSV(csv)
    let store = BillableStore(profile: Fixture.profile(), rates: try Fixture.rates(),
                              clientAddresses: [Fixture.northwind: "Attn: Accounts\n2 Example Road\nSampletown 11111"])
    let request = InvoiceRequest(client: Fixture.northwind, grouping: .projectAndDescription,
                                 rounding: RoundingRule(increment: .six, direction: .up, scope: .perEntry),
                                 discount: .percent(5), tax: TaxLine(label: "VAT", percent: 20))
    let draft = try InvoiceBuilder.build(entries: imported.entries, request: request, rates: store.rates)
    let invoice = try store.prepareInvoice(draft, issueDate: try Fixture.day("2026-12-08"),
                                           clientAddress: store.clientAddresses[Fixture.northwind] ?? "")
    let pdf = try InvoicePDF.render(invoice)
    #expect(PDFDocument(data: pdf)?.string?.contains(invoice.number) == true)
    #expect(draft.totals.roundingSeconds > 0)
    if let out = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_OUTPUT"] {
        let folder = URL(fileURLWithPath: out)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data(csv.utf8).write(to: folder.appendingPathComponent("Synthetic time export (Clockify-style).csv"))
        try pdf.write(to: folder.appendingPathComponent("\(invoice.number) Northwind Studio (synthetic).pdf"))
        try InvoiceCSV.data(invoice).write(to: folder.appendingPathComponent("\(invoice.number) lines.csv"))
        try InvoiceSnapshot(invoice: invoice, rates: store.rates).encoded()
            .write(to: folder.appendingPathComponent("\(invoice.number) snapshot.json"))
    }
}
