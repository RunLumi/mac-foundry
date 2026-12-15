import Foundation

/// Required terminology: when a source term appears, the target must contain the given target term.
struct Glossary: Hashable, Sendable {
    struct Entry: Hashable, Sendable {
        var source: String
        var target: String
    }

    enum ReadError: LocalizedError, Equatable {
        case unreadable(String)
        case unsupported(String)
        case tooLarge(String)
        case empty(String)

        var errorDescription: String? {
            switch self {
            case .unreadable(let name): "“\(name)” could not be read as a glossary."
            case .unsupported(let name): "“\(name)” is not a CSV or tab-separated glossary."
            case .tooLarge(let name): "“\(name)” is larger than 2 MB."
            case .empty(let name): "“\(name)” has no term pairs."
            }
        }

        var recoverySuggestion: String? {
            "Use a UTF-8 CSV or tab-separated file with two columns: source term, required target term."
        }
    }

    static let maxBytes = 2 * 1024 * 1024
    static let extensions: Set<String> = ["csv", "tsv", "txt"]
    static let maxEntries = 20_000

    var name: String
    var entries: [Entry] {
        didSet { index = Self.makeIndex(entries) }
    }
    /// Entries by the first word of their source term, so each segment looks up only its own words.
    private var index: [String: [Entry]]

    init(name: String, entries: [Entry]) {
        self.name = name
        self.entries = entries
        self.index = Self.makeIndex(entries)
    }

    static func == (lhs: Glossary, rhs: Glossary) -> Bool { lhs.name == rhs.name && lhs.entries == rhs.entries }
    func hash(into hasher: inout Hasher) { hasher.combine(name); hasher.combine(entries) }

    private static func makeIndex(_ entries: [Entry]) -> [String: [Entry]] {
        var index: [String: [Entry]] = [:]
        for entry in entries {
            guard let first = words(entry.source).first else { continue }
            index[first, default: []].append(entry)
        }
        return index
    }

    /// Lowercased words: runs of letters and digits.
    static func words(_ text: String) -> [String] {
        text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    static func read(_ url: URL) throws -> Glossary {
        let name = url.lastPathComponent
        guard extensions.contains(url.pathExtension.lowercased()) else { throw ReadError.unsupported(name) }
        let data = try BoundedFile.read(url, limit: maxBytes, unreadable: ReadError.unreadable(name),
                                        tooLarge: ReadError.tooLarge(name))
        return try parse(data, name: name)
    }

    static func parse(_ data: Data, name: String) throws -> Glossary {
        guard data.count <= maxBytes else { throw ReadError.tooLarge(name) }
        // UTF-8 (with or without a byte-order mark), or UTF-16 only when it says so with a byte-order mark.
        let utf16BOM = data.starts(with: [0xFF, 0xFE]) || data.starts(with: [0xFE, 0xFF])
        guard var text = utf16BOM ? String(data: data, encoding: .utf16) : String(data: data, encoding: .utf8) else {
            throw ReadError.unreadable(name)
        }
        if text.hasPrefix("\u{FEFF}") { text.removeFirst() }
        var entries: [Entry] = []
        var seen = Set<String>()
        for (index, line) in text.split(whereSeparator: \.isNewline).enumerated() {
            let fields = split(String(line)).map { $0.trimmingCharacters(in: .whitespaces) }
            guard fields.count >= 2, !fields[0].isEmpty, !fields[1].isEmpty else { continue }
            // A header row is optional.
            if index == 0, fields[0].lowercased() == "source", fields[1].lowercased() == "target" { continue }
            let key = fields[0].lowercased()
            guard !seen.contains(key) else { continue }
            seen.insert(key)
            entries.append(Entry(source: fields[0], target: fields[1]))
            if entries.count == maxEntries { break }
        }
        guard !entries.isEmpty else { throw ReadError.empty(name) }
        return Glossary(name: name, entries: entries)
    }

    /// Splits one CSV, semicolon-CSV (European Excel) or TSV line, honouring double-quoted fields.
    static func split(_ line: String) -> [String] {
        let separator: Character = line.contains("\t") ? "\t" : (line.contains(";") && !line.contains(",") ? ";" : ",")
        var fields: [String] = [], field = "", quoted = false
        var iterator = Array(line).makeIterator()
        var pending: Character? = nil
        while let char = pending ?? iterator.next() {
            pending = nil
            if quoted {
                if char == "\"" {
                    if let next = iterator.next() {
                        if next == "\"" { field.append("\"") } else { quoted = false; pending = next }
                    } else { quoted = false }
                } else { field.append(char) }
            } else if char == "\"", field.isEmpty {
                quoted = true
            } else if char == separator {
                fields.append(field); field = ""
            } else {
                field.append(char)
            }
        }
        fields.append(field)
        return fields
    }

    /// Entries whose source term occurs as a whole word in `source` but whose target term is not in `target`.
    /// Target matching is a case-insensitive substring, so compounds (Akku → Akkulaufzeit) count.
    func violations(source: String, target: String) -> [Entry] {
        // Candidate entries come from the segment's own words (linear in the segment, not the glossary);
        // the word-boundary test runs only on those.
        var seen = Set<String>()
        let candidates = Self.words(source).flatMap { word -> [Entry] in
            guard seen.insert(word).inserted else { return [] }
            return index[word] ?? []
        }
        return candidates.filter { entry in
            // Whole-term match that also works for terms that start or end with a symbol (C++, .NET).
            source.range(of: "(?<![\\p{L}\\p{N}])\(NSRegularExpression.escapedPattern(for: entry.source))(?![\\p{L}\\p{N}])",
                         options: [.regularExpression, .caseInsensitive]) != nil
                && target.range(of: entry.target, options: [.caseInsensitive, .diacriticInsensitive]) == nil
        }
    }
}
