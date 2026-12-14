import AppKit
import CoreGraphics
import Foundation
import PDFKit

/// Draws a pay application (summary page, then the continuation sheet) and reads the finished PDF back
/// to confirm that the amounts on the page are the amounts in the engine. Nothing is written if they differ.
enum PayApplicationPDF {
    enum Failure: Error, Equatable, LocalizedError {
        case blocked(errors: Int)
        case noApplication
        case drawFailed
        case verificationFailed(String)

        var errorDescription: String? {
            switch self {
            case .blocked(let errors): "\(errors) \(errors == 1 ? "problem is" : "problems are") still open. Fix \(errors == 1 ? "it" : "them") before exporting."
            case .noApplication: "There is no application to export."
            case .drawFailed: "Draw could not build the PDF."
            case .verificationFailed(let what): "The PDF was not saved because it did not match the worksheet: \(what)."
            }
        }
    }

    private static let letter = CGRect(x: 0, y: 0, width: 612, height: 792)
    private static let landscape = CGRect(x: 0, y: 0, width: 792, height: 612)
    /// Rows that fit above the totals row and the footer on a landscape page.
    static let rowsPerPage = 22

    /// Builds and verifies the PDF for one application. Throws if any error-level finding is open.
    static func make(job: Job, applicationIndex: Int, madeOn: String = PeriodDate.string(from: Date())) throws -> Data {
        guard job.applications.indices.contains(applicationIndex) else { throw Failure.noApplication }
        let findings = Checks.run(job, applicationIndex: applicationIndex)
        let verdict = Verdict(findings)
        guard verdict.errors == 0 else { throw Failure.blocked(errors: verdict.errors) }
        let sheet = Calculator.sheet(job, applicationIndex: applicationIndex)
        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data) else { throw Failure.drawFailed }
        var box = letter
        let info: [CFString: Any] = [kCGPDFContextTitle: "Application for Payment No. \(sheet.applicationNumber) — \(job.name)",
                                     kCGPDFContextCreator: "Draw"]
        guard let context = CGContext(consumer: consumer, mediaBox: &box, info as CFDictionary) else { throw Failure.drawFailed }

