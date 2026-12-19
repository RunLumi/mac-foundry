import Foundation

/// Frame rates CueSheet supports. The raw value is the label shown to users.
enum FrameRate: String, CaseIterable, Sendable, Codable {
    case fps23976 = "23.976"
    case fps24 = "24"
    case fps25 = "25"
    case fps2997 = "29.97"
    case fps2997DF = "29.97 DF"
    case fps30 = "30"

    /// Whole frames per second used when counting timecode labels.
    var nominalFrames: Int {
        switch self {
        case .fps23976, .fps24: 24
        case .fps25: 25
        case .fps2997, .fps2997DF, .fps30: 30
        }
    }

    var isDropFrame: Bool { self == .fps2997DF }

    /// Exact timebase: frames per second = numerator / denominator.
    var timebase: (numerator: Int, denominator: Int) {
        switch self {
        case .fps23976: (24_000, 1_001)
        case .fps24: (24, 1)
        case .fps25: (25, 1)
        case .fps2997, .fps2997DF: (30_000, 1_001)
        case .fps30: (30, 1)
        }
    }

    var framesPerSecond: Double {
        Double(timebase.numerator) / Double(timebase.denominator)
    }

    var displayName: String {
        switch self {
        case .fps23976: String(localized: "23.976 fps")
        case .fps24: String(localized: "24 fps")
        case .fps25: String(localized: "25 fps")
        case .fps2997: String(localized: "29.97 fps")
        case .fps2997DF: String(localized: "29.97 fps drop-frame")
        case .fps30: String(localized: "30 fps")
        }
    }
}

/// A position on a timeline, counted in frames from 00:00:00:00 at one frame rate.
struct Timecode: Sendable, Hashable, Comparable, Codable {
    let frames: Int
    let rate: FrameRate

    init?(frames: Int, rate: FrameRate) {
        guard frames >= 0 else { return nil }
        self.frames = frames
        self.rate = rate
    }

    private init(clampedFrames frames: Int, rate: FrameRate) {
        self.frames = max(0, frames)
        self.rate = rate
    }

    static func < (lhs: Timecode, rhs: Timecode) -> Bool {
        lhs.rate == rhs.rate ? lhs.frames < rhs.frames : lhs.seconds < rhs.seconds
    }

    /// Real elapsed time for this frame count.
    var seconds: Double { Double(frames) / rate.framesPerSecond }

    /// Whole seconds of a duration as timecode reads it, rounded up: 48 frames at 24 fps is 2.
    /// Non-drop rates count labels (24 frames at 23.976 is 1 s on the timecode, not 1.001 s).
    /// Drop-frame labels track real time, so 29.97 DF uses the exact timebase.
    var wholeSecondsRoundedUp: Int {
        guard rate.isDropFrame else {
            let nominal = rate.nominalFrames
            return (frames + nominal - 1) / nominal
        }
        let (numerator, denominator) = rate.timebase
        return (frames * denominator + numerator - 1) / numerator
    }

    /// `M:SS` of the rounded-up seconds, for example "1:05" or "12:00".
    var mmss: String { Timecode.minutesAndSeconds(wholeSecondsRoundedUp) }

    static func minutesAndSeconds(_ totalSeconds: Int) -> String {
        "\(totalSeconds / 60):\(twoDigits(totalSeconds % 60))"
    }

    /// The span from `start` to `end`, or nil when `end` is earlier or the rates differ.
    static func duration(from start: Timecode, to end: Timecode) -> Timecode? {
        guard start.rate == end.rate, end.frames >= start.frames else { return nil }
        return Timecode(frames: end.frames - start.frames, rate: start.rate)
    }

    /// Converts real time to the nearest frame. Negative, NaN and infinite input becomes zero.
    static func fromSeconds(_ seconds: Double, rate: FrameRate) -> Timecode {
        guard seconds.isFinite, seconds > 0 else { return Timecode(clampedFrames: 0, rate: rate) }
        let frames = min((seconds * rate.framesPerSecond).rounded(), 1e15)
        return Timecode(clampedFrames: Int(frames), rate: rate)
    }

