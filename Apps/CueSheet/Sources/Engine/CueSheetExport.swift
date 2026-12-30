import Foundation

/// CSV export: UTF-8, RFC 4180 quoting, CRLF line endings, and spreadsheet formula guarding.
enum CueSheetCSV {
    static let header = ["Cue", "Title", "Usage", "In", "Out", "Duration", "Seconds", "Composers", "Publishers", "Library"]

    /// Leading characters that a spreadsheet would run as a formula.
    private static let formulaLeaders: Set<Character> = ["=", "+", "-", "@", "\t", "\r", "\r\n"]

    static func data(for sheet: CueSheet) -> Data {
        let rows = sheet.cues.map { fields(for: $0, in: sheet) }
        let lines = ([header] + rows).map { row in
            row.map(escape).joined(separator: ",") + "\r\n"
        }
        return Data(lines.joined().utf8)
    }

    /// The ten cell values for one cue, before CSV quoting or formula guarding.
    static func fields(for cue: Cue, in sheet: CueSheet) -> [String] {
        [
            cue.number,
            cue.title,
            cue.usage.rawValue,
            cue.start.formatted(),
            cue.end?.formatted() ?? "",
            cue.duration?.mmss ?? "",
            cue.duration.map { String($0.wholeSecondsRoundedUp) } ?? "",
            credits(sheet.composers(for: cue)),
            credits(sheet.publishers(for: cue)),
            cue.libraryText
        ]
    }

    /// File name such as "Harbor Lights 104 Cue Sheet.csv". Slashes and colons become hyphens.
    static func suggestedFileName(for sheet: CueSheet, ext: String) -> String {
        let base = [sheet.production, sheet.episode]
            .map(sanitizedNamePart)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        let stem = base.isEmpty ? String(localized: "Cue Sheet") : "\(base) \(String(localized: "Cue Sheet"))"
        return "\(stem).\(ext)"
    }

    // MARK: - Cells

    private static func credits(_ parties: [Party]) -> String {
        parties.map(creditText).joined(separator: "; ")
    }

    /// "Name (Society) 50%", or "Name 50%" when no society is set.
    private static func creditText(_ party: Party) -> String {
        let name = party.name.trimmedText
        let society = party.society.trimmedText
        let base = society.isEmpty ? name : "\(name) (\(society))"
        return "\(base) \(party.percentText)%"
    }

    private static func sanitizedNamePart(_ text: String) -> String {
        text.replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .trimmedText
    }

    static func escape(_ raw: String) -> String {
        let safe = guardAgainstFormula(raw)
        guard safe.contains(where: { $0 == "," || $0 == "\"" || $0.isNewline }) else { return safe }
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func guardAgainstFormula(_ raw: String) -> String {
        guard let first = raw.first, formulaLeaders.contains(first) else { return raw }
        return "'" + raw
    }
}
