import Foundation
import CoreGraphics
import CoreText

/// Drawing for the layout planned in InvoicePDF.swift. Ledger conventions: hairline rules between
/// lines, a single rule above the totals and a double rule under the total due.
extension InvoiceLayout {
    func draw(_ page: PlannedPage, number: Int, of count: Int, ink: PDFInk) {
        if number == 1 { drawHeader(ink) } else { drawContinuation(ink) }
        if page.showsTableHeader { drawTableHeader(ink, top: page.tableTop) }
        for (block, top) in page.blocks {
            switch block {
            case .line(let line, let height): drawLine(line, top: top, height: height, ink: ink)
            case .totals: drawTotals(ink, top: top)
            case .note(let title, let body): drawNote(title: title, body: body, top: top, ink: ink)
            }
        }
        drawFooter(ink, number: number, of: count)
    }

    func drawHeader(_ ink: PDFInk) {
        let name = ink.text(senderName, InkStyle(15, .bold), x: margin, top: margin, width: half)
        ink.text(senderDetails, Self.body, x: margin, top: margin + name + 4, width: half)
        let rightX = margin + width - half
        let right = InkStyle(9, align: .right, tabular: true)
        ink.text("INVOICE", InkStyle(20, .bold, align: .right), x: rightX, top: margin - 2, width: half)
        ink.text("No. \(invoice.number)", InkStyle(11, .bold, align: .right, tabular: true), x: rightX, top: margin + 26, width: half)
        ink.text("Issued \(Self.longDate(invoice.issueDate))", right, x: rightX, top: margin + 42, width: half)
        ink.text("Due \(Self.longDate(invoice.dueDate)) (\(invoice.paymentTermsDays) days)", right,
                 x: rightX, top: margin + 54, width: half)
        let top = margin + headerHeight + 14
        ink.rule(x: margin, y: top - 6, width: width, gray: 0.75)
        ink.text("BILL TO", Self.label, x: margin, top: top, width: half)
        let client = ink.text(invoice.clientName, InkStyle(11, .bold), x: margin, top: top + 12, width: half)
        ink.text(invoice.clientAddress, Self.body, x: margin, top: top + 14 + client, width: half)
        ink.text("PERIOD", Self.label.with(align: .right), x: rightX, top: top, width: half)
        ink.text(periodText, right, x: rightX, top: top + 12, width: half)
        ink.text("Amounts in \(currency.code)", InkStyle(7.5, gray: 0.4, align: .right), x: rightX, top: top + 26, width: half)
    }

    func drawContinuation(_ ink: PDFInk) {
        ink.text("\(senderName) · Invoice \(invoice.number) (continued)", Self.small, x: margin, top: margin, width: width)
    }

    func drawTableHeader(_ ink: PDFInk, top: CGFloat) {
        ink.text("DATE", Self.label, x: dateX, top: top + 4, width: dateWidth)
        ink.text("DESCRIPTION", Self.label, x: descX, top: top + 4, width: descWidth)
        ink.text("HOURS", Self.label.with(align: .right), x: hoursX, top: top + 4, width: hoursWidth)
        ink.text("RATE", Self.label.with(align: .right), x: rateX, top: top + 4, width: rateWidth)
        ink.text("AMOUNT", Self.label.with(align: .right), x: amountX, top: top + 4, width: amountWidth)
        ink.rule(x: margin, y: top + Self.tableHeader - 2, width: width, gray: 0.2, weight: 0.8)
    }

    func drawLine(_ line: InvoiceLine, top: CGFloat, height: CGFloat, ink: PDFInk) {
        let y = top + 1
        let figures = InkStyle(9, align: .right, tabular: true)
        ink.text(dateText(line), Self.bodyTab, x: dateX, top: y, width: dateWidth)
        ink.text(descriptionText(line), Self.body, x: descX, top: y, width: descWidth)
        ink.text(currency.formatHours(line.hours), figures, x: hoursX, top: y, width: hoursWidth)
        ink.text(currency.format(line.rate), figures, x: rateX, top: y, width: rateWidth)
        ink.text(currency.format(line.amount), figures, x: amountX, top: y, width: amountWidth)
        ink.rule(x: margin, y: top + height, width: width, gray: 0.88, weight: 0.4)
    }

    func drawTotals(_ ink: PDFInk, top: CGFloat) {
        let labelX = rateX - 120, labelWidth = 120 + rateWidth
        ink.text("Billed hours: \(currency.formatHours(invoice.totals.billedHours))", InkStyle(8, gray: 0.35, tabular: true),
                 x: margin, top: top + 6, width: labelX - margin - 10)
        ink.text(invoice.draft.request.rounding.summary, InkStyle(8, gray: 0.35),
                 x: margin, top: top + 18, width: labelX - margin - 10)
        var y = top + 6
        for (index, row) in totalRows.enumerated() {
            let isLast = index == totalRows.count - 1
            if isLast {
                y += 4
                ink.rule(x: labelX, y: y - 2, width: margin + width - labelX, gray: 0.1, weight: 0.8)
            }
            let weight: InkStyle.Weight = row.bold ? .bold : .regular
            ink.text(row.label, InkStyle(9.5, weight, align: .right), x: labelX, top: y, width: labelWidth)
            ink.text(row.value, InkStyle(9.5, weight, align: .right, tabular: true), x: amountX, top: y, width: amountWidth)
            y += 14
            if isLast {
                ink.rule(x: amountX, y: y + 1, width: amountWidth, gray: 0.1, weight: 0.6)
                ink.rule(x: amountX, y: y + 3, width: amountWidth, gray: 0.1, weight: 0.6)
            }
        }
    }

    func drawNote(title: String, body: String, top: CGFloat, ink: PDFInk) {
        var y = top + 6
        if !title.isEmpty {
            ink.text(title.uppercased(), Self.label, x: margin, top: y, width: width)
            y += 12
        }
        ink.text(body, title.isEmpty ? InkStyle(8.5, gray: 0.35) : Self.body, x: margin, top: y, width: width)
    }

    func drawFooter(_ ink: PDFInk, number: Int, of count: Int) {
        let top = size.height - 30
        ink.rule(x: margin, y: top - 6, width: width, gray: 0.85, weight: 0.4)
        ink.text("Invoice \(invoice.number)", Self.small, x: margin, top: top, width: half)
        ink.text("Page \(number) of \(count)", InkStyle(7.5, gray: 0.4, align: .right, tabular: true),
                 x: margin + width - half, top: top, width: half)
    }
}
