import Foundation

public enum SourceFormat: String, Sendable, CaseIterable {
    case pdf, docx, doc, rtf, plainText

    public var displayName: String {
        switch self {
        case .pdf: "PDF"
        case .docx: "Word (.docx)"
        case .doc: "Word (.doc)"
        case .rtf: "RTF"
        case .plainText: "Plain text"
        }
    }

    public static let supportedExtensions = ["pdf", "docx", "doc", "rtf", "txt", "text", "md", "markdown"]

    public static func detect(pathExtension: String) -> SourceFormat? {
        switch pathExtension.lowercased() {
        case "pdf": .pdf
        case "docx": .docx
        case "doc": .doc
        case "rtf": .rtf
        case "txt", "text", "md", "markdown": .plainText
        default: nil
        }
    }
}

/// One paragraph of normalised text. `page` is 1-based and only known for PDF sources.
public struct SourceParagraph: Sendable, Equatable, Hashable {
    public let text: String
    public let page: Int?

    public init(text: String, page: Int? = nil) {
        self.text = text
        self.page = page
    }
}

public struct ExtractedDocument: Sendable, Equatable {
    public let name: String
    public let format: SourceFormat
    /// Lowercase hex SHA-256 of the file bytes as read.
    public let sha256: String
    public let pageCount: Int?
    public let paragraphs: [SourceParagraph]

    public init(name: String, format: SourceFormat, sha256: String, pageCount: Int?, paragraphs: [SourceParagraph]) {
        self.name = name
        self.format = format
        self.sha256 = sha256
        self.pageCount = pageCount
        self.paragraphs = paragraphs
    }
}

enum TextParagraphs {
    /// One paragraph per non-empty line (Word, RTF and text without blank lines).
    static func lines(_ normalized: String, page: Int? = nil) -> [SourceParagraph] {
        normalized.split(separator: "\n").map { SourceParagraph(text: String($0), page: page) }
    }

    /// Blank-line separated blocks with their lines joined (hard-wrapped text and Markdown).
    static func blocks(_ normalized: String) -> [SourceParagraph] {
        normalized.components(separatedBy: "\n\n")
            .map { $0.split(separator: "\n").joined(separator: " ") }
            .filter { !$0.isEmpty }
            .map { SourceParagraph(text: $0) }
    }

    static func plainText(_ normalized: String) -> [SourceParagraph] {
        normalized.contains("\n\n") ? blocks(normalized) : lines(normalized)
    }
}

/// Rebuilds paragraphs from PDF text lines. PDFs store lines, not paragraphs, so this is a heuristic:
/// a blank line, a short line ending in . : ; ! or ?, or a following line that starts with clause
/// numbering ("1.", "12.3", "(a)", "Section") ends a paragraph. A wrong guess only changes where
/// paragraph breaks fall; paragraph breaks are never reported as text changes.
enum PDFParagraphs {
    static let clauseStart = #"^(\(?[0-9]{1,3}[.)]|[0-9]{1,3}(\.[0-9]{1,3})+|\([a-zA-Z]{1,4}\)|[a-z][.)]|(Section|SECTION|Article|ARTICLE|Schedule|SCHEDULE|Clause|CLAUSE)\s+[0-9A-Z]{1,4}[.:]?)\s"#
    static let pageNumber = #"^(?i)(page\s*)?[-–—]?\s*[0-9]{1,4}\s*[-–—]?(\s*(of|/)\s*[0-9]{1,4})?$"#

    static func paragraphs(lines rawLines: [Substring], page: Int) -> [SourceParagraph] {
        let lines = dropPageNumbers(rawLines, page: page)
        let longest = lines.map(\.count).max() ?? 0
        var result: [SourceParagraph] = []
        var current: [Substring] = []
        func flush() {
            guard !current.isEmpty else { return }
            result.append(SourceParagraph(text: current.joined(separator: " "), page: page))
            current = []
        }
        for line in lines {
            if line.isEmpty { flush(); continue }
            if line.range(of: clauseStart, options: .regularExpression) != nil { flush() }
            current.append(line)
            if endsParagraph(line, longest: longest) { flush() }
        }
        flush()
        return result
    }

    /// Adds one page's paragraphs, rejoining a paragraph that a page break split: the previous page
    /// ended mid-sentence and this page does not open with clause numbering.
    static func append(_ page: [SourceParagraph], to result: inout [SourceParagraph]) {
        guard let first = page.first, let previous = result.last, let last = previous.text.last,
              !".:;!?".contains(last), first.text.range(of: clauseStart, options: .regularExpression) == nil else {
            result += page
            return
        }
        result[result.count - 1] = SourceParagraph(text: previous.text + " " + first.text, page: previous.page)
        result += page.dropFirst()
    }

    static func endsParagraph(_ line: Substring, longest: Int) -> Bool {
        guard let last = line.last, ".:;!?".contains(last) else { return false }
        return Double(line.count) < Double(longest) * 0.8
    }

    /// Drops a page number ("3", "- 3 -", "Page 3 of 12") from the first or last line of a page,
    /// so repagination does not show up as changed text. Only a number equal to this page's number is
    /// dropped (or one less, when decorated with "Page", dashes or "of", for an unnumbered cover), so a
    /// real value such as "30" on its own line at a page edge is still compared.
    static func dropPageNumbers(_ lines: [Substring], page: Int) -> [Substring] {
        var lines = lines
        while let last = lines.last, last.isEmpty { lines.removeLast() }
        while let first = lines.first, first.isEmpty { lines.removeFirst() }
        if let last = lines.last, isPageNumber(last, page: page) { lines.removeLast() }
        if let first = lines.first, isPageNumber(first, page: page) { lines.removeFirst() }
        return lines
    }

    static func isPageNumber(_ line: Substring, page: Int) -> Bool {
        guard line.range(of: pageNumber, options: .regularExpression) != nil,
              let digits = line.range(of: "[0-9]{1,4}", options: .regularExpression),
              let value = Int(line[digits]) else { return false }
        if value == page { return true }
        let decorated = line.trimmingCharacters(in: .whitespaces).count > line[digits].count
        return decorated && value == page - 1
    }
}