    /// Parses `HH:MM:SS:FF` or `HH:MM:SS;FF`. The separator is accepted at any rate; the frame
    /// arithmetic follows the rate (drop-frame only for `.fps2997DF`).
    static func parse(_ text: String, rate: FrameRate) -> Timecode? {
        let parts = text.trimmedText.split(omittingEmptySubsequences: false) { $0 == ":" || $0 == ";" }
        guard parts.count == 4, parts.allSatisfy(isDigitRun) else { return nil }
        let values = parts.compactMap { Int($0) }
        guard values.count == 4 else { return nil }
        let (hours, minutes, seconds, frames) = (values[0], values[1], values[2], values[3])
        guard minutes < 60, seconds < 60, frames < rate.nominalFrames else { return nil }
        if rate.isDropFrame, seconds == 0, minutes % 10 != 0, frames < 2 { return nil }
        return Timecode(clampedFrames: labelToFrames(hours, minutes, seconds, frames, rate), rate: rate)
    }

    /// Accepts a timecode label first, then real time: `H:MM:SS.mmm`, `M:SS.mmm`, `SS.mmm` or plain seconds.
    static func parseFlexible(_ text: String, rate: FrameRate) -> Timecode? {
        let trimmed = text.trimmedText
        guard !trimmed.isEmpty else { return nil }
        if let timecode = parse(trimmed, rate: rate) { return timecode }
        guard let seconds = realSeconds(trimmed), seconds.isFinite, seconds >= 0 else { return nil }
        return fromSeconds(seconds, rate: rate)
    }

    func formatted() -> String {
        let label = labelFields
        let separator = rate.isDropFrame ? ";" : ":"
        return "\(twoDigits(label.hours)):\(twoDigits(label.minutes)):\(twoDigits(label.seconds))"
            + "\(separator)\(twoDigits(label.frames))"
    }

    // MARK: - Label conversion

    private var labelFields: (hours: Int, minutes: Int, seconds: Int, frames: Int) {
        let count = rate.isDropFrame ? Timecode.dropFrameLabelBase(frames) : frames
        let nominal = rate.nominalFrames
        let totalSeconds = count / nominal
        return (totalSeconds / 3600, (totalSeconds / 60) % 60, totalSeconds % 60, count % nominal)
    }

    /// Adds back the labels skipped by drop-frame counting, giving a non-drop count of the same label.
    private static func dropFrameLabelBase(_ frames: Int) -> Int {
        // 17_982 frames is ten minutes of 29.97 DF; 1_798 is one dropped minute.
        let tenMinutes = frames / 17_982
        let remainder = frames % 17_982
        var count = frames + 18 * tenMinutes
        if remainder > 2 { count += 2 * ((remainder - 2) / 1_798) }
        return count
    }

    private static func labelToFrames(_ hours: Int, _ minutes: Int, _ seconds: Int, _ frames: Int, _ rate: FrameRate) -> Int {
        let totalMinutes = hours * 60 + minutes
        let base = (totalMinutes * 60 + seconds) * rate.nominalFrames + frames
        guard rate.isDropFrame else { return base }
        return base - 2 * (totalMinutes - totalMinutes / 10)
    }

    // MARK: - Real-time parsing

    private static func realSeconds(_ text: String) -> Double? {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        if parts.count == 1 {
            return isDecimalText(Substring(text)) ? Double(text) : nil
        }
        guard parts.count == 2 || parts.count == 3 else { return nil }
        return clockSeconds(Array(parts))
    }

    private static func clockSeconds(_ parts: [Substring]) -> Double? {
        guard let secondsText = parts.last, isDecimalText(secondsText),
              let seconds = Double(secondsText), seconds < 60 else { return nil }
        let leading = parts.dropLast()
        guard leading.allSatisfy(isDigitRun) else { return nil }
        let values = leading.compactMap { Int($0) }
        guard values.count == leading.count else { return nil }
        let hours = values.count == 2 ? values[0] : 0
        let minutes = values[values.count - 1]
        guard values.count == 1 || minutes < 60 else { return nil }
        return Double(hours * 3600 + minutes * 60) + seconds
    }

    private static func isDigitRun(_ part: Substring) -> Bool {
        !part.isEmpty && part.count <= 9 && part.allSatisfy(isASCIIDigit)
    }

    private static func isDecimalText(_ part: Substring) -> Bool {
        !part.isEmpty && part.allSatisfy { isASCIIDigit($0) || $0 == "." }
    }
}

func isASCIIDigit(_ character: Character) -> Bool {
    character >= "0" && character <= "9"
}

func twoDigits(_ value: Int) -> String {
    value >= 0 && value < 10 ? "0\(value)" : "\(value)"
}