        let chunks = stride(from: 0, to: max(sheet.lines.count, 1), by: rowsPerPage).map {
            Array(sheet.lines[$0..<min($0 + rowsPerPage, sheet.lines.count)])
        }
        let pageCount = 1 + chunks.count
        begin(context, letter)
        drawSummary(context, job: job, sheet: sheet, findings: findings, verdict: verdict, madeOn: madeOn, page: 1, of: pageCount)
        context.endPDFPage()
        for (index, rows) in chunks.enumerated() {
            begin(context, landscape)
            drawContinuation(context, job: job, sheet: sheet, rows: rows, last: index == chunks.count - 1, page: index + 2, of: pageCount)
            context.endPDFPage()
        }
        context.closePDF()
        let output = data as Data
        try verify(output, sheet: sheet, expectedPages: pageCount)
        return output
    }

    // MARK: Read-back

    /// Opens the PDF as a reader would and checks every amount that matters.
    static func verify(_ data: Data, sheet: Sheet, expectedPages: Int) throws {
        guard let document = PDFDocument(data: data), document.pageCount == expectedPages else {
            throw Failure.verificationFailed("page count")
        }
        let text = document.string ?? ""
        // Every amount must appear as a whole word, so "$5.00" cannot pass because "$15.00" is on the page, and a
        // cell clipped by a column that is too narrow fails here instead of shipping a wrong number.
        let words = Set(text.split(whereSeparator: \.isWhitespace).map(String.init))
        let summary = sheet.summary
        let required: [(String, String)] = [
            ("contract sum to date", Money.format(summary.contractToDate)),
            ("total completed and stored", Money.format(summary.completedAndStored)),
            ("retainage", Money.format(summary.retainage)),
            ("total earned less retainage", Money.format(summary.earnedLessRetainage)),
            ("previous certificates", Money.format(summary.previousCertificates)),
            ("current payment due", Money.format(summary.currentDue)),
            ("balance to finish", Money.format(summary.balanceToFinish))
        ]
        for (name, amount) in required where !words.contains(amount) { throw Failure.verificationFailed("\(name) \(amount) is missing") }
        guard text.contains("No. \(sheet.applicationNumber)") else { throw Failure.verificationFailed("application number") }
        for row in sheet.lines {
            let cells = [row.line.scheduledCents, row.previous, row.work, row.stored, row.completed, row.balance, row.retainage]
            for cents in cells where !words.contains(Money.cell(cents)) {
                throw Failure.verificationFailed("line \(row.line.number) amount \(Money.cell(cents)) is missing or clipped")
            }
        }
        let totals = Calculator.totals(sheet)
        for cents in [totals.scheduled, totals.previous, totals.work, totals.stored, totals.completed, totals.balance, totals.retainage]
        where !words.contains(Money.cell(cents)) {
            throw Failure.verificationFailed("totals row amount \(Money.cell(cents)) is missing or clipped")
        }
    }

    // MARK: Pages

    private static func begin(_ context: CGContext, _ rect: CGRect) {
        var box = rect
        let info = [kCGPDFContextMediaBox as String: Data(bytes: &box, count: MemoryLayout<CGRect>.size)] as CFDictionary
        context.beginPDFPage(info)
    }

    private static func drawSummary(_ ctx: CGContext, job: Job, sheet: Sheet, findings: [Finding], verdict: Verdict, madeOn: String, page: Int, of pages: Int) {
        let page612 = letter
        let left: CGFloat = 54, right = page612.width - 54
        let width = right - left
        var y: CGFloat = 54
        text(ctx, "Application for Payment", at: CGRect(x: left, y: y, width: width, height: 30), size: 22, weight: .semibold, page: page612)
        y += 30
        text(ctx, "No. \(sheet.applicationNumber)  ·  Through \(PeriodDate.display(sheet.periodTo))", at: CGRect(x: left, y: y, width: width, height: 18), size: 12, color: .darkGray, page: page612)
        y += 34
        let facts: [(String, String)] = [("Project", job.name), ("Owner", job.owner), ("Contractor", job.contractor), ("Project no.", job.projectNumber)]
        for (label, value) in facts where !value.isEmpty {
            text(ctx, label.uppercased(), at: CGRect(x: left, y: y + 1, width: 90, height: 14), size: 8, weight: .semibold, color: .gray, page: page612)
            text(ctx, value, at: CGRect(x: left + 96, y: y, width: width - 96, height: 16), size: 11, page: page612)
            y += 20
        }
        y += 14
        rule(ctx, y: y, from: left, to: right, page: page612, weight: 1)
        y += 12
        let summary = sheet.summary
        let lines: [(String, String, Bool)] = [
            ("1  Original contract sum", Money.format(summary.originalContract), false),
            ("2  Net change by approved change orders", Money.format(summary.netChangeOrders), false),
            ("3  Contract sum to date", Money.format(summary.contractToDate), false),
            ("4  Total completed and stored to date", Money.format(summary.completedAndStored), false),
            ("5  Retainage (\(Money.percentText(sheet.retainageBP)))", Money.format(summary.retainage), false),
            ("6  Total earned less retainage", Money.format(summary.earnedLessRetainage), false),
            ("7  Less previous certificates for payment", Money.format(summary.previousCertificates), false),
            ("8  Current payment due", Money.format(summary.currentDue), true),
            ("9  Balance to finish, including retainage", Money.format(summary.balanceToFinish), false)
        ]
        for (label, amount, strong) in lines {
            if strong {
                rule(ctx, y: y, from: left, to: right, page: page612, weight: 0.5)
                y += 8
            }
            text(ctx, label, at: CGRect(x: left, y: y, width: width - 140, height: 20), size: strong ? 13 : 11, weight: strong ? .semibold : .regular, page: page612)
            text(ctx, amount, at: CGRect(x: right - 140, y: y, width: 140, height: 20), size: strong ? 15 : 11, weight: strong ? .semibold : .regular, align: .right, mono: true, page: page612)
            y += strong ? 28 : 21
            if strong { rule(ctx, y: y - 4, from: left, to: right, page: page612, weight: 0.5); y += 6 }
        }
        y += 14
        text(ctx, "CHECKS", at: CGRect(x: left, y: y, width: width, height: 12), size: 8, weight: .semibold, color: .gray, page: page612)
        y += 15
        text(ctx, verdict.headline, at: CGRect(x: left, y: y, width: width, height: 16), size: 11, weight: .medium, page: page612)
        y += 20
        for finding in findings.prefix(8) {
            text(ctx, "• " + finding.title, at: CGRect(x: left + 8, y: y, width: width - 8, height: 14), size: 9.5, color: .darkGray, page: page612)
            y += 15
        }
        if findings.count > 8 { text(ctx, "…and \(findings.count - 8) more.", at: CGRect(x: left + 8, y: y, width: width, height: 14), size: 9.5, color: .darkGray, page: page612) }
        // Signature lines are left blank for people to sign.
        let sign = page612.height - 130
        for (index, label) in ["Contractor", "Owner or architect"].enumerated() {
            let x = left + CGFloat(index) * (width / 2 + 10)
            rule(ctx, y: sign, from: x, to: x + width / 2 - 20, page: page612, weight: 0.5)
            text(ctx, label + "  ·  signature and date", at: CGRect(x: x, y: sign + 4, width: width / 2 - 20, height: 12), size: 8, color: .gray, page: page612)
        }
        footer(ctx, "Prepared with Draw on \(madeOn). Arithmetic was prepared by software; it is not an AIA document or a certification. Page \(page) of \(pages).", page: page612)
    }

    private static let columns: [(title: String, width: CGFloat, right: Bool)] = [
        ("No.", 30, false), ("Description of work", 142, false), ("Scheduled", 72, true), ("Previous", 72, true),
        ("This period", 72, true), ("Stored", 66, true), ("Completed", 76, true), ("%", 46, true), ("Balance", 72, true), ("Retainage", 70, true)
    ]

    private static func drawContinuation(_ ctx: CGContext, job: Job, sheet: Sheet, rows: [LineResult], last: Bool, page: Int, of pages: Int) {
        let pageBox = landscape
        let left: CGFloat = 36
        var y: CGFloat = 36
        text(ctx, "Continuation Sheet", at: CGRect(x: left, y: y, width: 400, height: 20), size: 14, weight: .semibold, page: pageBox)
        text(ctx, "\(job.name)  ·  Application \(sheet.applicationNumber), through \(PeriodDate.display(sheet.periodTo))", at: CGRect(x: left + 160, y: y + 3, width: 560, height: 16), size: 9.5, color: .darkGray, align: .right, page: pageBox)
        y += 34
        func cells(_ values: [String], bold: Bool, color: NSColor = .black) {
            var x = left
            for (index, column) in columns.enumerated() {
                text(ctx, values[index], at: CGRect(x: x + 2, y: y, width: column.width - 4, height: 14), size: 8, weight: bold ? .semibold : .regular, color: color, align: column.right ? .right : .left, mono: column.right && !bold, page: pageBox)
                x += column.width
            }
            y += 20
        }
        cells(columns.map(\.title), bold: true, color: .darkGray)
        rule(ctx, y: y - 4, from: left, to: left + columns.reduce(0) { $0 + $1.width }, page: pageBox, weight: 0.8)
        for row in rows {
            cells([
                row.line.number, row.line.title + (row.line.changeOrder.map { "  (\($0))" } ?? ""), Money.cell(row.line.scheduledCents),
                Money.cell(row.previous), Money.cell(row.work), Money.cell(row.stored), Money.cell(row.completed),
                row.percentBP.map { Money.percentText($0) } ?? "—", Money.cell(row.balance), Money.cell(row.retainage)
            ], bold: false)
        }
        if last {
            let t = Calculator.totals(sheet)
            rule(ctx, y: y - 4, from: left, to: left + columns.reduce(0) { $0 + $1.width }, page: pageBox, weight: 0.8)
            cells(["", "Totals", Money.cell(t.scheduled), Money.cell(t.previous), Money.cell(t.work), Money.cell(t.stored),
                   Money.cell(t.completed), Money.basisPoints(of: t.completed, in: t.scheduled).map { Money.percentText($0) } ?? "—",
                   Money.cell(t.balance), Money.cell(t.retainage)], bold: true)
        }
        footer(ctx, "Prepared with Draw. Page \(page) of \(pages).", page: pageBox)
    }

    // MARK: Drawing helpers (y measured from the top of the page)

    private static func text(_ ctx: CGContext, _ string: String, at rect: CGRect, size: CGFloat, weight: NSFont.Weight = .regular,
                             color: NSColor = .black, align: NSTextAlignment = .left, mono: Bool = false, page: CGRect) {
        let style = NSMutableParagraphStyle()
        style.alignment = align
        style.lineBreakMode = .byTruncatingTail
        let font = mono ? NSFont.monospacedDigitSystemFont(ofSize: size, weight: weight) : NSFont.systemFont(ofSize: size, weight: weight)
        let attributed = NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
        let flipped = CGRect(x: rect.minX, y: page.height - rect.minY - rect.height, width: rect.width, height: rect.height)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        attributed.draw(with: flipped, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine])
        NSGraphicsContext.restoreGraphicsState()
    }

    private static func rule(_ ctx: CGContext, y: CGFloat, from: CGFloat, to: CGFloat, page: CGRect, weight: CGFloat) {
        ctx.setStrokeColor(NSColor.gray.cgColor)
        ctx.setLineWidth(weight)
        ctx.move(to: CGPoint(x: from, y: page.height - y))
        ctx.addLine(to: CGPoint(x: to, y: page.height - y))
        ctx.strokePath()
    }

    private static func footer(_ ctx: CGContext, _ string: String, page: CGRect) {
        text(ctx, string, at: CGRect(x: 36, y: page.height - 30, width: page.width - 72, height: 12), size: 7.5, color: .gray, page: page)
    }
}

