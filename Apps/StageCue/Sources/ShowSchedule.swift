import FoundryCore

/// Planned timing of a run of show, from the cue durations alone. Pure: no clock, no UI.
struct ShowSchedule: Equatable, Sendable {
    /// Planned seconds per cue, in running order. Negative durations count as zero.
    private let cueSeconds: [Int]

    init(cues: [ShowCue]) {
        cueSeconds = cues.map { max(0, $0.seconds) }
    }

    /// Sum of every cue, saturating at `Int.max` instead of overflowing.
    var totalSeconds: Int { Self.saturatingSum(cueSeconds[...]) }

    /// Planned start of the cue at `index`: the sum of the cues before it.
    /// An index before the first cue gives 0; an index past the last cue gives the total.
    func startOffset(of index: Int) -> Int {
        Self.saturatingSum(cueSeconds.prefix(max(0, min(index, cueSeconds.count))))
    }

    /// Planned seconds of the cues after `index`. An index at or past the last cue gives 0.
    func plannedRemainingAfter(index: Int) -> Int {
        let start = max(0, min(index + 1, cueSeconds.count))
        return Self.saturatingSum(cueSeconds[start...])
    }

    private static func saturatingSum(_ values: ArraySlice<Int>) -> Int {
        values.reduce(0) { total, value in
            let (sum, overflow) = total.addingReportingOverflow(value)
            return overflow ? Int.max : sum
        }
    }
}
