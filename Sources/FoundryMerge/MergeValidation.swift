import Foundation
import FoundryCore

public struct MergeIssue: Sendable, Equatable, Hashable, Identifiable {
    public enum Severity: String, Sendable { case error, warning }

    public let severity: Severity
    /// 1-based data row, or nil for a mapping or settings problem.
    public let row: Int?
    public let field: String?
    public let message: String

    public init(_ severity: Severity, row: Int? = nil, field: String? = nil, message: String) {
        self.severity = severity
        self.row = row
        self.field = field
        self.message = message
    }

    public var id: String { "\(row ?? 0)|\(field ?? "")|\(message)" }
}

/// The report produced before any file is written.
public struct ValidationReport: Sendable, Equatable {
    public let planIssues: [MergeIssue]
    /// Problems per included 1-based row; rows without problems are absent.
    public let rowIssues: [Int: [MergeIssue]]
    public let unmappedFields: [String]
    public let unusedColumns: [String]
    public let includedRows: [Int]

    public var rowsWithErrors: [Int] {
        rowIssues.filter { $0.value.contains { $0.severity == .error } }.keys.sorted()
    }
    public var planErrors: [MergeIssue] { planIssues.filter { $0.severity == .error } }
    public var errorCount: Int { planErrors.count + rowIssues.values.joined().filter { $0.severity == .error }.count }
    public var canMerge: Bool { planErrors.isEmpty && rowsWithErrors.isEmpty && !includedRows.isEmpty }
}

extension MergePlan {
    public func validate() -> ValidationReport {
        let included = includedRows
        var rowIssues: [Int: [MergeIssue]] = [:]
        if included.count <= Self.maxRows {
            for row in included {
                let issues = resolve(row: row).issues
                if !issues.isEmpty { rowIssues[row] = issues }
            }
        }
        let used = Set(mapping.assignments.values).union(NamePattern(settings.namePattern).columns(in: table.headers))
        return ValidationReport(
            planIssues: tableIssues(included) + mappingIssues() + editableIssues() + settingsIssues(included),
            rowIssues: rowIssues,
            unmappedFields: template.fillableFields.map(\.name).filter { mapping.column(for: $0) == nil },
            unusedColumns: table.headers.filter { !$0.isEmpty && !used.contains($0) },
            includedRows: included)
    }

    func tableIssues(_ included: [Int]) -> [MergeIssue] {
        if table.rows.isEmpty { return [MergeIssue(.error, message: "The CSV has a header row but no data rows.")] }
        if table.rows.count > Self.maxRows {
            return [MergeIssue(.error, message: "The CSV has \(table.rows.count) rows; the limit is \(Self.maxRows). Split it into smaller files.")]
        }
        if included.isEmpty { return [MergeIssue(.error, message: "Every row is excluded.")] }
        return []
    }

    func mappingIssues() -> [MergeIssue] {
        var issues: [MergeIssue] = []
        if mapping.assignments.isEmpty {
            issues.append(MergeIssue(.error, message: "No fields are mapped to columns yet."))
        }
        for (name, header) in mapping.assignments.sorted(by: { $0.key < $1.key }) {
            guard let field = template.field(named: name) else {
                issues.append(MergeIssue(.warning, field: name, message: "“\(name)” is not a field in this template and will be ignored."))
                continue
            }
            if !table.headers.contains(header) {
                issues.append(MergeIssue(.error, field: name, message: "Column “\(header)” is not in this CSV."))
            } else if !field.isFillable {
                let reason = field.isReadOnly ? "is read-only" : "is a \(field.kind.label.lowercased()) field"
                issues.append(MergeIssue(.warning, field: name, message: "“\(name)” \(reason) and will not be filled."))
            }
        }
        return issues
    }

    /// PDFKit cannot keep some button states in editable output (see `FormField.keepsStateWhenEditable`).
    func editableIssues() -> [MergeIssue] {
        guard !settings.flattensOutput else { return [] }
        return fillTargets.map(\.field).filter { !$0.keepsStateWhenEditable }.map { field in
            MergeIssue(.error, field: field.name, message: "Editable output cannot keep the selection in “\(field.name)” (\(field.kind.label.lowercased())): Preview shows it empty after saving. Choose Flatten, or unmap this field.")
        }
    }

    func settingsIssues(_ included: [Int]) -> [MergeIssue] {
        var issues: [MergeIssue] = []
        switch settings.output {
        case .separateFiles:
            for token in NamePattern(settings.namePattern).unknownColumns(in: table.headers) {
                issues.append(MergeIssue(.error, message: "The file name uses {\(token)}, which is not a CSV column."))
            }
        case .combinedPDF:
            if FileNaming.sanitize(settings.combinedFileName).isEmpty {
                issues.append(MergeIssue(.error, message: "Enter a name for the combined PDF."))
            }
            let pages = included.count * template.pageCount
            if pages > Self.maxCombinedPages {
                issues.append(MergeIssue(.error, message: "A combined PDF would have \(pages) pages; the limit is \(Self.maxCombinedPages). Use separate files."))
            }
        }
        if template.scripts.any {
            issues.append(MergeIssue(.warning, message: "This form has calculation or formatting scripts. Form Merge does not run them, so totals and formatted values are not recalculated."))
        }
        return issues
    }
}
