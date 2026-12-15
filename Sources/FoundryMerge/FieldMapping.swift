import Foundation
import FoundryCore

/// Which CSV column fills which form field. Value type: every change returns a new mapping.
public struct FieldMapping: Sendable, Equatable {
    /// Field name → CSV header.
    public let assignments: [String: String]
    /// Fields whose current assignment came from automatic name matching.
    public let automatic: Set<String>

    public init(assignments: [String: String] = [:], automatic: Set<String> = []) {
        self.assignments = assignments
        self.automatic = automatic.filter { assignments[$0] != nil }
    }

    /// Matches each fillable field to the first header with the same normalised name
    /// (CSVTable.normalize), also trying the last component of hierarchical names such as
    /// `form1[0].Page1[0].FirstName[0]`.
    public static func automatic(fields: [FormField], headers: [String]) -> FieldMapping {
        var assignments: [String: String] = [:]
        for field in fields where field.isFillable {
            let keys = [CSVTable.normalize(field.name), CSVTable.normalize(shortName(field.name))]
            guard let header = headers.first(where: { header in
                let key = CSVTable.normalize(header)
                return !key.isEmpty && keys.contains(key)
            }) else { continue }
            assignments[field.name] = header
        }
        return FieldMapping(assignments: assignments, automatic: Set(assignments.keys))
    }

    /// Returns a mapping with `field` assigned to `column`, or unmapped when `column` is nil.
    /// A manual choice is never marked automatic.
    public func assigning(_ column: String?, to field: String) -> FieldMapping {
        var next = assignments
        next[field] = column
        return FieldMapping(assignments: next, automatic: automatic.subtracting([field]))
    }

    public func column(for field: String) -> String? { assignments[field] }
    public func isAutomatic(_ field: String) -> Bool { automatic.contains(field) }

    /// `form1[0].Page1[0].FirstName[0]` → `FirstName`.
    static func shortName(_ name: String) -> String {
        let last = name.split(separator: ".").last.map(String.init) ?? name
        return last.replacingOccurrences(of: #"\[\d+\]$"#, with: "", options: .regularExpression)
    }
}

/// A CSV value converted for one field.
public enum FieldValue: Sendable, Equatable {
    case text(String)
    case checkbox(Bool)
    /// The selected radio on-state, or nil for none.
    case radio(String?)
    /// The selected option, or nil for none.
    case choice(String?)
}

enum ValueResolver {
    static let checked: Set<String> = ["yes", "true", "1", "x", "on"]
    static let unchecked: Set<String> = ["no", "false", "0", "off", ""]

    /// Converts a raw CSV value, or returns a plain-language problem.
    static func resolve(_ raw: String, for field: FormField) -> Result<FieldValue, ValueProblem> {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        switch field.kind {
        case .text:
            if let limit = field.maxLength, raw.count > limit {
                return .failure(ValueProblem("Text is \(raw.count) characters; this field holds at most \(limit). PDFKit would cut it off."))
            }
            return .success(.text(raw))
        case .checkbox:
            let key = trimmed.lowercased()
            if checked.contains(key) || key == field.onState?.lowercased() { return .success(.checkbox(true)) }
            if unchecked.contains(key) { return .success(.checkbox(false)) }
            return .failure(ValueProblem("“\(trimmed)” is not a checkbox value. Use yes/no, true/false, 1/0, x, on/off, or leave it blank."))
        case .radio:
            return option(trimmed, in: field).map(FieldValue.radio)
        case .choice:
            return option(trimmed, in: field).map(FieldValue.choice)
        default:
            return .failure(ValueProblem("\(field.kind.label) fields are not filled."))
        }
    }

    /// Blank selects nothing; otherwise the value must match an option, ignoring case.
    static func option(_ value: String, in field: FormField) -> Result<String?, ValueProblem> {
        guard !value.isEmpty else { return .success(nil) }
        if let match = field.options.first(where: { $0.compare(value, options: .caseInsensitive) == .orderedSame }) {
            return .success(match)
        }
        let list = field.options.prefix(8).map { "“\($0)”" }.joined(separator: ", ")
        return .failure(ValueProblem("“\(value)” is not one of the options: \(list)\(field.options.count > 8 ? ", …" : "")."))
    }
}

struct ValueProblem: Error, Equatable {
    let message: String
    init(_ message: String) { self.message = message }
}
