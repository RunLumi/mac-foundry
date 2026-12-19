import FoundryCore
import Foundation

/// How the source file was written. Decides which parser ran.
enum MarkerFormat: Sendable {
    case table
    case proToolsText
}

/// One marker as read from the file. `end` is nil for point markers.
struct ImportedMarker: Sendable, Equatable {
    var name: String
    var start: Timecode
    var end: Timecode?
}

struct MarkerImportResult: Sendable {
    var markers: [ImportedMarker]
    var format: MarkerFormat
    /// 1-based source line numbers of rows that could not be read. A table's header is line 1.
    var skippedLines: [Int]
}

enum MarkerImportError: Error, Equatable, LocalizedError {
    case empty
    case unrecognized
    case noMarkers
    case tooLarge

    var errorDescription: String? {
        switch self {
        case .empty:
            String(localized: "This file is empty.")
        case .unrecognized:
            String(localized: "This file has no marker rows CueSheet can read. Export markers as CSV (Name, Start, End) or a Pro Tools session text file.")
        case .noMarkers:
            String(localized: "No markers with a name and a start time were found in this file.")
        case .tooLarge:
            String(localized: "This file is too large. CueSheet imports up to 5 MB and 5,000 markers at a time.")
        }
    }
}

enum MarkerImporter {
    static let maxBytes = 5_000_000
    static let maxMarkers = 5_000

    private static let proToolsSectionTitle = "MARKERSLISTING"

    static func importMarkers(text: String, rate: FrameRate) throws -> MarkerImportResult {
        guard text.utf8.count <= maxBytes else { throw MarkerImportError.tooLarge }
        guard !text.trimmedText.isEmpty else { throw MarkerImportError.empty }
        let lines = text.split(omittingEmptySubsequences: false) { $0.isNewline }
        let result: MarkerImportResult
        if let section = lines.firstIndex(where: isProToolsSection) {
            result = try parseProTools(lines: lines, section: section, rate: rate)
        } else {
            result = try parseTable(text: text, rate: rate)
        }
        guard !result.markers.isEmpty else { throw MarkerImportError.noMarkers }
        guard result.markers.count <= maxMarkers else { throw MarkerImportError.tooLarge }
        return result
    }

    /// Turns markers into cues: sorted by start, blank names dropped, and open ends closed by the next start.
    static func cues(from result: MarkerImportResult) -> [Cue] {
        let ordered = result.markers.enumerated()
            .sorted { lhs, rhs in
                lhs.element.start == rhs.element.start
                    ? lhs.offset < rhs.offset
                    : lhs.element.start < rhs.element.start
            }
            .map(\.element)
            .filter { !$0.name.trimmedText.isEmpty }
        return ordered.enumerated().map { index, marker in
            let next: Timecode? = index + 1 < ordered.count ? ordered[index + 1].start : nil
            let split = splitName(marker.name)
            return Cue(number: split.number, title: split.title, start: marker.start, end: marker.end ?? next)
        }
    }

    /// Splits "1M1 Cold Open" or "2M03A - Chase" into a cue number and a title.
    static func splitName(_ name: String) -> (number: String, title: String) {
        let trimmed = name.trimmedText
        guard let match = trimmed.firstMatch(of: /^\s*(\d{1,3}M\d{1,3}[A-Za-z]?)\s*[-–:]?\s*(.*)$/) else {
            return ("", trimmed)
        }
        return (String(match.1), String(match.2).trimmedText)
    }

    // MARK: - Pro Tools "Export Session Info as Text"

    private static func isProToolsSection(_ line: Substring) -> Bool {
        line.filter { !$0.isWhitespace }.uppercased() == proToolsSectionTitle
    }

    private static func parseProTools(lines: [Substring], section: Int, rate: FrameRate) throws -> MarkerImportResult {
        var index = section + 1
        while index < lines.count, isBlank(lines[index]) { index += 1 }
        guard index < lines.count else { throw MarkerImportError.unrecognized }
        let header = cells(lines[index])
        guard let location = columnIndex(header, "LOCATION"), let name = columnIndex(header, "NAME") else {
            throw MarkerImportError.unrecognized
        }
        var markers: [ImportedMarker] = []
        var skipped: [Int] = []
        index += 1
        // Rows run until a blank line or the next section, which has no tab-separated cells.
        while index < lines.count, lines[index].contains("\t") {
            let row = cells(lines[index])
            if let marker = protoolsMarker(row, location: location, name: name, rate: rate) {
                markers.append(marker)
            } else {
                skipped.append(index + 1)
            }
            index += 1
        }
        return MarkerImportResult(markers: markers, format: .proToolsText, skippedLines: skipped)
    }

