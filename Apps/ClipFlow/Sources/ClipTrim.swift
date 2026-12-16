import Foundation

/// Removes only the leading and trailing whitespace and line breaks of a clip. Text inside is never changed.
enum ClipTrim {
    /// The trimmed text, or nil when nothing would change or nothing would be left.
    static func trimmed(_ text: String) -> String? {
        let result = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard result != text, !result.isEmpty else { return nil }
        return result
    }
}
