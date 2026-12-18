import Foundation

/// File facts read when a file is placed on a slip. Either field is nil when the file system does not report it.
struct SlipFileInfo: Equatable, Sendable {
    var bytes: Int?
    var modified: Date?
}

/// Pure text and ordering rules for the slip captions and the order warning.
enum SlipDetails {
    static let orderWarning = String(localized: "The Original was modified after the Revised. Swap if that’s wrong.")

    /// Format, size and modification date joined by " · "; missing values are left out.
    static func caption(format: String, bytes: Int?, modified: Date?,
                        locale: Locale = .current, timeZone: TimeZone = .current) -> String {
        var parts = [format]
        if let bytes {
            let formatter = ByteCountFormatter()
            formatter.countStyle = .file
            parts.append(formatter.string(fromByteCount: Int64(bytes)))
        }
        if let modified {
            let formatter = DateFormatter()
            formatter.locale = locale
            formatter.timeZone = timeZone
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            parts.append(String(localized: "Modified \(formatter.string(from: modified))"))
        }
        return parts.joined(separator: " · ")
    }

    /// True only when both dates are known and the Original was modified after the Revised.
    static func originalIsNewer(original: Date?, revised: Date?) -> Bool {
        guard let original, let revised else { return false }
        return original > revised
    }
}
