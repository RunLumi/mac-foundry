import Foundation
import FoundryCore

/// One logical-bytes total per file-extension category.
struct ReclaimTypeShare: Identifiable, Equatable, Sendable {
    let name: String
    let bytes: Int64
    var id: String { name }
}

enum ReclaimSummary {
    static func logicalTotal(_ files: [ReclaimFileMeasurement]) -> Int64 {
        files.reduce(Int64(0)) { $0 + $1.logicalBytes }
    }

    static func typeRanks(_ files: [ReclaimFileMeasurement]) -> [ReclaimTypeShare] {
        let grouped = Dictionary(grouping: files) { UtilityFiles.typeCategory(for: $0.scanned) }
        return grouped.map { name, files in
            ReclaimTypeShare(name: name, bytes: logicalTotal(files))
        }
        .sorted { left, right in
            left.bytes == right.bytes ? left.name < right.name : left.bytes > right.bytes
        }
    }

    static func barFraction(_ share: ReclaimTypeShare, in ranks: [ReclaimTypeShare]) -> Double {
        Double(share.bytes) / Double(max(1, ranks.first?.bytes ?? 1))
    }

    static func displayCategory(_ category: String) -> String {
        category == "(no extension)" ? String(localized: "No extension") : category
    }
}

/// Pure wording for filters, summary cells and VoiceOver rows.
enum ReclaimText {
    static func bytes(_ value: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: value, countStyle: .file)
    }

    static func scopeSummary(fileCount: Int) -> String {
        String(format: String(localized: "Logical bytes · %lld files in scan scope"), Int64(fileCount))
    }

    static func knownAllocation(known: Int, total: Int) -> String {
        String(format: String(localized: "%lld of %lld files report allocation"), Int64(known), Int64(total))
    }

    static func matches(count: Int, logicalBytes: Int64) -> String {
        String(format: String(localized: "%lld matches · %@ logical bytes"), Int64(count), bytes(logicalBytes))
    }

    static func typeSummary(name: String, bytes value: Int64) -> String {
        String(format: String(localized: "%@: %@ logical bytes"), name, bytes(value))
    }

    /// Short calendar date for the table, or "Unknown" when the file system did not report one.
    static func modifiedDate(_ date: Date?) -> String {
        date.map { $0.formatted(.dateTime.year().month().day()) } ?? String(localized: "Unknown")
    }

    static func folderFilter(_ name: String) -> String {
        String(format: String(localized: "Folder: %@"), name)
    }

    static func removeFolderFilter(_ name: String) -> String {
        String(format: String(localized: "Remove folder filter: %@"), name)
    }

    static func rowLabel(for file: ReclaimFileMeasurement) -> String {
        var parts = [
            String(format: String(localized: "%@, %@ logical"), file.url.lastPathComponent, bytes(file.logicalBytes))
        ]
        if let allocated = file.allocatedBytes {
            parts.append(String(format: String(localized: "%@ allocated"), bytes(allocated)))
        } else {
            parts.append(String(localized: "allocated unknown"))
        }
        if let modified = file.modified {
            parts.append(String(format: String(localized: "modified %@"), modifiedDate(modified)))
        }
        if file.isSparse == true { parts.append(String(localized: "sparse file")) }
        if file.mayShareFileContent == true { parts.append(String(localized: "may share blocks")) }
        let parent = file.url.deletingLastPathComponent().path
        if !parent.isEmpty { parts.append(String(format: String(localized: "in %@"), parent)) }
        return parts.joined(separator: ", ")
    }
}
