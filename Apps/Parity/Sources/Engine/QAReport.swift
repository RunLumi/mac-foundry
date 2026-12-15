import AppKit
import CoreText
import PDFKit

/// The QA report a translator sends with the delivery: CSV for the project manager's spreadsheet,
/// PDF for the client. Both list every finding with its status; nothing is hidden.
struct QAReport: Sendable {
    enum ExportError: LocalizedError, Equatable {
        case verificationFailed(String)

        var errorDescription: String? { "The report could not be verified, so it was not saved." }
        var recoverySuggestion: String? {
            switch self { case .verificationFailed(let why): "\(why) Try exporting again; if it repeats, export CSV instead." }
        }
    }

    var result: ProofResult
    /// Finding ids the translator marked "Not an error".
    var dismissed: Set<String>
    var date: Date

    var openFindings: [Finding] { result.findings.filter { !dismissed.contains($0.id) } }

    func count(_ severity: Severity, open: Bool = true) -> Int {
        (open ? openFindings : result.findings).filter { $0.severity == severity }.count
    }

    var verdict: Verdict { Verdict(errors: count(.error), checks: count(.check), style: count(.style)) }

    /// One line that states the outcome; it appears in the app, the PDF and the CSV header.
    var summaryLine: String {
        let dismissedCount = result.findings.count - openFindings.count
        var line = "\(verdict.headline) · \(result.segmentCount.formatted()) segments in \(result.files.count) \(result.files.count == 1 ? "file" : "files")"
        if dismissedCount > 0 { line += " · \(dismissedCount) marked not an error" }
        return line
    }

    // MARK: CSV