/// CSV of one application, one row per line plus a totals row.
enum PayApplicationCSV {
    static func make(job: Job, applicationIndex: Int) -> String? {
        guard job.applications.indices.contains(applicationIndex) else { return nil }
        let sheet = Calculator.sheet(job, applicationIndex: applicationIndex)
        var out = ["Application,Line,Description,Change order,Scheduled,Previous,This period,Stored,Completed,Percent,Balance,Retainage"]
        for row in sheet.lines {
            out.append([
                String(sheet.applicationNumber), field(row.line.number), field(row.line.title), field(row.line.changeOrder ?? ""),
                Money.plain(row.line.scheduledCents), Money.plain(row.previous), Money.plain(row.work), Money.plain(row.stored),
                Money.plain(row.completed), row.percentBP.map { Money.percentText($0) } ?? "", Money.plain(row.balance), Money.plain(row.retainage)
            ].joined(separator: ","))
        }
        let t = Calculator.totals(sheet)
        out.append(["", "", "Totals", "", Money.plain(t.scheduled), Money.plain(t.previous), Money.plain(t.work), Money.plain(t.stored),
                    Money.plain(t.completed), "", Money.plain(t.balance), Money.plain(t.retainage)].joined(separator: ","))
        return out.joined(separator: "\r\n") + "\r\n"
    }

    /// Quotes a text field and neutralises spreadsheet formulas ("=", "+", "-", "@" at the start).
    static func field(_ value: String) -> String {
        var text = value.replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: "\n", with: " ")
        if let first = text.first, "=+-@\t".contains(first) { text = "'" + text }
        guard text.contains(",") || text.contains("\"") || text.hasPrefix("'") else { return text }
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
