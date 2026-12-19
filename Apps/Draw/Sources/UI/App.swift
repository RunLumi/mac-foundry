import SwiftUI

@main
struct DrawApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        DocumentGroup(newDocument: { DrawDocument() }) { file in
            JobWindow(document: file.document)
                .tint(DrawStyle.accent)
        }
        .defaultSize(width: 1240, height: 740)
        .commands { DrawCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

struct DrawCommands: Commands {
    @FocusedValue(\.drawActions) private var actions

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("Import Schedule of Values…") { actions?.importSchedule?() }
                .keyboardShortcut("i", modifiers: .command)
                .disabled(actions?.importSchedule == nil)
            Button("Job Details…") { actions?.jobDetails?() }
                .keyboardShortcut("j", modifiers: .command)
                .disabled(actions?.jobDetails == nil)
            Button("Edit Schedule of Values…") { actions?.editSchedule?() }
                .keyboardShortcut("l", modifiers: [.command, .shift])
                .disabled(actions?.editSchedule == nil)
        }
        CommandGroup(after: .importExport) {
            Button("Export Application as PDF…") { actions?.exportPDF?() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions?.exportPDF == nil)
            Button("Export Application as CSV…") { actions?.exportCSV?() }
                .keyboardShortcut("e", modifiers: [.command, .option])
                .disabled(actions?.exportCSV == nil)
        }
        CommandMenu("Application") {
            Button("New Application") { actions?.newApplication?() }
                .keyboardShortcut("n", modifiers: [.command, .shift])
                .disabled(actions?.newApplication == nil)
            Divider()
            Button("Previous Application") { actions?.previousApplication?() }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(actions?.previousApplication == nil)
            Button("Next Application") { actions?.nextApplication?() }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(actions?.nextApplication == nil)
            Divider()
            Button("Next Problem") { actions?.nextProblem?() }
                .keyboardShortcut("g", modifiers: .command)
                .disabled(actions?.nextProblem == nil)
            Button("Previous Problem") { actions?.previousProblem?() }
                .keyboardShortcut("g", modifiers: [.command, .shift])
                .disabled(actions?.previousProblem == nil)
        }
        CommandGroup(replacing: .help) {
            Button("Open Sample Job") { actions?.useSample?() }
                .disabled(actions?.useSample == nil)
        }
    }
}