    /// A Pro Tools row counts when LOCATION is a timecode (UNITS "Samples" rows are read the same way).
    /// Pro Tools markers are points, so `end` is nil.
    private static func protoolsMarker(_ row: [String], location: Int, name: Int, rate: FrameRate) -> ImportedMarker? {
        let title = cell(row, name)
        guard !title.isEmpty, let start = Timecode.parse(cell(row, location), rate: rate) else { return nil }
        return ImportedMarker(name: title, start: start, end: nil)
    }

    private static func isBlank(_ line: Substring) -> Bool {
        line.allSatisfy { $0.isWhitespace }
    }

    private static func cells(_ line: Substring) -> [String] {
        line.split(separator: "\t", omittingEmptySubsequences: false).map { String($0).trimmedText }
    }

    private static func cell(_ row: [String], _ index: Int) -> String {
        index < row.count ? row[index] : ""
    }

    private static func columnIndex(_ header: [String], _ name: String) -> Int? {
        header.firstIndex { $0.uppercased() == name }
    }

    // MARK: - Delimited tables (Reaper, Premiere, spreadsheets)

    private struct TableColumns: Sendable {
        let name: Int
        let start: Int
        let end: Int?
        let length: Int?
    }

    private static func parseTable(text: String, rate: FrameRate) throws -> MarkerImportResult {
        let table = try readTable(text)
        guard let columns = tableColumns(table) else { throw MarkerImportError.unrecognized }
        var markers: [ImportedMarker] = []
        var skipped: [Int] = []
        for (offset, row) in table.rows.enumerated() {
            // Header is line 1, so the first data record is line 2.
            if let marker = tableMarker(row, columns: columns, rate: rate) {
                markers.append(marker)
            } else {
                skipped.append(offset + 2)
            }
        }
        return MarkerImportResult(markers: markers, format: .table, skippedLines: skipped)
    }

    private static func readTable(_ text: String) throws -> CSVTable {
        do {
            return try CSVTable.parse(text)
        } catch CSVError.empty {
            throw MarkerImportError.empty
        } catch CSVError.tooManyRows, CSVError.tooManyColumns {
            throw MarkerImportError.tooLarge
        } catch {
            throw MarkerImportError.unrecognized
        }
    }

    private static func tableColumns(_ table: CSVTable) -> TableColumns? {
        guard let name = firstColumn(in: table, among: ["name", "title", "cue", "marker"]),
              let start = firstColumn(in: table, among: ["start", "in", "location", "position", "timecode"]) else {
            return nil
        }
        return TableColumns(
            name: name,
            start: start,
            end: firstColumn(in: table, among: ["end", "out"]),
            length: firstColumn(in: table, among: ["length", "duration"])
        )
    }

    private static func firstColumn(in table: CSVTable, among names: [String]) -> Int? {
        for name in names {
            if let index = table.column(name) { return index }
        }
        return nil
    }

    private static func tableMarker(_ row: [String], columns: TableColumns, rate: FrameRate) -> ImportedMarker? {
        let name = row[columns.name].trimmedText
        guard !name.isEmpty, let start = Timecode.parseFlexible(row[columns.start], rate: rate) else { return nil }
        return ImportedMarker(name: name, start: start, end: endTime(row, start: start, columns: columns, rate: rate))
    }

    /// The End column wins. Without a readable End, start plus Length gives the end.
    private static func endTime(_ row: [String], start: Timecode, columns: TableColumns, rate: FrameRate) -> Timecode? {
        if let index = columns.end, let end = Timecode.parseFlexible(row[index], rate: rate) {
            return end
        }
        guard let index = columns.length, let length = Timecode.parseFlexible(row[index], rate: rate) else {
            return nil
        }
        return Timecode(frames: start.frames + length.frames, rate: rate)
    }
}
