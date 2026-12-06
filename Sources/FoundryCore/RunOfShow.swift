import Foundation

public struct ShowCue: Identifiable, Sendable, Equatable {
    public let id = UUID()
    public let title: String
    public let speaker: String
    public let seconds: Int
    public init(title: String, speaker: String, seconds: Int) {
        self.title = title; self.speaker = speaker; self.seconds = seconds
    }
}
public enum ShowCSVError: Error, LocalizedError {
    case invalidRow(Int), invalidHeader, unterminatedQuote
    public var errorDescription: String? {
        switch self {
        case .invalidRow(let row): "Invalid cue on CSV row \(row). Use title,speaker,seconds (1–86400)."
        case .invalidHeader: "CSV must start with title,speaker,seconds."
        case .unterminatedQuote: "Malformed CSV quoted field."
        }
    }
}
public enum ShowCSV {
    public static func parse(_ input: String) throws -> [ShowCue] {
        var rows: [[String]] = [], row: [String] = [], field = "", quoted = false, closed = false
        let chars = Array(input.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n"))
        var i = 0
        while i < chars.count {
            let c = chars[i]
            if quoted {
                if c == "\"" {
                    if i + 1 < chars.count, chars[i + 1] == "\"" { field.append("\""); i += 1 }
                    else { quoted = false; closed = true }
                } else { field.append(c) }
            } else if c == "," || c == "\n" {
                row.append(field); field = ""; closed = false
                if c == "\n" { rows.append(row); row = [] }
            } else if c == "\"", field.isEmpty, !closed { quoted = true }
            else if closed || c == "\"" { throw ShowCSVError.invalidRow(rows.count + 1) }
            else { field.append(c) }
            i += 1
        }
        guard !quoted else { throw ShowCSVError.unterminatedQuote }
        if !row.isEmpty || !field.isEmpty || closed { row.append(field); rows.append(row) }
        guard let first = rows.first, first.map({ $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().replacingOccurrences(of: "\u{FEFF}", with: "") }) == ["title", "speaker", "seconds"] else { throw ShowCSVError.invalidHeader }
        return try rows.dropFirst().enumerated().compactMap { offset, values in
            if values.count == 1 && values[0].isEmpty { return nil }
            guard values.count == 3, !values[0].trimmingCharacters(in: .whitespaces).isEmpty,
                  let seconds = Int(values[2].trimmingCharacters(in: .whitespaces)), (1...86400).contains(seconds) else { throw ShowCSVError.invalidRow(offset + 2) }
            return ShowCue(title: values[0], speaker: values[1], seconds: seconds)
        }
    }
}
