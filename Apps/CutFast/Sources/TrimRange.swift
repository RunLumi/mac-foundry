import Foundation

/// The selected interval of a video, in seconds. Every change returns a new value.
struct TrimRange: Equatable, Sendable {
    var start: Double
    var end: Double
    let duration: Double

    static let minimumLength = 0.1

    static func whole(duration: Double) -> TrimRange {
        TrimRange(start: 0, end: duration, duration: duration)
    }

    /// Marks the start. A start at or after the end moves the end to the video's end.
    func marking(start time: Double) -> TrimRange {
        guard time.isFinite else { return self }
        let clamped = clampedTime(time)
        var next = self
        next.start = clamped
        if clamped >= end { next.end = duration }
        return next
    }

    /// Marks the end. An end at or before the start moves the start to the video's beginning.
    func marking(end time: Double) -> TrimRange {
        guard time.isFinite else { return self }
        let clamped = clampedTime(time)
        var next = self
        next.end = clamped
        if clamped <= start { next.start = 0 }
        return next
    }

    /// Moves the start by `step` seconds. It stays within 0 and the end minus the minimum length.
    /// A range narrower than the minimum is pulled back to a valid start, never past the end.
    func nudging(start step: Double) -> TrimRange {
        guard step.isFinite else { return self }
        let highest = max(0, min(end - Self.minimumLength, duration))
        var next = self
        next.start = min(max(start + step, 0), highest)
        return next
    }

    /// Moves the end by `step` seconds. It stays within the start plus the minimum length and the duration.
    /// A range narrower than the minimum is pushed out to a valid end, never before the start.
    func nudging(end step: Double) -> TrimRange {
        guard step.isFinite else { return self }
        let lowest = max(0, min(start + Self.minimumLength, duration))
        var next = self
        next.end = min(max(end + step, lowest), duration)
        return next
    }

    var length: Double { max(0, end - start) }

    var canExport: Bool {
        start.isFinite && end.isFinite && start >= 0 && end <= duration && end - start >= Self.minimumLength
    }

    /// The interval to play in the preview, or nil when the range cannot be exported.
    var playbackWindow: ClosedRange<Double>? { canExport ? start...end : nil }

    private func clampedTime(_ time: Double) -> Double {
        min(max(time, 0), duration)
    }
}
