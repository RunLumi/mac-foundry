import SwiftUI

struct TrimSessionKey: FocusedValueKey {
    typealias Value = TrimSession
}

extension FocusedValues {
    var trimSession: TrimSession? {
        get { self[TrimSessionKey.self] }
        set { self[TrimSessionKey.self] = newValue }
    }
}

/// Menu-bar commands for the focused trim window. Items are disabled, never hidden, when they cannot run.
struct TrimCommands: Commands {
    @FocusedValue(\.trimSession) private var session

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("Open Video…") { session?.chooseAndOpen() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(session?.busy ?? true)
        }
        CommandMenu("Trim") {
            Group {
                Button("Mark Start at Playhead") { session?.markStartAtPlayhead() }
                    .keyboardShortcut("[", modifiers: .command)
                    .disabled(!(session?.canEditRange ?? false))
                Button("Mark End at Playhead") { session?.markEndAtPlayhead() }
                    .keyboardShortcut("]", modifiers: .command)
                    .disabled(!(session?.canEditRange ?? false))
                Divider()
                Button("Go to Start") { session?.goToStart() }
                    .keyboardShortcut("[", modifiers: [.command, .shift])
                    .disabled(!(session?.canEditRange ?? false))
                Button("Go to End") { session?.goToEnd() }
                    .keyboardShortcut("]", modifiers: [.command, .shift])
                    .disabled(!(session?.canEditRange ?? false))
            }
            Divider()
            Button("Play Range") { session?.playRange() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(!(session?.canExportClip ?? false))
            Divider()
            Group {
                Button("Move Start 1 s Earlier") { session?.nudgeStart(by: -TrimSession.coarseNudge) }
                    .keyboardShortcut(.leftArrow, modifiers: [.command, .option])
                    .disabled(!(session?.canEditRange ?? false))
                Button("Move Start 1 s Later") { session?.nudgeStart(by: TrimSession.coarseNudge) }
                    .keyboardShortcut(.rightArrow, modifiers: [.command, .option])
                    .disabled(!(session?.canEditRange ?? false))
                Button("Move End 1 s Earlier") { session?.nudgeEnd(by: -TrimSession.coarseNudge) }
                    .keyboardShortcut(.leftArrow, modifiers: [.command, .option, .shift])
                    .disabled(!(session?.canEditRange ?? false))
                Button("Move End 1 s Later") { session?.nudgeEnd(by: TrimSession.coarseNudge) }
                    .keyboardShortcut(.rightArrow, modifiers: [.command, .option, .shift])
                    .disabled(!(session?.canEditRange ?? false))
                Divider()
                Button("Move Start 0.1 s Earlier") { session?.nudgeStart(by: -TrimSession.fineNudge) }
                    .disabled(!(session?.canEditRange ?? false))
                Button("Move Start 0.1 s Later") { session?.nudgeStart(by: TrimSession.fineNudge) }
                    .disabled(!(session?.canEditRange ?? false))
                Button("Move End 0.1 s Earlier") { session?.nudgeEnd(by: -TrimSession.fineNudge) }
                    .disabled(!(session?.canEditRange ?? false))
                Button("Move End 0.1 s Later") { session?.nudgeEnd(by: TrimSession.fineNudge) }
                    .disabled(!(session?.canEditRange ?? false))
            }
            Divider()
            Button("Reset Range to Whole Video") { session?.resetRange() }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(!(session?.canEditRange ?? false))
            Divider()
            Button("Export New Clip…") { session?.exportNewClip() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(!(session?.canExportClip ?? false))
        }
    }
}
