import AppKit
import SwiftUI

@main
struct TraverseApp: App {
    #if DEBUG
    @NSApplicationDelegateAdaptor(DemoLauncher.self) private var demo
    #endif

    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        DocumentGroup(newDocument: TraverseDocument()) { file in
            Workspace(document: file.$document, fileURL: file.fileURL)
        }
        .defaultSize(width: 1180, height: 760)
        .commands { TraverseCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

/// Actions of the focused description window, so menus and shortcuts reach the right document.
struct TraverseActions {
    var importDescription: (() -> Void)?
    var exportReport: (() -> Void)?
    var exportCSV: (() -> Void)?
    var nextCall: (() -> Void)?
    var previousCall: (() -> Void)?
    var applyBestSuggestion: (() -> Void)?
    var focusDescription: (() -> Void)?
}

extension FocusedValues {
    @Entry var traverseActions: TraverseActions?
}

struct TraverseCommands: Commands {
    @FocusedValue(\.traverseActions) private var actions
    @Environment(\.newDocument) private var newDocument

    var body: some Commands {
        CommandGroup(after: .importExport) {
            Divider()
            Button("Import Description…") { actions?.importDescription?() }
                .keyboardShortcut("i", modifiers: [.command, .shift])
                .disabled(actions?.importDescription == nil)
            Button("Export Closure Report…") { actions?.exportReport?() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions?.exportReport == nil)
            Button("Export Calls as CSV…") { actions?.exportCSV?() }
                .keyboardShortcut("e", modifiers: [.command, .option])
                .disabled(actions?.exportCSV == nil)
        }
        CommandMenu("Call") {
            Button("Edit Description") { actions?.focusDescription?() }
                .keyboardShortcut("d", modifiers: [.command, .option])
                .disabled(actions?.focusDescription == nil)
            Divider()
            Button("Next Call") { actions?.nextCall?() }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(actions?.nextCall == nil)
            Button("Previous Call") { actions?.previousCall?() }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(actions?.previousCall == nil)
            Divider()
            Button("Apply Best Suggestion") { actions?.applyBestSuggestion?() }
                .keyboardShortcut("a", modifiers: [.command, .option])
                .disabled(actions?.applyBestSuggestion == nil)
        }
        CommandGroup(replacing: .help) {
            Button("Open Sample Description") { newDocument(TraverseDocument(text: SampleDescription.text)) }
        }
    }
}

#if DEBUG
/// Debug-only demo hooks for screenshots with synthetic data:
/// `FOUNDRY_DEMO_DOCUMENT=<file.traverse>` opens a document, `FOUNDRY_DEMO_NEW=1` opens an empty one.
final class DemoLauncher: NSObject, NSApplicationDelegate {
    /// Demo and audit launches (any `FOUNDRY_` variable) open a document window directly instead of
    /// the system Open panel, so UI tests audit Traverse's own window.
    private var isDemoLaunch: Bool {
        ProcessInfo.processInfo.environment.keys.contains { $0.hasPrefix("FOUNDRY_") }
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        guard isDemoLaunch else { return }
        UserDefaults.standard.register(defaults: ["NSShowAppCentricOpenPanelInsteadOfUntitledFile": false])
    }

    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool {
        ProcessInfo.processInfo.environment["FOUNDRY_DEMO_DOCUMENT"] == nil
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let env = ProcessInfo.processInfo.environment
        if let appearance = env["FOUNDRY_DEMO_APPEARANCE"] {
            NSApp.appearance = NSAppearance(named: appearance == "dark" ? .darkAqua : .aqua)
        }
        if let path = env["FOUNDRY_DEMO_DOCUMENT"] {
            NSDocumentController.shared.openDocument(withContentsOf: URL(fileURLWithPath: path), display: true) { _, _, _ in }
        } else if env["FOUNDRY_DEMO_NEW"] != nil {
            NSDocumentController.shared.newDocument(nil)
        }
        // `FOUNDRY_DEMO_SIZE=860x540` resizes the document window's content to check the minimum layout.
        if let size = env["FOUNDRY_DEMO_SIZE"]?.split(separator: "x").compactMap({ Double($0) }), size.count == 2 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                for window in NSApp.windows where window.isVisible && window.styleMask.contains(.titled) {
                    var frame = window.frame
                    let content = window.frameRect(forContentRect: NSRect(x: 0, y: 0, width: size[0], height: size[1]))
                    frame.origin.y += frame.height - content.height
                    frame.size = content.size
                    window.setFrame(frame, display: true)
                }
            }
        }
    }
}
#endif
