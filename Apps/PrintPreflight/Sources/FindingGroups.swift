import FoundryDocuments
import Foundation

struct FindingGroup: Identifiable, Sendable {
    let file: String
    let findings: [PreflightFinding]
    /// Counts cover all findings for the file, including hidden info rows.
    let warnings: Int
    let reviews: Int
    var id: String { file }
}

enum FindingGroups {
    static func group(_ findings: [PreflightFinding], hideInfo: Bool) -> [FindingGroup] {
        var order: [String] = []
        var buckets: [String: [PreflightFinding]] = [:]
        for finding in findings {
            if buckets[finding.file] == nil { order.append(finding.file) }
            buckets[finding.file, default: []].append(finding)
        }
        return order.map { file in
            let all = buckets[file] ?? []
            return FindingGroup(
                file: file,
                findings: hideInfo ? all.filter { $0.level != .info } : all,
                warnings: all.filter { $0.level == .warning }.count,
                reviews: all.filter { $0.level == .review }.count)
        }
    }

    static func header(_ group: FindingGroup) -> String {
        "\(group.file) — " + String(localized: "Warnings: \(group.warnings) · To review: \(group.reviews)")
    }

    static func summary(_ findings: [PreflightFinding]) -> String {
        let warnings = findings.filter { $0.level == .warning }.count
        let reviews = findings.filter { $0.level == .review }.count
        let files = Set(findings.map(\.file)).count
        return String(localized: "Files: \(files) · Warnings: \(warnings) · To review: \(reviews)")
    }

    static func sentence(_ finding: PreflightFinding) -> String {
        let level = finding.level.word
        if let page = finding.page {
            return "\(level). \(finding.file), \(String(localized: "page \(page)")). \(finding.message)"
        }
        return "\(level). \(finding.file). \(finding.message)"
    }
}

extension PreflightFinding.Level {
    var symbol: String {
        switch self {
        case .warning: return "exclamationmark.triangle.fill"
        case .review: return "eye"
        case .info: return "info.circle"
        }
    }

    var word: String {
        switch self {
        case .warning: return String(localized: "Warning")
        case .review: return String(localized: "Review")
        case .info: return String(localized: "Info")
        }
    }
}
