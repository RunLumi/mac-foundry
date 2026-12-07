import Foundation
import FoundryCore

/// What a CSV column means to Billable.
public enum ColumnRole: String, Sendable, Codable, CodingKeyRepresentable, CaseIterable, Hashable, Identifiable {
    case date, client, project, description, duration, startTime, endTime, billable, rate, user
    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .date: "Date"
        case .client: "Client"
        case .project: "Project"
        case .description: "Description"
        case .duration: "Duration"
        case .startTime: "Start time"
        case .endTime: "End time"
        case .billable: "Billable"
        case .rate: "Rate"
        case .user: "User"
        }
    }

    /// Normalized header synonyms in priority order (first match wins).
    /// "Billable Rate (USD)" normalizes to "billablerate" because a trailing currency code is dropped.
    public var synonyms: [String] {
        switch self {
        case .date: ["date", "startdate", "day"]
        case .client: ["client", "customer"]
        case .project: ["project"]
        case .description: ["description", "notes", "task", "title"]
        case .duration: ["duration", "durationh", "durationdecimal", "hours", "timeh"]
        case .startTime: ["starttime"]
        case .endTime: ["endtime"]
        case .billable: ["billable"]
        case .rate: ["billablerate", "rate", "hourlyrate"]
        case .user: ["user", "member"]
        }
    }
}

/// Header-to-role assignment. Editable by the user (manual override) before import.
public struct ColumnMapping: Sendable, Equatable, Codable {
    public private(set) var columns: [ColumnRole: Int]
    /// The preset recognized from the header set, if any. Best-effort only.
    public var presetName: String?

    public init(columns: [ColumnRole: Int] = [:], presetName: String? = nil) {
        self.columns = columns
        self.presetName = presetName
    }

    public subscript(role: ColumnRole) -> Int? { columns[role] }

    /// Returns a copy with `role` pointing at `column` (or unmapped). A column holds one role.
    public func assigning(_ role: ColumnRole, to column: Int?) -> ColumnMapping {
        var copy = self
        if let column {
            for (other, index) in copy.columns where index == column && other != role {
                copy.columns[other] = nil
            }
        }
        copy.columns[role] = column
        return copy
    }

    /// What still blocks an import: a date, a client or project, and a duration or start+end times.
    public var missingRequirements: [String] {
        var missing: [String] = []
        if columns[.date] == nil { missing.append(ColumnRole.date.label) }
        if columns[.client] == nil && columns[.project] == nil { missing.append("Client or Project") }
        if columns[.duration] == nil && (columns[.startTime] == nil || columns[.endTime] == nil) {
            missing.append("Duration (or Start and End time)")
        }
        return missing
    }
}

public enum ColumnDetector {
    /// Header key used for matching: CSVTable.normalize after dropping a "(USD)"-style suffix.
    public static func key(_ header: String) -> String {
        var text = header.trimmingCharacters(in: .whitespaces)
        if let open = text.lastIndex(of: "("), text.hasSuffix(")") {
            let inner = text[text.index(after: open)..<text.index(before: text.endIndex)]
            if inner.count == 3, inner.allSatisfy({ $0.isUppercase }) { text = String(text[..<open]) }
        }
        return CSVTable.normalize(text)
    }

    /// Recognizes a preset first, then fills any remaining roles from synonyms.
    public static func detect(headers: [String]) -> ColumnMapping {
        let keys = headers.map(key)
        var mapping = ColumnMapping()
        if let preset = ImportPreset.all.first(where: { $0.matches(keys) }) {
            mapping = preset.mapping(keys)
        }
        for role in ColumnRole.allCases where mapping[role] == nil {
            let taken = Set(mapping.columns.values)
            for synonym in role.synonyms {
                if let index = keys.indices.first(where: { keys[$0] == synonym && !taken.contains($0) }) {
                    mapping = mapping.assigning(role, to: index)
                    break
                }
            }
        }
        return mapping
    }
}