    func csv() -> Data {
        var rows = [["File", "Segment", "Severity", "Check", "Issue", "Source", "Target", "Status"]]
        for finding in result.findings {
            rows.append([finding.segment.fileName, finding.segment.label, finding.severity.title, finding.kind.title,
                         finding.detail, Self.clip(finding.segment.source.display), Self.clip(finding.segment.target?.display ?? ""),
                         dismissed.contains(finding.id) ? "Not an error" : "Open"])
        }
        let text = rows.map { $0.map(Self.csvField).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
        // A UTF-8 byte-order mark, so Excel shows accented and CJK text correctly.
        return Data([0xEF, 0xBB, 0xBF]) + Data(text.utf8)
    }

    /// RFC 4180 quoting, and a leading apostrophe on cells a spreadsheet would run as a formula.
    static func csvField(_ value: String) -> String {
        var cell = value
        if let first = cell.first, "=+-@\t\r".contains(first) { cell = "'" + cell }
        // Check scalars, not Characters: "\r\n" is one Character, so a lone "\n" would slip past.
        if cell.unicodeScalars.contains(where: { $0 == "," || $0 == "\"" || $0 == "\r" || $0 == "\n" }) {
            cell = "\"" + cell.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return cell
    }

    /// Segment text in reports is cut at 2,000 characters so one huge segment cannot bloat the report.
    static func clip(_ text: String, limit: Int = 2_000) -> String {
        text.count > limit ? String(text.prefix(limit)) + " … (\(text.count - limit) more characters)" : text
    }

    /// The line that introduces a finding in the PDF; with the detail, it identifies the finding.
    func header(_ finding: Finding) -> String {
        "\(finding.severity.title.uppercased()) · \(finding.kind.title) · \(finding.segment.fileName) · segment \(finding.segment.label) · \(dismissed.contains(finding.id) ? "Marked not an error" : "Open")"
    }

    // MARK: PDF

    /// Draws the PDF, then reads it back with PDFKit and checks that the summary and every finding are in it.
    func pdf() throws -> Data {
        let (data, complete) = Self.render(attributed())
        guard complete else { throw ExportError.verificationFailed("The report is too long for one PDF.") }
        try verify(data)
        return data
    }

    func verify(_ data: Data) throws {
        guard let document = PDFDocument(data: data), document.pageCount > 0, let text = document.string else {
            throw ExportError.verificationFailed("The PDF could not be read back.")
        }
        let squeezed = Self.squeeze(text)
        guard squeezed.contains(Self.squeeze(summaryLine)) else {
            throw ExportError.verificationFailed("The summary is missing from the PDF.")
        }
        // Findings appear in order, so each is searched for after the previous one: a repeated detail
        // ("No translation.") cannot stand in for a missing finding, and the scan stays linear.
        var position = squeezed.startIndex
        for finding in result.findings {
            guard let found = squeezed.range(of: Self.squeeze(header(finding) + finding.detail), range: position..<squeezed.endIndex) else {
                throw ExportError.verificationFailed("Segment \(finding.segment.label) is missing from the PDF.")
            }
            position = found.upperBound
        }
    }

    static func squeeze(_ text: String) -> String {
        String(text.unicodeScalars.filter { !CharacterSet.whitespacesAndNewlines.contains($0) }.map(Character.init))
    }

    func attributed() -> NSAttributedString {
        let out = NSMutableAttributedString()
        let body = NSFont.systemFont(ofSize: 9.5)
        let bold = NSFont.boldSystemFont(ofSize: 9.5)
        let small = NSFont.systemFont(ofSize: 8.5)
        let ink = NSColor.black, grey = NSColor(white: 0.35, alpha: 1)
        func add(_ text: String, _ font: NSFont, _ color: NSColor = ink, spacing: CGFloat = 2) {
            let style = NSMutableParagraphStyle()
            style.paragraphSpacing = spacing
            style.lineBreakMode = .byWordWrapping
            out.append(NSAttributedString(string: text + "\n", attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style]))
        }
        add("Parity QA report", .boldSystemFont(ofSize: 18), spacing: 4)
        add(date.formatted(date: .long, time: .shortened), small, grey, spacing: 10)
        add(summaryLine, bold, spacing: 8)
        for file in result.files {
            add("\(file.name) — XLIFF \(file.version), \(file.sourceLanguage) → \(file.targetLanguage), \(file.segments.count) segments\(file.skippedUnits > 0 ? ", \(file.skippedUnits) locked units skipped" : "")", small, grey)
        }
        if let glossary = result.glossary {
            add("Glossary: \(glossary.name), \(glossary.entries.count) terms", small, grey)
        }
        add("Checked: untranslated, numbers, tags, links and emails, terminology, consistency, same as source, end punctuation, spaces. Not checked: meaning, grammar, spelling, style guides or legal adequacy.", small, grey, spacing: 12)
        if result.findings.isEmpty { add("No findings.", body) }
        for finding in result.findings {
            add(header(finding), bold, spacing: 1)
            add(finding.detail, body, spacing: 1)
            add("Source: \(Self.clip(finding.segment.source.display))", small, grey, spacing: 1)
            add("Target: \(Self.clip(finding.segment.target?.display ?? "(none)"))", small, grey, spacing: 8)
        }
        return out
    }

    static let maxPages = 5_000

    /// Paginates attributed text onto US Letter pages with CoreText. `complete` is false if the text
    /// did not fit within `maxPages` pages.
    static func render(_ text: NSAttributedString) -> (data: Data, complete: Bool) {
        let data = NSMutableData()
        var page = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &page, nil) else { return (Data(), false) }
        let framesetter = CTFramesetterCreateWithAttributedString(text)
        let frameRect = page.insetBy(dx: 54, dy: 54)
        var location = 0
        var pageNumber = 0
        repeat {
            pageNumber += 1
            context.beginPDFPage(nil)
            let path = CGPath(rect: frameRect, transform: nil)
            let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: location, length: 0), path, nil)
            CTFrameDraw(frame, context)
            let visible = CTFrameGetVisibleStringRange(frame)
            let footer = NSAttributedString(string: "Parity · page \(pageNumber)",
                                            attributes: [.font: NSFont.systemFont(ofSize: 7.5), .foregroundColor: NSColor.gray])
            context.textPosition = CGPoint(x: 54, y: 30)
            CTLineDraw(CTLineCreateWithAttributedString(footer), context)
            context.endPDFPage()
            // A frame that fits nothing would loop forever; stop instead.
            guard visible.length > 0 else { break }
            location += visible.length
        } while location < text.length && pageNumber < maxPages
        context.closePDF()
        return (data as Data, location >= text.length)
    }
}

/// The delivery verdict. Errors block delivery; checks and style do not.
struct Verdict: Equatable, Sendable {
    var errors: Int
    var checks: Int
    var style: Int

    enum Level: Sendable { case blocked, review, clean }

    var level: Level { errors > 0 ? .blocked : (checks > 0 ? .review : .clean) }

    var headline: String {
        switch level {
        case .blocked: "\(errors) \(errors == 1 ? "error" : "errors") to fix"
        case .review: "No errors · \(checks) to check"
        case .clean: style > 0 ? "Ready to deliver · \(style) style notes" : "Ready to deliver"
        }
    }
}
