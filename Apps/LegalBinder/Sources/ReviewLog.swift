import Foundation

/// CSV record of which flagged pages were reviewed before the binder was built.
/// Stable English, machine-readable output: nothing here is localized. A flag is a review aid, not a
/// determination, and the note row says so. Lines end in "\n" and the file is UTF-8 without a BOM.
enum ReviewLog {
    /// One finding as it appears in the log.
    struct Row: Equatable {
        let position: Int
        let label: String?
        let fileName: String
        let page: Int
        /// `Finding.Kind.rawValue`, a stable English identifier.
        let kind: String
        let reviewed: Bool
    }

    private static let triggers: Set<Unicode.Scalar> = ["=", "+", "-", "@", "\t", "\r"]
    private static let quoteTriggers: Set<Unicode.Scalar> = [",", "\"", "\r", "\n"]

    static let note = "# Legal Binder review log. A flag is a review aid, not a determination. The binder is not redacted."
    static let header = "Position,Exhibit,File,Page,Finding,Review state"

    /// Full CSV text: the note row, the header, then one line per row, each terminated by "\n".
    static func csv(rows: [Row]) -> String {
        var lines = [note, header]
        lines += rows.map { row in
            [
                String(row.position),
                cell(row.label ?? ""),
                cell(row.fileName),
                String(row.page),
                cell(row.kind),
                row.reviewed ? "reviewed" : "not reviewed",
            ].joined(separator: ",")
        }
        return lines.map { $0 + "\n" }.joined()
    }

    /// Rows for every finding in the order the model lists them. Each finding is resolved to its exhibit's
    /// position, label and file name. A finding whose exhibit has gone missing is left out rather than guessed.
    @MainActor static func rows(for model: BinderModel) -> [Row] {
        model.findings.compactMap { finding in
            guard let index = model.exhibits.firstIndex(where: { $0.id == finding.exhibitID }) else { return nil }
            let exhibit = model.exhibits[index]
            return Row(
                position: index + 1,
                label: model.options.labelExhibits ? model.options.labelStyle.label(index) : nil,
                fileName: exhibit.url.lastPathComponent,
                page: finding.page,
                kind: finding.kind.rawValue,
                reviewed: model.reviewed.contains(finding.id)
            )
        }
    }

    /// Suggested save name, for example "Smith Review Log.csv". The prefix is validated upstream.
    static func defaultFileName(prefix: String) -> String {
        "\(prefix) Review Log.csv"
    }

    /// A free-text cell: spreadsheet formulas are neutralised first, then RFC 4180 quoting applies.
    private static func cell(_ text: String) -> String {
        quoted(neutralised(text))
    }

    /// A leading "=", "+", "-", "@", tab or CR would make a spreadsheet evaluate the field. A single quote
    /// in front keeps it as text.
    private static func neutralised(_ text: String) -> String {
        // Unicode scalars, not Characters: "\r\n" is one Character, so a Character check would miss it.
        guard let first = text.unicodeScalars.first, triggers.contains(first) else { return text }
        return "'" + text
    }

    /// Wraps the field in quotes, doubling embedded quotes, when it holds a comma, quote, CR or LF.
    private static func quoted(_ text: String) -> String {
        guard text.unicodeScalars.contains(where: { quoteTriggers.contains($0) }) else { return text }
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
