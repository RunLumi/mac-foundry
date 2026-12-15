import Foundation
import CoreGraphics
import CoreText

/// Multi-page invoice PDF drawn with CoreText and system fonts.
///
/// Page 1: your details and the invoice number/dates, the client block, then the line table.
/// Later pages: a one-line continuation header and the table header again. Totals, payment
/// instructions and the footer note follow the last line; every page carries "Page i of N".
public enum InvoicePDF {
    public static func render(_ invoice: Invoice, paper: PaperSize = .letter) throws -> Data {
        try Task.checkCancellation()
        let layout = InvoiceLayout(invoice: invoice, size: paper.points)
        let pages = layout.paginate()
        guard pages.count <= InvoiceLimits.maxPages else { throw InvoiceError.tooManyLines(invoice.lines.count) }
        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data as CFMutableData) else { throw InvoiceError.pdfFailed }
        var box = CGRect(origin: .zero, size: paper.points)
        let info = [kCGPDFContextTitle: "Invoice \(invoice.number)", kCGPDFContextCreator: "Billable"] as CFDictionary
        guard let context = CGContext(consumer: consumer, mediaBox: &box, info) else { throw InvoiceError.pdfFailed }
        for (index, page) in pages.enumerated() {
            try Task.checkCancellation()
            context.beginPDFPage(nil)
            layout.draw(page, number: index + 1, of: pages.count, ink: PDFInk(context: context, pageHeight: box.height))
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }

    /// Number of pages the invoice will take (used by tests and the preview).
    public static func pageCount(_ invoice: Invoice, paper: PaperSize = .letter) -> Int {
        InvoiceLayout(invoice: invoice, size: paper.points).paginate().count
    }
}

/// What goes on one page, with each block's top position.
struct PlannedPage {
    enum Block {
        case line(InvoiceLine, height: CGFloat)
        case totals
        case note(title: String, body: String)
    }
    var blocks: [(block: Block, top: CGFloat)] = []
    var showsTableHeader = false
    var tableTop: CGFloat = 0
}

struct InvoiceLayout {
    let invoice: Invoice
    let size: CGSize
    let margin: CGFloat = 40
    var width: CGFloat { size.width - margin * 2 }
    var bottom: CGFloat { size.height - 46 }

    // Column geometry for the line table.
    var dateX: CGFloat { margin }
    let dateWidth: CGFloat = 84
    var descX: CGFloat { margin + dateWidth + 8 }
    var descWidth: CGFloat { width - dateWidth - 8 - hoursWidth - rateWidth - amountWidth - 18 }
    let hoursWidth: CGFloat = 44, rateWidth: CGFloat = 66, amountWidth: CGFloat = 80
    var amountX: CGFloat { margin + width - amountWidth }
    var rateX: CGFloat { amountX - 6 - rateWidth }
    var hoursX: CGFloat { rateX - 6 - hoursWidth }

    static let body = InkStyle(9), bodyTab = InkStyle(9, tabular: true)
    static let small = InkStyle(7.5, gray: 0.4), label = InkStyle(7.5, .bold, gray: 0.35)
    static let tableHeader: CGFloat = 18, rowPad: CGFloat = 2, continuation: CGFloat = 26

    var currency: CurrencyFormat { invoice.currency }

    // MARK: Measurement

    func rowHeight(_ line: InvoiceLine) -> CGFloat {
        let desc = PDFInk.height(descriptionText(line), Self.body, width: descWidth)
        let date = PDFInk.height(dateText(line), Self.bodyTab, width: dateWidth)
        return max(desc, date) + Self.rowPad
    }

    func descriptionText(_ line: InvoiceLine) -> String {
        switch invoice.draft.request.grouping {
        case .perEntry:
            return line.project.isEmpty || line.title == line.project ? line.title : "\(line.title) · \(line.project)"
        case .project, .projectAndDescription:
            return line.entryIDs.count == 1 ? line.title : "\(line.title) · \(line.entryIDs.count) entries"
        }
    }

    func dateText(_ line: InvoiceLine) -> String {
        let first = Self.shortDate(line.firstDate)
        return line.firstDate == line.lastDate ? first : "\(first) – \(Self.shortDate(line.lastDate))"
    }

