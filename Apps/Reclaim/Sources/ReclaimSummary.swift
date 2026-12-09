import Foundation
import FoundryCore

struct ReclaimTypeTotal: Equatable {
    let name: String
    let bytes: Int64
}

/// How the per-file allocation values add up, stated honestly when they do not.
enum ReclaimAllocatedTotal: Equatable {
    case reported(Int64)
    case unknownForSomeFiles
    case exceedsSupportedRange
}

/// Everything the Reclaim summary shows about one scan, computed outside the SwiftUI body.
struct ReclaimSummary {
    let fileCount: Int
    let logicalBytes: Int64
    let knownAllocatedCount: Int
    let allocated: ReclaimAllocatedTotal
    let mayShareBlocks: Bool
    let rankedTypes: [ReclaimTypeTotal]

    init(files: [ReclaimFileMeasurement]) {
        fileCount = files.count
        logicalBytes = files.reduce(Int64(0)) { $0 + $1.logicalBytes }
        knownAllocatedCount = files.filter { $0.allocatedBytes != nil }.count
        if let total = ReclaimMeasurement.reportedAllocatedTotal(files) {
            allocated = .reported(total)
        } else if knownAllocatedCount < files.count {
            allocated = .unknownForSomeFiles
        } else {
            allocated = .exceedsSupportedRange
        }
        mayShareBlocks = files.contains { $0.mayShareFileContent == true }
        let types = Dictionary(grouping: files) { UtilityFiles.typeCategory(for: $0.scanned) }
        rankedTypes = types.map { ReclaimTypeTotal(name: $0.key, bytes: $0.value.reduce(Int64(0)) { $0 + $1.logicalBytes }) }
            .sorted { $0.bytes > $1.bytes }
    }

    var topTypes: [ReclaimTypeTotal] { Array(rankedTypes.prefix(4)) }
    var typeNames: [String] { rankedTypes.map(\.name).sorted() }
    /// Denominator for the type bars: the largest type, never zero.
    var typeBarScale: Double { Double(max(1, rankedTypes.first?.bytes ?? 1)) }
    var scopeLabel: String { "Logical bytes · \(fileCount) files in scan scope" }
    var allocatedCountLabel: String { "· \(knownAllocatedCount)/\(fileCount) files" }
}

/// The filters the user sets above the table.
struct ReclaimFilter: Equatable {
    static let allTypes = "All types"
    /// Minimum-size choices in decimal megabytes, as the picker offers them.
    static let minimumChoicesMB = [0, 10, 100, 1000]

    var query = ""
    var category = ReclaimFilter.allTypes
    var minimumMB = 0

    func apply(to files: [ReclaimFileMeasurement]) -> [ReclaimFileMeasurement] {
        ReclaimMeasurement.filtered(
            files,
            nameQuery: query,
            typeCategory: category == Self.allTypes ? nil : category,
            minimumLogicalBytes: Int64(minimumMB) * 1_000_000
        )
    }
}

extension ReclaimMeasurement {
    /// Scan a folder and rank files largest first.
    static func scanRanked(_ root: URL, maximumEntries: Int = 20_000) throws -> [ReclaimFileMeasurement] {
        try scan(root, maximumEntries: maximumEntries).sorted { $0.logicalBytes > $1.logicalBytes }
    }

    static func matchSummary(_ visible: [ReclaimFileMeasurement]) -> String {
        "\(visible.count) matches · \(visible.reduce(Int64(0)) { $0 + $1.logicalBytes }.formatted(.byteCount(style: .file))) logical bytes"
    }

    static func exportList(_ files: [ReclaimFileMeasurement], to destination: URL) throws {
        try LocalFiles.exportNew(allocationCSV(files), to: destination)
    }

    /// Reveal only a file that is still in the filtered list.
    static func canReveal(_ selected: URL?, in visible: [ReclaimFileMeasurement]) -> Bool {
        visible.contains { $0.url == selected }
    }
}
