import SwiftUI
import FoundryCore

extension ShowState {
    var csvData: Data { Data(ShowCSV.encode(cues).utf8) }
    var canSelectPrevious: Bool { index != 0 && !running }
    var canSelectNext: Bool { index + 1 < cues.count && !running }
    var clockTone: ClockTone { ClockTone(remaining: remaining, warningSeconds: warningSeconds) }

    func removeCurrent() {
        var cues = cues; cues.remove(at: index); replace(cues)
    }

    /// Replaces the run of show with the cues in a CSV file (at most 1 MB). Throws, leaving the show unchanged, on any problem.
    func importCues(from url: URL) throws {
        let data = try BatchFiles.readBounded(url, maximum: 1_000_000)
        guard let input = String(data: data, encoding: .utf8) else { throw CocoaError(.fileReadCorruptFile) }
        let cues = try ShowCSV.parse(input)
        guard !cues.isEmpty else { throw ShowCSVError.invalidRow(2) }
        replace(cues)
    }
}

/// Colour state of the countdown clock.
enum ClockTone: Equatable {
    case overtime, warning, normal
    init(remaining: Int, warningSeconds: Int) {
        self = remaining < 0 ? .overtime : remaining <= warningSeconds ? .warning : .normal
    }
    /// The "Over time" caption shows exactly when the countdown is below zero.
    static func showsOvertimeLabel(remaining: Int) -> Bool {
        ClockTone(remaining: remaining, warningSeconds: 0) == .overtime
    }
    func color(normal color: Color) -> Color {
        switch self {
        case .overtime: Color.red
        case .warning: Color.orange
        case .normal: color
        }
    }
}

/// State of the add/edit cue sheet.
struct CueEditor: Equatable {
    var cueTitle = ""
    var speaker = ""
    var seconds = 120
    var replacingIndex: Int?

    var title: String { replacingIndex == nil ? String(localized: "New cue") : String(localized: "Edit cue") }
    var canSave: Bool {
        !cueTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (1...86400).contains(seconds)
    }

    mutating func prepare(_ index: Int?, in cues: [ShowCue]) {
        replacingIndex = index
        if let index, cues.indices.contains(index) {
            let cue = cues[index]
            cueTitle = cue.title; speaker = cue.speaker; seconds = cue.seconds
        } else { cueTitle = ""; speaker = ""; seconds = 120 }
    }

    func saving(into cues: [ShowCue]) -> [ShowCue] {
        let cue = ShowCue(title: cueTitle, speaker: speaker, seconds: seconds)
        var cues = cues
        if let index = replacingIndex, cues.indices.contains(index) { cues[index] = cue }
        else { cues.append(cue) }
        return cues
    }
}

/// Font sizes of the confidence monitor, scaled to the window height.
enum ConfidenceLayout {
    static func titleSize(height: CGFloat) -> CGFloat { max(18, height * 0.075) }
    static func clockSize(height: CGFloat) -> CGFloat { max(32, height * 0.32) }
    static func speakerSize(height: CGFloat) -> CGFloat { max(14, height * 0.06) }
    static func nextSize(height: CGFloat) -> CGFloat { max(12, height * 0.045) }
}
