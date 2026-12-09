import Foundation

public struct TimedWord: Sendable, Equatable {
    public let text: String
    public let start: Double
    public let duration: Double
    public init(text: String, start: Double, duration: Double) {
        self.text = text; self.start = start; self.duration = duration
    }
}
public enum TranscriptTiming {
    /// Provisional subtitle cues from recognizer word timing; never invent missing times.
    public static func srt(_ words: [TimedWord]) throws -> String {
        guard !words.isEmpty, words.count <= 50_000 else { throw UtilityError.invalid("No usable word timestamps.") }
        var previous = -1.0
        var group: [TimedWord] = []
        var blocks: [String] = []
        func stamp(_ time: Double) -> String {
            let ms = Int((time * 1000).rounded())
            return String(format: "%02d:%02d:%02d,%03d", ms / 3_600_000, ms / 60_000 % 60, ms / 1000 % 60, ms % 1000)
        }
        func flush() {
            guard let first = group.first, let last = group.last else { return }
            let end = max(first.start + 0.001, last.start + last.duration)
            let text = group.map(\.text).joined(separator: " ").replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: "\n", with: " ")
            blocks.append("\(blocks.count + 1)\n\(stamp(first.start)) --> \(stamp(end))\n\(text)")
            group.removeAll(keepingCapacity: true)
        }
        for word in words {
            try Task.checkCancellation()
            guard !word.text.isEmpty, word.text.utf16.count <= 4096, word.start.isFinite, word.duration.isFinite,
                  word.start >= previous, word.start >= 0, word.duration >= 0, word.start + word.duration <= 86_400 else {
                throw UtilityError.invalid("Invalid recognition timestamps.")
            }
            if let first = group.first, let last = group.last,
               group.count >= 8 || word.start + word.duration - first.start > 5 || word.start - last.start - last.duration > 1.2 { flush() }
            group.append(word); previous = word.start
        }
        flush()
        return blocks.joined(separator: "\n\n") + "\n"
    }
}
