import Foundation

/// Formats the elapsed recording time: m:ss under an hour, h:mm:ss from one hour.
enum ScribeElapsed {
    static func label(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite, seconds > 0 else { return "0:00" }
        let total = Int(min(seconds, 1e12).rounded(.down))
        let hours = total / 3600, minutes = (total % 3600) / 60, secs = total % 60
        return hours > 0 ? "\(hours):\(pad(minutes)):\(pad(secs))" : "\(minutes):\(pad(secs))"
    }

    private static func pad(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }
}

struct ScribeReviewStep: Equatable, Sendable {
    let title: String
    let done: Bool
}

struct ScribeReviewProgress: Equatable, Sendable {
    let steps: [ScribeReviewStep]
    let nextStep: String

    var accessibilitySummary: String {
        let states = steps.map { step in
            step.done ? String(localized: "\(step.title) done") : String(localized: "\(step.title) not done")
        }.joined(separator: ", ")
        return String(localized: "Review path: \(states). Next: \(nextStep)")
    }

    static func make(consent: Bool, hasTranscript: Bool, transcriptChecked: Bool, hasNote: Bool,
                     unfilledPlaceholders: Int, reviewed: Bool, busy: Bool) -> ScribeReviewProgress {
        let steps = [
            ScribeReviewStep(title: String(localized: "Consent"), done: consent),
            ScribeReviewStep(title: String(localized: "Transcript checked"), done: transcriptChecked),
            ScribeReviewStep(title: String(localized: "Draft"), done: hasNote),
            ScribeReviewStep(title: String(localized: "Reviewed"), done: reviewed),
        ]
        let next: String
        if busy { next = String(localized: "Wait for the current step to finish.") }
        else if !consent { next = String(localized: "Confirm participant permission to begin.") }
        else if !hasTranscript { next = String(localized: "Record, import or type a transcript.") }
        else if !transcriptChecked { next = String(localized: "Check the transcript against the recording.") }
        else if !hasNote { next = String(localized: "Draft locally or write the note.") }
        else if unfilledPlaceholders == 1 { next = String(localized: "Replace the 1 remaining template placeholder.") }
        else if unfilledPlaceholders > 1 { next = String(localized: "Replace the \(unfilledPlaceholders) remaining template placeholders.") }
        else if !reviewed { next = String(localized: "Review and correct the draft, then confirm.") }
        else { next = String(localized: "Ready to export the reviewed note.") }
        return ScribeReviewProgress(steps: steps, nextStep: next)
    }
}
