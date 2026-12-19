import SwiftUI
import AppKit
import FoundryUI

@main
struct IssueSheetApp: App {
    #if DEBUG
    @NSApplicationDelegateAdaptor(DemoLauncher.self) private var demo
    #endif

    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        DocumentGroup(newDocument: RegisterDocument()) { file in
            RegisterWindow(document: file.$document)
        }
        .defaultSize(width: 1180, height: 740)
        .commands { IssueCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

/// Actions of the focused register window, so menus and shortcuts reach the right document.
struct IssueSheetActions {
    var addDrawings: (() -> Void)?
    var issue: (() -> Void)?
    var discard: (() -> Void)?
    var exportSheetPDF: (() -> Void)?
    var exportSheetCSV: (() -> Void)?
    var exportTransmittal: (() -> Void)?
    var toggleInspector: (() -> Void)?
}

extension FocusedValues {
    @Entry var issueSheetActions: IssueSheetActions?
}

struct IssueCommands: Commands {
    @FocusedValue(\.issueSheetActions) private var actions
    @Environment(\.newDocument) private var newDocument

    var body: some Commands {
        CommandGroup(after: .importExport) {
            Divider()
            Button("Export Issue Sheet PDF…") { actions?.exportSheetPDF?() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions?.exportSheetPDF == nil)
            Button("Export Issue Sheet CSV…") { actions?.exportSheetCSV?() }
                .keyboardShortcut("e", modifiers: [.command, .option])
                .disabled(actions?.exportSheetCSV == nil)
            Button("Export Latest Transmittal PDF…") { actions?.exportTransmittal?() }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .disabled(actions?.exportTransmittal == nil)
        }
        CommandMenu("Issue") {
            Button("Add Drawings to Next Issue…") { actions?.addDrawings?() }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(actions?.addDrawings == nil)
            Button("Issue Drawings") { actions?.issue?() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(actions?.issue == nil)
            Divider()
            Button("Discard Next Issue") { actions?.discard?() }
                .disabled(actions?.discard == nil)
        }
        CommandGroup(after: .sidebar) {
            Button("Show or Hide Inspector") { actions?.toggleInspector?() }
                .keyboardShortcut("i", modifiers: [.command, .option])
                .disabled(actions?.toggleInspector == nil)
        }
        CommandGroup(replacing: .help) {
            Button("Open Sample Register") { newDocument(RegisterDocument(register: SampleRegister.make())) }
        }
    }
}

#if DEBUG
/// `FOUNDRY_DEMO_REGISTER=<file.issuesheet>` opens a synthetic register at launch (Debug only).
final class DemoLauncher: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let env = ProcessInfo.processInfo.environment
        if let path = env["FOUNDRY_DEMO_REGISTER"] {
            NSDocumentController.shared.openDocument(withContentsOf: URL(fileURLWithPath: path), display: true) { _, _, _ in }
        } else if env["FOUNDRY_DEMO_NEW"] != nil {
            NSDocumentController.shared.newDocument(nil)
        }
    }
}
#endif
