import Foundation
import FoundryCore

public enum OutputMode: String, Sendable, CaseIterable {
    case separateFiles
    /// Always flattened: same-named fields on different pages would share one value in any viewer.
    case combinedPDF
}

public struct MergeSettings: Sendable, Equatable {
    public var flatten: Bool
    public var output: OutputMode
    public var namePattern: String
    public var combinedFileName: String

    public init(flatten: Bool = false, output: OutputMode = .separateFiles,
                namePattern: String = "Row {row}", combinedFileName: String = "Merged forms") {
        self.flatten = flatten
        self.output = output
        self.namePattern = namePattern
        self.combinedFileName = combinedFileName
    }

    public var flattensOutput: Bool { flatten || output == .combinedPDF }
}

/// Values for one row, plus anything that stopped a value being used.
public struct RowResolution: Sendable, Equatable {
    public let row: Int
    public let values: [String: FieldValue]
    public let issues: [MergeIssue]
}

/// Everything needed to validate, preview and run a merge. Rows are 1-based data rows.
public struct MergePlan: Sendable {
    public static let maxRows = 5_000
    public static let maxCombinedPages = 10_000

    public let template: FormTemplate
    public let table: CSVTable
    public let mapping: FieldMapping
    public let excludedRows: Set<Int>
    public let settings: MergeSettings

    public init(template: FormTemplate, table: CSVTable, mapping: FieldMapping,
                excludedRows: Set<Int> = [], settings: MergeSettings = MergeSettings()) {
        self.template = template
        self.table = table
        self.mapping = mapping
        self.excludedRows = excludedRows
        self.settings = settings
    }

    public var includedRows: [Int] {
        guard !table.rows.isEmpty else { return [] }
        return (1...table.rows.count).filter { !excludedRows.contains($0) }
    }

    /// Mapped fields that will be filled, with their column index. Missing columns and
    /// non-fillable fields are left out here and reported by `validate()`.
    var fillTargets: [(field: FormField, column: Int)] {
        template.fields.compactMap { field in
            guard field.isFillable, let header = mapping.column(for: field.name),
                  let column = table.headers.firstIndex(of: header) else { return nil }
            return (field, column)
        }
    }

    /// Converts one row's mapped values. Values with problems are left out and reported.
    public func resolve(row: Int) -> RowResolution {
        guard table.rows.indices.contains(row - 1) else {
            return RowResolution(row: row, values: [:], issues: [MergeIssue(.error, row: row, message: "Row \(row) does not exist.")])
        }
        let record = table.rows[row - 1]
        var values: [String: FieldValue] = [:]
        var issues: [MergeIssue] = []
        for (field, column) in fillTargets {
            switch ValueResolver.resolve(record[column], for: field) {
            case .success(let value): values[field.name] = value
            case .failure(let problem):
                issues.append(MergeIssue(.error, row: row, field: field.name, message: problem.message))
            }
        }
        return RowResolution(row: row, values: values, issues: issues)
    }

    /// Unique base names (no extension) for every included row, in row order.
    public func fileNames() -> [Int: String] {
        let rows = includedRows
        let bases = rows.map(rawFileName)
        return Dictionary(uniqueKeysWithValues: zip(rows, FileNaming.uniqued(bases)))
    }

    /// The first `count` output names, for a live preview of the naming pattern.
    public func previewFileNames(_ count: Int) -> [String] {
        let names = fileNames()
        return includedRows.prefix(count).compactMap { names[$0].map { $0 + ".pdf" } }
    }

    func rawFileName(_ row: Int) -> String {
        guard table.rows.indices.contains(row - 1) else { return "Row \(row)" }
        let rendered = NamePattern(settings.namePattern).render(row: row, values: table.rows[row - 1], headers: table.headers)
        let safe = FileNaming.sanitize(rendered)
        return safe.isEmpty ? "Row \(row)" : safe
    }
}
