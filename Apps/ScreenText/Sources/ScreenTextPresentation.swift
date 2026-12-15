import Foundation

/// Counts shown under the editable OCR result.
struct OCRTextStats: Equatable, Sendable {
    let characters: Int
    let words: Int
    let lines: Int

    static func make(_ text: String) -> OCRTextStats {
        let words = text.split(whereSeparator: { $0.isWhitespace }).count
        let lines = text.isEmpty ? 0 : text.split(separator: "\n", omittingEmptySubsequences: false).count
        return OCRTextStats(characters: text.count, words: words, lines: lines)
    }
}

enum ScreenTextText {
    static func statsSummary(_ stats: OCRTextStats) -> String {
        String(
            format: String(localized: "%lld characters · %lld words · %lld lines"),
            Int64(stats.characters), Int64(stats.words), Int64(stats.lines))
    }

    static func copySuccess() -> String { String(localized: "Copied recognized text.") }
    static func copyFailure() -> String { String(localized: "Copy failed; recognized text remains available here.") }
    static var clipboardError: String {
        String(localized: "No stable PNG or TIFF image under 64 MiB in clipboard.")
    }
}
