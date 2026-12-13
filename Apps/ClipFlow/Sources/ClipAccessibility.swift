import Foundation

/// Pure text builders for VoiceOver labels and the capture toggle title. No UI and no state.
enum ClipAccessibility {
    static let spokenCharacterLimit = 80

    /// One sentence per row: optional pin, the clip text (shortened), then how often and when it was copied.
    static func rowLabel(for clip: Clip) -> String {
        let pinned = clip.pinned ? String(localized: "Pinned.") + " " : ""
        let time = clip.date.formatted(date: .omitted, time: .shortened)
        let copies = clip.copyCount > 1
            ? ClipCount.copiedTimesLastAt(clip.copyCount, time: time)
            : String(localized: "Copied at \(time).")
        return pinned + spokenText(clip.text) + ". " + copies
    }

    /// Newlines become spaces; text longer than the limit is cut at whole characters and marked with an ellipsis.
    static func spokenText(_ text: String) -> String {
        let flattened = String(text.map { $0.isNewline ? Character(" ") : $0 })
        guard flattened.count > spokenCharacterLimit else { return flattened }
        return String(flattened.prefix(spokenCharacterLimit)) + "…"
    }

    static func captureLabel(isCapturing: Bool, remainingMinutes: Int?) -> String {
        guard isCapturing else { return String(localized: "Capture off") }
        guard let minutes = remainingMinutes else { return String(localized: "Capturing") }
        return String(localized: "Capturing, \(ClipCount.minutesLeft(minutes))")
    }

    /// Visible title of the capture switch. Shows the time left only while capture runs.
    static func captureTitle(isCapturing: Bool, remainingMinutes: Int?) -> String {
        guard isCapturing else { return String(localized: "Capture for 15 min") }
        guard let minutes = remainingMinutes else { return String(localized: "Capturing") }
        return String(localized: "Capturing · \(ClipCount.shortMinutesLeft(minutes))")
    }
}
