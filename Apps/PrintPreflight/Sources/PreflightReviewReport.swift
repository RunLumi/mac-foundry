import Foundation
import FoundryDocuments

enum PreflightReviewReport {
    static func make(client: String, criteria: String, findings: [PreflightFinding],
                     made: Date = Date(), timeZone: TimeZone = .current) throws -> Data {
        let lines = [
            "Job: \(client)",
            ReportCriteria.madeLine(made, timeZone: timeZone),
            "Geometric review only — NOT print certification.",
            "Manual printer approval required.",
            summaryLine(findings),
            criteria,
            ""
        ] + findings.map(\.line)
        return try ReportPDF.make(title: "Print Preflight • Review", lines: lines)
    }

    private static func summaryLine(_ findings: [PreflightFinding]) -> String {
        let files = Set(findings.map(\.file)).count
        let warnings = findings.filter { $0.level == .warning }.count
        let reviews = findings.filter { $0.level == .review }.count
        return "Files: \(files) • Warnings: \(warnings) • To review: \(reviews)"
    }
}
