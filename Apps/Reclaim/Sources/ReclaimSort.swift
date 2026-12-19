import Foundation

/// Columns the file table can sort by.
enum ReclaimSortKey: Sendable, Hashable, CaseIterable {
    case name, logical, allocated, location, modified
}

/// Pure comparator for the file table. Unknown allocation or modification dates always sort last.
enum ReclaimSort {
    static func sorted(_ files: [ReclaimFileMeasurement], by key: ReclaimSortKey, ascending: Bool) -> [ReclaimFileMeasurement] {
        files.sorted { compare($0, $1, by: key, ascending: ascending) == .orderedAscending }
    }

    /// Full ordering: the requested column, then the full path ascending. Equal paths compare as same.
    static func compare(_ lhs: ReclaimFileMeasurement, _ rhs: ReclaimFileMeasurement, by key: ReclaimSortKey, ascending: Bool) -> ComparisonResult {
        let primary: ComparisonResult?
        switch key {
        case .name:
            let order = lhs.url.lastPathComponent.localizedStandardCompare(rhs.url.lastPathComponent)
            primary = ascending ? order : reversed(order)
        case .location:
            let order = lhs.url.deletingLastPathComponent().path.localizedStandardCompare(rhs.url.deletingLastPathComponent().path)
            primary = ascending ? order : reversed(order)
        case .logical:
            primary = ordered(lhs.logicalBytes, rhs.logicalBytes, ascending: ascending)
        case .allocated:
            primary = ordered(lhs.allocatedBytes, rhs.allocatedBytes, ascending: ascending)
        case .modified:
            primary = ordered(lhs.modified, rhs.modified, ascending: ascending)
        }
        if let primary, primary != .orderedSame { return primary }
        return pathOrder(lhs, rhs)
    }

    private static func ordered<T: Comparable>(_ lhs: T, _ rhs: T, ascending: Bool) -> ComparisonResult {
        let order: ComparisonResult = lhs < rhs ? .orderedAscending : (lhs == rhs ? .orderedSame : .orderedDescending)
        return ascending ? order : reversed(order)
    }

    /// Unknown values sort after known values in both directions.
    private static func ordered<T: Comparable>(_ lhs: T?, _ rhs: T?, ascending: Bool) -> ComparisonResult? {
        switch (lhs, rhs) {
        case (nil, nil): return nil
        case (nil, _): return .orderedDescending
        case (_, nil): return .orderedAscending
        case let (left?, right?): return ordered(left, right, ascending: ascending)
        }
    }

    private static func pathOrder(_ lhs: ReclaimFileMeasurement, _ rhs: ReclaimFileMeasurement) -> ComparisonResult {
        lhs.url.path == rhs.url.path ? .orderedSame : (lhs.url.path < rhs.url.path ? .orderedAscending : .orderedDescending)
    }

    private static func reversed(_ order: ComparisonResult) -> ComparisonResult {
        switch order {
        case .orderedAscending: .orderedDescending
        case .orderedDescending: .orderedAscending
        case .orderedSame: .orderedSame
        }
    }
}

/// SwiftUI `Table` sort comparator for one column. The table stores these in its sort order binding.
struct ReclaimSortComparator: SortComparator, Hashable, Sendable {
    typealias Compared = ReclaimFileMeasurement

    let key: ReclaimSortKey
    var order: SortOrder

    func compare(_ lhs: ReclaimFileMeasurement, _ rhs: ReclaimFileMeasurement) -> ComparisonResult {
        ReclaimSort.compare(lhs, rhs, by: key, ascending: order == .forward)
    }
}
