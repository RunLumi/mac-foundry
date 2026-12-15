import Foundation
import FoundryDocuments

enum PreflightReviewReport {
    static func make(client: String, criteria: String, findings: [PreflightFinding]) throws -> Data {
        let lines = [
            "Job: \(client)",
            "Geometric review only — NOT print certification.",
            "Manual printer approval required.",
            criteria,
            ""
        ] + findings.map(\.line)
        return try ReportPDF.make(title: "Print Preflight • Review", lines: lines)
    }
}
