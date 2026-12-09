import CoreText
import Foundation
import PDFKit

/// Builds the two documents that leave the office: the issue sheet (every sheet × every issue)
/// and the transmittal for one issue. Output is written fresh each time; nothing is edited in place.
enum RegisterExport {
    enum Failure: Error, LocalizedError {
        case unknownIssue
        case renderFailed

        var errorDescription: String? {
            switch self {
            case .unknownIssue: "That issue is no longer in the register."
            case .renderFailed: "The PDF could not be created."
            }
        }
    }

    static func columnHeading(_ issue: Issue) -> String {
        let date = dateText(issue.date)
        return issue.purpose.isEmpty ? date : "\(date) \(issue.purpose)"
    }

    static func dateText(_ date: Date) -> String {
        // ISO dates read the same in every office and sort correctly; the issuing office's time zone.
        date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day().dateSeparator(.dash))
    }

    // MARK: CSV

    /// UTF-8 with a byte-order mark so Excel reads accented titles correctly.
    static func issueSheetCSVData(_ register: Register) -> Data {
        Data([0xEF, 0xBB, 0xBF]) + Data(issueSheetCSV(register).utf8)
    }

    static func issueSheetCSV(_ register: Register) -> String {
        let lookups = register.issues.map(entryLookup)
        var lines = [(["Sheet", "Title"] + register.issues.map(columnHeading)).map(cell).joined(separator: ",")]
        for sheet in register.sheets {
            let revisions = lookups.map { $0[sheet.number]?.revision.text ?? "" }
            lines.append(([sheet.number, sheet.title] + revisions).map(cell).joined(separator: ","))
        }
        return lines.joined(separator: "\r\n") + "\r\n"
    }

    /// RFC 4180 quoting, plus a leading apostrophe on values a spreadsheet would run as a formula.
    static func cell(_ raw: String) -> String {
        var value = raw
        if let first = value.first, "=+-@\t\r\n".contains(first), value != "-" { value = "'" + value }
        guard value.contains(where: { ",\"\r\n".contains($0) }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    private static func entryLookup(_ issue: Issue) -> [String: IssueEntry] {
        Dictionary(issue.entries.map { ($0.number, $0) }, uniquingKeysWith: { first, _ in first })
    }

    // MARK: PDF

    static func issueSheetPDF(_ register: Register) throws -> Data {
        // Landscape A4. Sheet numbers are never truncated; as many of the latest issues as fit are
        // shown and the header says when earlier ones are only in the CSV.
        let page = CGSize(width: 842, height: 595)
        let numberWidth = PDFTable.measure(["Sheet"] + register.sheets.map(\.number), bold: true) + 10
        let issueWidth: CGFloat = 58
        let usable = page.width - PDFTable.margin * 2
        let fit = max(1, Int((usable - numberWidth - 140) / issueWidth))
        let shown = Array(register.issues.suffix(fit))
        let lookups = shown.map(entryLookup)
        var header = [register.project.isEmpty ? "Untitled project" : register.project, "Drawing issue sheet"]
        if register.issues.count > shown.count {
            header.append("Showing the latest \(shown.count) of \(register.issues.count) issues. Export CSV for all.")
        }
        let columns = ["Sheet", "Title"] + shown.map { "\(dateText($0.date))\n\($0.purpose)" }
        let rows = register.sheets.map { sheet in
            [sheet.number, sheet.title] + lookups.map { $0[sheet.number]?.revision.text ?? "" }
        }
        let titleWidth = usable - numberWidth - issueWidth * CGFloat(shown.count)
        return try PDFTable(pageSize: page, header: header, columns: columns,
                            widths: [numberWidth, titleWidth] + Array(repeating: issueWidth, count: shown.count),
                            rows: rows).render()
    }

    static func transmittalPDF(_ register: Register, issueID: UUID) throws -> Data {
        guard let issue = register.issues.first(where: { $0.id == issueID }) else { throw Failure.unknownIssue }
        let titles = Dictionary(register.sheets.map { ($0.number, $0.title) }, uniquingKeysWith: { a, _ in a })
        var header = [register.project.isEmpty ? "Untitled project" : register.project,
                      "Transmittal · \(dateText(issue.date))"]
        if !issue.purpose.isEmpty { header.append("Purpose: \(issue.purpose)") }
        if !issue.recipients.isEmpty { header.append("To: \(issue.recipients)") }
        header.append("\(issue.entries.count) \(issue.entries.count == 1 ? "document" : "documents")")
        let rows = issue.entries.map { entry in
            [entry.number, titles[entry.number] ?? "", entry.revision.text, entry.filename,
             String(entry.fingerprint.prefix(12))]
        }
        let page = CGSize(width: 595, height: 842)
        let usable = page.width - PDFTable.margin * 2
        let number = PDFTable.measure(["Sheet"] + issue.entries.map(\.number), bold: true) + 10
        let rev = PDFTable.measure(["Rev"] + issue.entries.map(\.revision.text), bold: true) + 10
        let hash: CGFloat = 76
        let remaining = max(120, usable - number - rev - hash)
        return try PDFTable(pageSize: page, header: header,
                            columns: ["Sheet", "Title", "Rev", "File", "SHA-256"],
                            widths: [number, remaining * 0.45, rev, remaining * 0.55, hash], rows: rows).render()
    }
}

/// Re-opens an export with PDFKit and checks its text, independent of the code that drew it.
enum ExportVerifier {
    enum Outcome: Equatable {
        case verified(pages: Int)
        case missing([String])
        case unreadable
    }

    static func verify(pdf data: Data, mustContain tokens: [String]) -> Outcome {
        guard let document = PDFDocument(data: data), document.pageCount > 0 else { return .unreadable }
        let text = document.string ?? ""
        let missing = tokens.filter { !text.contains($0) }
        return missing.isEmpty ? .verified(pages: document.pageCount) : .missing(missing)
    }
}

/// A plain paginated table: wrapped header lines, a column header row (up to two lines) repeated
/// on each page, then single-line rows. Callers size the identifier columns to fit their text.
private struct PDFTable {
    static let margin: CGFloat = 36
    static var bodyFont: CTFont { CTFontCreateWithName("Helvetica" as CFString, 8.5, nil) }
    static var boldFont: CTFont { CTFontCreateWithName("Helvetica-Bold" as CFString, 8.5, nil) }
    static var titleFont: CTFont { CTFontCreateWithName("Helvetica-Bold" as CFString, 14, nil) }

    let pageSize: CGSize
    let header: [String]
    let columns: [String]
    let widths: [CGFloat]
    let rows: [[String]]

    private let rowHeight: CGFloat = 16

    static func measure(_ texts: [String], bold: Bool) -> CGFloat {
        texts.map { width(of: $0, font: bold ? boldFont : bodyFont) }.max() ?? 0
    }

    static func width(of text: String, font: CTFont) -> CGFloat {
        CGFloat(CTLineGetTypographicBounds(line(text, font), nil, nil, nil))
    }

    static func line(_ text: String, _ font: CTFont) -> CTLine {
        let attributes: [NSAttributedString.Key: Any] = [.init(kCTFontAttributeName as String): font]
        return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
    }

    func render() throws -> Data {
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: pageSize)
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { throw RegisterExport.Failure.renderFailed }
        let margin = Self.margin
        let usable = pageSize.width - margin * 2
        let headerLines = header.enumerated().flatMap { index, text in
            wrap(text, font: index == 0 ? Self.titleFont : Self.bodyFont, width: usable).map { (index, $0) }
        }
        let columnLines = columns.contains { $0.contains("\n") } ? 2 : 1

        var index = 0
        var page = 1
        repeat {
            context.beginPDFPage(nil)
            var y = pageSize.height - margin
            // Header repeats in full on page 1 and as its first line afterwards.
            for (position, line) in headerLines where page == 1 || position == 0 {
                y -= position == 0 ? 18 : 12
                draw(line, font: position == 0 ? Self.titleFont : Self.bodyFont, x: margin, y: y, width: usable, in: context)
            }
            y -= 20
            for lineIndex in 0..<columnLines {
                let texts = columns.map { $0.components(separatedBy: "\n").dropFirst(lineIndex).first ?? "" }
                drawRow(texts, y: y - CGFloat(lineIndex) * 10, font: lineIndex == 0 ? Self.boldFont : Self.bodyFont, in: context)
            }
            y -= CGFloat(columnLines - 1) * 10
            context.setStrokeColor(CGColor(gray: 0, alpha: 1))
            context.stroke(CGRect(x: margin, y: y - 5, width: usable, height: 0.5))
            y -= rowHeight
            let floor = margin + rowHeight
            var drewRow = false
            while index < rows.count, y > floor || !drewRow {
                drawRow(rows[index], y: y, font: Self.bodyFont, in: context)
                context.setStrokeColor(CGColor(gray: 0.8, alpha: 1))
                context.stroke(CGRect(x: margin, y: y - 5, width: usable, height: 0.25))
                y -= rowHeight
                index += 1
                drewRow = true
            }
            draw("Page \(page) · Issue Sheet", font: Self.bodyFont, x: margin, y: margin - 16, width: usable, in: context)
            context.endPDFPage()
            page += 1
        } while index < rows.count
        context.closePDF()
        return data as Data
    }

    private func drawRow(_ cells: [String], y: CGFloat, font: CTFont, in context: CGContext) {
        var x = Self.margin
        for (cell, width) in zip(cells, widths) {
            draw(cell, font: font, x: x, y: y, width: width - 6, in: context)
            x += width
        }
    }

    /// Greedy word wrap for header lines so purpose and recipients are never cut off.
    private func wrap(_ text: String, font: CTFont, width: CGFloat) -> [String] {
        var lines: [String] = []
        var current = ""
        for word in text.split(separator: " ", omittingEmptySubsequences: false).map(String.init) {
            let candidate = current.isEmpty ? word : current + " " + word
            if Self.width(of: candidate, font: font) <= width || current.isEmpty {
                current = candidate
            } else {
                lines.append(current)
                current = word
            }
        }
        if !current.isEmpty || lines.isEmpty { lines.append(current) }
        return lines
    }

    /// Single line, truncated with an ellipsis to its column so cells never overlap.
    private func draw(_ text: String, font: CTFont, x: CGFloat, y: CGFloat, width: CGFloat, in context: CGContext) {
        let line = Self.line(text, font)
        let ellipsis = Self.line("…", font)
        let fitted = CTLineCreateTruncatedLine(line, Double(max(width, 8)), .end, ellipsis) ?? line
        context.textPosition = CGPoint(x: x, y: y)
        CTLineDraw(fitted, context)
    }
}
