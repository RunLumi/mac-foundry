import Foundation
import FoundryCore

/// Plain-language text for the manifest table, summary line and VoiceOver labels.
enum ManifestSummary {
    static func methodName(_ method: UInt16) -> String {
        switch method {
        case 0: return String(localized: "Stored")
        case 8: return String(localized: "Deflated")
        default: return String(localized: "Method \(method)")
        }
    }

    /// Percent saved by compression, or nil for an empty entry. An expanded entry reports 0.
    static func savingPercent(_ entry: ZIPEntry) -> Int? {
        guard entry.uncompressedBytes > 0 else { return nil }
        let ratio = Double(entry.compressedBytes) / Double(entry.uncompressedBytes)
        return max(0, Int(((1 - ratio) * 100).rounded()))
    }

    static func bytes(_ count: Int64) -> String {
        count.formatted(.byteCount(style: .file))
    }

    static func summary(_ entries: [ZIPEntry]) -> String {
        let original = bytes(entries.reduce(Int64(0)) { $0 + Int64($1.uncompressedBytes) })
        let stored = bytes(entries.reduce(Int64(0)) { $0 + Int64($1.compressedBytes) })
        if entries.count == 1 {
            return String(localized: "1 entry · \(original) original · \(stored) in archive")
        }
        return String(localized: "\(entries.count) entries · \(original) original · \(stored) in archive")
    }

    static func accessibilityLabel(_ entry: ZIPEntry) -> String {
        let method = methodName(entry.method).lowercased()
        let inArchive = bytes(Int64(entry.compressedBytes))
        let original = bytes(Int64(entry.uncompressedBytes))
        if let percent = savingPercent(entry), percent > 0 {
            return String(localized: "\(entry.name), \(method), \(inArchive) in archive, \(original) original, \(percent) percent smaller")
        }
        return String(localized: "\(entry.name), \(method), \(inArchive) in archive, \(original) original")
    }
}
