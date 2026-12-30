import SwiftUI
import FoundryCore

enum ShowText {
    static func duration(seconds: Int) -> String {
        String(format: String(localized: "%llds"), Int64(seconds))
    }

    /// Run-of-show header line, e.g. "3 cues · 21:00 planned".
    static func scheduleSummary(cueCount: Int, totalSeconds: Int) -> String {
        let planned = ShowClock.format(remaining: totalSeconds)
        if cueCount == 1 {
            return String(format: String(localized: "%lld cue · %@ planned"), Int64(cueCount), planned)
        }
        return String(format: String(localized: "%lld cues · %@ planned"), Int64(cueCount), planned)
    }

    /// Accessible planned start of a cue, e.g. "starts at 02:00".
    static func startOffset(seconds: Int) -> String {
        String(format: String(localized: "starts at %@"), ShowClock.format(remaining: seconds))
    }

    /// Visible planned start of a cue, e.g. "+02:00". Numeric only, so it needs no translation.
    static func startOffsetBadge(seconds: Int) -> String {
        "+" + ShowClock.format(remaining: seconds)
    }

    /// Caption shown under the clock while the countdown is past zero.
    static var overtimeLabel: String { String(localized: "Over time") }

    static func warning(seconds: Int) -> String {
        String(format: String(localized: "Warning: %lld s"), Int64(seconds))
    }

    static func nextCue(title: String, speaker: String) -> String {
        String(format: String(localized: "Next: %@ — %@"), title, speaker)
    }

    static func monitorNext(title: String) -> String {
        String(format: String(localized: "NEXT  •  %@"), title)
    }

    /// `plannedStart`, when given, appends the cue's planned start for VoiceOver.
    static func cueRow(title: String, speaker: String, seconds: Int, isCurrent: Bool, plannedStart: Int? = nil) -> String {
        if let plannedStart {
            let start = ShowClock.format(remaining: plannedStart)
            if isCurrent {
                return String(format: String(localized: "Current cue: %@, %@, %lld seconds, starts at %@"), title, speaker, Int64(seconds), start)
            }
            return String(format: String(localized: "%@, %@, %lld seconds, starts at %@"), title, speaker, Int64(seconds), start)
        }
        if isCurrent {
            return String(format: String(localized: "Current cue: %@, %@, %lld seconds"), title, speaker, Int64(seconds))
        }
        return String(format: String(localized: "%@, %@, %lld seconds"), title, speaker, Int64(seconds))
    }

    static func clockStatus(remaining: Int) -> String {
        if remaining < 0 {
            return String(format: String(localized: "%lld seconds over"), Int64(-remaining))
        }
        return String(format: String(localized: "%lld seconds remaining"), Int64(remaining))
    }
}

/// One enablement state shared by the operator buttons and the Show menu.
struct OperatorCommandState: Equatable, Sendable {
    let isRunning: Bool
    let canToggle: Bool
    let canReset: Bool
    let canPrevious: Bool
    let canNext: Bool
    let canAdjust: Bool
    let canOpenMonitor: Bool
    let canImport: Bool
    let canExport: Bool

    static func make(
        isRunning: Bool,
        hasCurrent: Bool,
        cueCount: Int,
        canPrevious: Bool,
        canNext: Bool
    ) -> OperatorCommandState {
        OperatorCommandState(
            isRunning: isRunning,
            canToggle: hasCurrent,
            canReset: hasCurrent,
            canPrevious: canPrevious,
            canNext: canNext,
            canAdjust: hasCurrent,
            canOpenMonitor: true,
            canImport: !isRunning,
            canExport: !isRunning && cueCount > 0)
    }
}

struct OperatorActions {
    let state: OperatorCommandState
    let toggle: () -> Void
    let reset: () -> Void
    let previous: () -> Void
    let next: () -> Void
    let subtract30: () -> Void
    let add30: () -> Void
    let toggleBlackout: () -> Void
    let openMonitor: () -> Void
    let importCSV: () -> Void
    let exportCSV: () -> Void
}

struct OperatorActionsKey: FocusedValueKey { typealias Value = OperatorActions }

extension FocusedValues {
    var operatorActions: OperatorActions? {
        get { self[OperatorActionsKey.self] }
        set { self[OperatorActionsKey.self] = newValue }
    }
}

/// Show menu items. They follow the focused operator window's state.
struct ShowCommands: Commands {
    @FocusedValue(\.operatorActions) private var actions: OperatorActions?

    private var state: OperatorCommandState? { actions?.state }

    var body: some Commands {
        CommandMenu("Show") {
            Button(state?.isRunning == true ? String(localized: "Pause") : String(localized: "Start")) {
                actions?.toggle()
            }
            .keyboardShortcut(.return, modifiers: .command)
            .disabled(state?.canToggle != true)
            Button("Previous") { actions?.previous() }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(state?.canPrevious != true)
            Button("Next") { actions?.next() }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(state?.canNext != true)
            Divider()
            Button("Reset") { actions?.reset() }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                .disabled(state?.canReset != true)
            Button("−30 s") { actions?.subtract30() }
                .keyboardShortcut("-", modifiers: .command)
                .disabled(state?.canAdjust != true)
            Button("+30 s") { actions?.add30() }
                .keyboardShortcut("=", modifiers: .command)
                .disabled(state?.canAdjust != true)
            Divider()
            Button("Toggle Blackout") { actions?.toggleBlackout() }
                .keyboardShortcut("b", modifiers: .command)
                .disabled(state?.canOpenMonitor != true)
            Button("Open confidence monitor") { actions?.openMonitor() }
                .keyboardShortcut("m", modifiers: [.command, .shift])
                .disabled(state?.canOpenMonitor != true)
            Divider()
            Button("Import CSV…") { actions?.importCSV() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(state?.canImport != true)
            Button("Export CSV…") { actions?.exportCSV() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(state?.canExport != true)
        }
    }
}
