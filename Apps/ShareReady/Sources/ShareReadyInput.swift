import Foundation
import UniformTypeIdentifiers

/// Pure input rules for the ShareReady stations. No UI and no file-system access.
enum ShareReadyInput {
    /// Accepts exactly one local file whose name suggests a still image. Folders, web URLs,
    /// several files and non-image names are refused.
    static func droppedImage(from urls: [URL]) -> URL? {
        guard urls.count == 1, let url = urls.first else { return nil }
        guard url.isFileURL, !url.hasDirectoryPath else { return nil }
        guard let type = UTType(filenameExtension: url.pathExtension), type.conforms(to: .image) else { return nil }
        return url
    }
}

/// Names for saved outputs: `<stem>-shareready.<ext>`, never equal to the source file name.
enum ShareReadyNaming {
    static let fallbackStem = "ShareReady"
    static let maximumStemLength = 120
    private static let suffix = "-shareready"

    static func outputName(for source: URL?, ext: String) -> String {
        let fileExtension = ext.lowercased()
        let stem = baseStem(for: source)
        guard !stem.isEmpty else { return "\(fallbackStem).\(fileExtension)" }
        let candidate = "\(stem)\(suffix).\(fileExtension)"
        guard let sourceName = source?.lastPathComponent,
              candidate.lowercased() == sourceName.lowercased() else { return candidate }
        return "\(stem)\(suffix)-2.\(fileExtension)"
    }

    /// Removes a trailing `-shareready` from the source stem so re-saving a ShareReady output does not
    /// stack suffixes, then trims and caps the stem.
    private static func baseStem(for source: URL?) -> String {
        guard let source else { return "" }
        var stem = trimmed(source.deletingPathExtension().lastPathComponent)
        if stem.lowercased().hasSuffix(suffix) {
            stem = trimmed(String(stem.dropLast(suffix.count)))
        }
        return trimmed(String(stem.prefix(maximumStemLength)))
    }

    private static func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Custom byte limits typed by the user, in decimal units (KB = 1,000 bytes, MB = 1,000,000 bytes).
enum ShareReadyBudget {
    enum Unit: String, CaseIterable, Sendable {
        case kilobytes, megabytes
    }

    static let minimum = 20_000
    static let maximum = 100_000_000

    /// Returns nil for non-finite or non-positive values and for limits outside `minimum...maximum`.
    static func bytes(value: Double, unit: Unit) -> Int? {
        guard value.isFinite, value > 0 else { return nil }
        let multiplier: Double = unit == .kilobytes ? 1_000 : 1_000_000
        // Snap to a thousandth of a byte first so decimal inputs such as 2.3 MB do not floor to one byte short.
        let product = (value * multiplier * 1_000).rounded() / 1_000
        guard product.isFinite, product >= Double(minimum), product <= Double(maximum) else { return nil }
        return Int(product.rounded(.down))
    }
}
