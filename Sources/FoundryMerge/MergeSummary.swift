import Foundation
import FoundryCore

public enum RowOutcome: Sendable, Equatable {
    case written(fileName: String)
    case combined(firstPage: Int, lastPage: Int)
    case failed(String)
    case notRun(String)

    public var status: String {
        switch self {
        case .written: "written"
        case .combined: "combined"
        case .failed: "failed"
        case .notRun: "not run"
        }
    }

    public var detail: String {
        switch self {
        case .written(let name): name
        case .combined(let first, let last): first == last ? "page \(first)" : "pages \(first)–\(last)"
        case .failed(let reason), .notRun(let reason): reason
        }
    }

    public var succeeded: Bool {
        switch self {
        case .written, .combined: true
        case .failed, .notRun: false
        }
    }
}

public struct RowResult: Sendable, Equatable, Identifiable {
    public var id: Int { row }
    /// 1-based data row.
    public let row: Int
    public let outcome: RowOutcome

    public init(row: Int, outcome: RowOutcome) {
        self.row = row
        self.outcome = outcome
    }
}

public struct MergeSummary: Sendable, Equatable {
    public let folder: URL
    public let results: [RowResult]
    /// The single combined PDF, when that mode was chosen and it was saved.
    public let combinedFile: URL?
    public let wasCancelled: Bool
    public let flattened: Bool

    public var writtenFiles: [URL] {
        if let combinedFile { return [combinedFile] }
        return results.compactMap { result in
            guard case .written(let name) = result.outcome else { return nil }
            return folder.appendingPathComponent(name)
        }
    }

    public var succeededCount: Int { results.filter(\.outcome.succeeded).count }
    public var failedCount: Int { results.filter { if case .failed = $0.outcome { true } else { false } }.count }
    public var notRunCount: Int { results.filter { if case .notRun = $0.outcome { true } else { false } }.count }

    /// e.g. "12 of 50 rows written · 1 failed · 37 not run (cancelled)".
    public var headline: String {
        var parts = ["\(succeededCount) of \(counted(results.count, "row")) \(combinedFile == nil ? "written" : "in the combined PDF")"]
        if failedCount > 0 { parts.append("\(failedCount) failed") }
        if notRunCount > 0 { parts.append("\(notRunCount) not run" + (wasCancelled ? " (cancelled)" : "")) }
        return parts.joined(separator: " · ")
    }

    /// A CSV log of every row. It holds file names and reasons, never field values.
    public func logCSV() -> String {
        let rows = results.map { [String($0.row), $0.outcome.status, $0.outcome.detail] }
        var trailer: [[String]] = []
        if let combinedFile { trailer.append(["", "output", combinedFile.lastPathComponent]) }
        return CSVTable.encode(headers: ["Row", "Status", "Detail"], rows: rows + trailer)
    }
}
