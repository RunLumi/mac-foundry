import Foundation

/// The suggested file name for a trimmed clip: the source's name plus the interval, so exports explain themselves.
enum TrimNaming {
    private static let maximumStemLength = 200

    static func suggestedName(source: URL, start: Double, end: Double, format: TrimFormat) -> String {
        let rawStem = source.deletingPathExtension().lastPathComponent
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let stem = rawStem.isEmpty ? "Clip" : String(rawStem.prefix(maximumStemLength))
        let useHours = end >= 3600
        let label = "(\(stamp(start, useHours: useHours))–\(stamp(end, useHours: useHours)))"
        return "\(stem) \(label).\(format.ext)"
    }

    /// Whole seconds, rounded down: "0m04s" and "12m05s", or "1h02m03s" when hours are shown.
    static func stamp(_ seconds: Double, useHours: Bool) -> String {
        let whole = seconds.isFinite && seconds > 0 ? Int(seconds.rounded(.down)) : 0
        let minutes = (whole / 60) % 60
        let secondsPart = whole % 60
        if useHours {
            return "\(whole / 3600)h\(pad(minutes))m\(pad(secondsPart))s"
        }
        return "\(whole / 60)m\(pad(secondsPart))s"
    }

    private static func pad(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}

/// Compares the exported clip's real length with the requested interval. Readback only, never a verification.
enum TrimReadback {
    static let tolerance = 0.1

    enum Assessment: Equatable {
        case close
        /// Actual minus requested. Negative means the clip is shorter.
        case differs(by: Double)
    }

    static func assess(requested: Double, actual: Double) -> Assessment {
        let difference = actual - requested
        return abs(difference) <= tolerance + 1e-9 ? .close : .differs(by: difference)
    }

    static func summary(requested: Double, actual: Double) -> String {
        let requestedText = requested.formatted(.number.precision(.fractionLength(2)))
        let actualText = actual.formatted(.number.precision(.fractionLength(2)))
        switch assess(requested: requested, actual: actual) {
        case .close:
            return String(localized: "Exported clip is \(actualText) s; you asked for \(requestedText) s (within 0.1 s).")
        case .differs(let difference):
            let shift = abs(difference).formatted(.number.precision(.fractionLength(2)))
            return String(localized: "Exported clip is \(actualText) s; you asked for \(requestedText) s. The length differs by \(shift) s, often because cuts snap to keyframes. Play the clip before relying on it.")
        }
    }
}
