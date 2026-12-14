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

    var length: Double { max(0, end - start) }

    var canExport: Bool {
        start.isFinite && end.isFinite && start >= 0 && end <= duration && end - start >= Self.minimumLength
    }

    private func clampedTime(_ time: Double) -> Double {
        min(max(time, 0), duration)
    }
}