    static let utc = TimeZone(identifier: "UTC") ?? .gmt

    static func shortDate(_ day: DayDate) -> String {
        day.date.formatted(Date.FormatStyle(timeZone: utc).month(.abbreviated).day())
    }

    static func longDate(_ day: DayDate) -> String {
        day.date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, timeZone: utc))
    }

    var totalRows: [(label: String, value: String, bold: Bool)] {
        let totals = invoice.totals
        var rows: [(String, String, Bool)] = [("Subtotal", currency.format(totals.subtotal), false)]
        if totals.discount > 0 { rows.append((discountLabel, "−" + currency.format(totals.discount), false)) }
        if let tax = invoice.draft.request.tax {
            if totals.discount > 0 { rows.append(("Taxable amount", currency.format(totals.taxable), false)) }
            rows.append((tax.title, currency.format(totals.tax), false))
        }
        rows.append(("Total due (\(currency.code))", currency.format(totals.total), true))
        return rows
    }

    var totalsHeight: CGFloat { CGFloat(totalRows.count) * 14 + 26 }

    var discountLabel: String {
        if case .percent(let percent) = invoice.draft.request.discount { return "Discount \(DecimalMath.plain(percent))%" }
        return "Discount"
    }

    var notes: [(title: String, body: String)] {
        [("Payment instructions", invoice.profile.paymentInstructions), ("", invoice.profile.footerNote)]
            .filter { !$0.1.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    func noteHeight(_ note: (title: String, body: String)) -> CGFloat {
        PDFInk.height(note.body, Self.body, width: width) + (note.title.isEmpty ? 8 : 20)
    }

    // MARK: Pagination

    func paginate() -> [PlannedPage] {
        var pages: [PlannedPage] = []
        var page = PlannedPage(showsTableHeader: true, tableTop: firstPageTableTop)
        var top = firstPageTableTop + Self.tableHeader
        func place(_ block: PlannedPage.Block, height: CGFloat, table: Bool) {
            if top + height > bottom && !page.blocks.isEmpty {
                pages.append(page)
                let tableTop = margin + Self.continuation
                page = PlannedPage(showsTableHeader: table, tableTop: tableTop)
                top = tableTop + (table ? Self.tableHeader : 0)
            }
            page.blocks.append((block, top))
            top += height
        }
        for line in invoice.lines {
            let height = rowHeight(line)
            place(.line(line, height: height), height: height, table: true)
        }
        top += 6
        place(.totals, height: totalsHeight, table: false)
        for note in notes { place(.note(title: note.title, body: note.body), height: noteHeight(note), table: false) }
        pages.append(page)
        return pages
    }

    var half: CGFloat { width / 2 - 10 }

    var firstPageTableTop: CGFloat { margin + headerHeight + 14 + billToHeight + 14 }

    var headerHeight: CGFloat {
        let left = PDFInk.height(senderName, InkStyle(15, .bold), width: half) + 4
            + PDFInk.height(senderDetails, Self.body, width: half)
        return max(left, 74)
    }

    var billToHeight: CGFloat {
        12 + PDFInk.height(invoice.clientName, InkStyle(11, .bold), width: half) + 2
            + PDFInk.height(invoice.clientAddress, Self.body, width: half)
    }

    var senderName: String { invoice.profile.isEmpty ? "(Business name not set)" : invoice.profile.name }

    var senderDetails: String {
        var parts = [invoice.profile.address]
        if !invoice.profile.taxID.isEmpty { parts.append("Tax ID: \(invoice.profile.taxID)") }
        if !invoice.profile.email.isEmpty { parts.append(invoice.profile.email) }
        return parts.filter { !$0.isEmpty }.joined(separator: "\n")
    }

    var periodText: String {
        let entries = invoice.draft.entries
        let from = invoice.draft.request.period.from ?? entries.map(\.date).min()
        let to = invoice.draft.request.period.to ?? entries.map(\.date).max()
        guard let from, let to else { return "—" }
        return "\(Self.longDate(from)) – \(Self.longDate(to))"
    }
}
