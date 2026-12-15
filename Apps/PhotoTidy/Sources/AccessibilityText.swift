import Foundation

/// Full VoiceOver sentences for rows and thumbnails. Pure, so the wording is testable.
enum AccessibilityText {
    static func group(fileCount: Int, redundantBytes: Int64) -> String {
        let bytesText = ByteCountFormatter.string(fromByteCount: redundantBytes, countStyle: .file)
        return String(localized: "\(fileCount) matching files, \(bytesText) redundant")
    }

    static func pair(first: String, second: String, distance: Int) -> String {
        let band = Closeness.band(forDistance: distance).label.localizedLowercase
        return String(localized: "\(first) and \(second), \(band), fingerprint distance \(distance)")
    }

    static func thumbnail(name: String, size: PixelSize?) -> String {
        guard let size else { return name }
        // Plain digits: VoiceOver reads pixel counts without locale grouping separators.
        let width = String(size.width)
        let height = String(size.height)
        return String(localized: "\(name), \(width) by \(height) pixels")
    }
}
