import AppKit
import SwiftUI
import FoundryUI

@main
struct ParityApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup(id: "proof") {
            ProofWindow()
        }
        .defaultSize(width: 1120, height: 740)
        .commands { ParityCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

/// Actions of the focused proof window, so menus and shortcuts reach the right one.
struct ParityActions {
    var addFiles: (() -> Void)?
    var chooseGlossary: (() -> Void)?
    var removeGlossary: (() -> Void)?
    var recheck: (() -> Void)?
    var exportPDF: (() -> Void)?
    var exportCSV: (() -> Void)?
    var nextFinding: (() -> Void)?
    var previousFinding: (() -> Void)?
    var toggleNotAnError: (() -> Void)?
    var copySegmentID: (() -> Void)?
    var openSample: (() -> Void)?
}

extension FocusedValues {
    @Entry var parityActions: ParityActions?
}

struct ParityCommands: Commands {
    @FocusedValue(\.parityActions) private var actions

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            NewProofWindowButton()
        }
        CommandGroup(after: .newItem) {
            Button("Add Files…") { actions?.addFiles?() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(actions?.addFiles == nil)
            Button("Choose Glossary…") { actions?.chooseGlossary?() }
                .keyboardShortcut("g", modifiers: [.command, .shift])
                .disabled(actions?.chooseGlossary == nil)
            Button("Remove Glossary") { actions?.removeGlossary?() }
                .disabled(actions?.removeGlossary == nil)
        }
        CommandGroup(after: .importExport) {
            Button("Export QA Report…") { actions?.exportPDF?() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions?.exportPDF == nil)
            Button("Export Findings as CSV…") { actions?.exportCSV?() }
                .keyboardShortcut("e", modifiers: [.command, .option])
                .disabled(actions?.exportCSV == nil)
        }
        CommandMenu("Finding") {
            Button("Check Again") { actions?.recheck?() }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(actions?.recheck == nil)
            Divider()
            Button("Next Finding") { actions?.nextFinding?() }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(actions?.nextFinding == nil)
            Button("Previous Finding") { actions?.previousFinding?() }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(actions?.previousFinding == nil)
            Divider()
            Button("Mark as Not an Error") { actions?.toggleNotAnError?() }
                .keyboardShortcut("k", modifiers: .command)
                .disabled(actions?.toggleNotAnError == nil)
            Button("Copy Segment ID") { actions?.copySegmentID?() }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(actions?.copySegmentID == nil)
        }
        CommandGroup(replacing: .help) {
            Button("Open Sample Project") { actions?.openSample?() }
                .disabled(actions?.openSample == nil)
        }
    }
}

private struct NewProofWindowButton: View {
    @Environment(\.openWindow) private var openWindow
    var body: some View {
        Button("New Proof Window") { openWindow(id: "proof") }
            .keyboardShortcut("n", modifiers: .command)
    }
}

/// The synthetic sample project bundled with the app (fictional text, deliberate mistakes).
enum SampleProject {
    static var files: [URL] {
        [Bundle.main.url(forResource: "brochure.en-de", withExtension: "xlf", subdirectory: "Samples")].compactMap { $0 }
    }

    static var glossary: URL? {
        Bundle.main.url(forResource: "terms.en-de", withExtension: "csv", subdirectory: "Samples")
    }
}
