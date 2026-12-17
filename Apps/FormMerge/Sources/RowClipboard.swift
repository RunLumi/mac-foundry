import Foundation
import FoundryMerge

/// Plain-text copy of one proof row, for pasting to whoever owns the spreadsheet.
enum RowClipboard {
    /// One line for the row number, one `Header: value` line per header, then any problems.
    /// Short rows read as empty values; extra values beyond the headers are ignored.
    nonisolated static func text(row: Int, headers: [String], values: [String], issues: [MergeIssue]) -> String {
        var lines = [String(localized: "Row \(row)")]
        for (index, header) in headers.enumerated() {
            let value = index < values.count ? values[index] : ""
            lines.append("\(header): \(value)")
        }
        if !issues.isEmpty {
            lines.append("")
            lines.append(String(localized: "Problems:"))
            for issue in issues {
                if let field = issue.field, !field.isEmpty {
                    lines.append("- \(field): \(issue.message)")
                } else {
                    lines.append("- \(issue.message)")
                }
            }
        }
        return lines.joined(separator: "\n")
    }
}
