import Foundation

/// One-line scan summaries. Each part has its own localized key so translators can vary plurals.
enum ScanSummary {
    /// "12 examined · 1 skipped · 1 candidate pair" plus " · more matches omitted" when truncated.
    static func similar(examined: Int, skipped: Int, pairs: Int, truncated: Bool) -> String {
        let pairsPart = pairs == 1
            ? String(localized: "\(pairs) candidate pair")
            : String(localized: "\(pairs) candidate pairs")
        var parts = [
            String(localized: "\(examined) examined"),
            String(localized: "\(skipped) skipped"),
            pairsPart,
        ]
        if truncated {
            parts.append(String(localized: "more matches omitted"))
        }
        return parts.joined(separator: " · ")
    }

    /// "3 match groups · 12.4 MB estimated redundant" (bytes via ByteCountFormatter .file style)
    static func exact(groups: Int, redundantBytes: Int64) -> String {
        let groupsPart = groups == 1
            ? String(localized: "\(groups) match group")
            : String(localized: "\(groups) match groups")
        let bytesText = ByteCountFormatter.string(fromByteCount: redundantBytes, countStyle: .file)
        return [
            groupsPart,
            String(localized: "\(bytesText) estimated redundant"),
        ].joined(separator: " · ")
    }
}
