import SwiftUI
import AppKit
import FoundryMerge
import FoundryUI

@main
struct FormMergeApp: App {
    @State private var model = WorkspaceModel()

    var body: some Scene {
        // One window, one job: a single model never serves two windows.
        Window("Form Merge", id: "collating-table") {
            Workspace(model: model)
                .frame(minWidth: 980, minHeight: 620)
                #if DEBUG
                .task { loadDemoIfRequested() }
                #endif
        }
        .defaultSize(width: 1320, height: 820)
        .commands { MergeCommands(model: model) }
    }
}

#if DEBUG
extension FormMergeApp {
    /// `FOUNDRY_DEMO_TEMPLATE` / `FOUNDRY_DEMO_CSV` load the synthetic demo inputs (Debug builds only).
    @MainActor func loadDemoIfRequested() {
        DebugSnapshot.scheduleIfRequested(after: .seconds(5))
        let env = ProcessInfo.processInfo.environment
        if let path = env["FOUNDRY_DEMO_TEMPLATE"] { model.importChosen(URL(fileURLWithPath: path), as: .template) }
        if let path = env["FOUNDRY_DEMO_CSV"] { model.importChosen(URL(fileURLWithPath: path), as: .csv) }
    }
}
#endif

struct MergeCommands: Commands {
    let model: WorkspaceModel

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("Open Template PDF…") { model.pendingImport = .template }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(model.isRunning)
            Button("Open Spreadsheet (CSV)…") { model.pendingImport = .csv }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(model.isRunning)
            Button("Choose Output Folder…") { model.pendingImport = .folder }
                .keyboardShortcut("o", modifiers: [.command, .option])
                .disabled(model.isRunning)
        }
        CommandMenu("Merge") {
            Button("Previous Row") { model.step(-1) }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(model.previewRow <= 1)
            Button("Next Row") { model.step(1) }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(model.previewRow >= model.rowCount)
            Divider()
            Button("Exclude Rows With Problems") { model.excludeRowsWithProblems() }
                .disabled(model.isRunning || (model.report?.rowsWithErrors.isEmpty ?? true))
            Button("Include All Rows") { model.includeAllRows() }
                .disabled(model.isRunning || model.excludedRows.isEmpty)
            Divider()
            Button("Merge") { model.merge() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(!model.canMerge)
            Button("Cancel Merge") { model.cancel() }
                .keyboardShortcut(".", modifiers: .command)
                .disabled(!model.isRunning)
        }
    }
}

/// Identity colour for the row slug and icon motif only; never used for status.
enum Ink {
    static let accent = Color(nsColor: NSColor(name: "FormMergeInk") { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(srgbRed: 0.94, green: 0.63, blue: 0.48, alpha: 1)
            : NSColor(srgbRed: 0.62, green: 0.27, blue: 0.13, alpha: 1)
    })
}

/// Semantic status presentation: always a symbol plus words, never colour alone.
struct StatusLabel: View {
    enum Kind { case ready, warning, problem, neutral }
    let text: String
    let kind: Kind

    var body: some View {
        // Colour marks the symbol only: green, orange and red text are too faint to read on the light panes.
        Label {
            Text(text).foregroundStyle(kind == .neutral ? AnyShapeStyle(.foundrySecondary) : AnyShapeStyle(.primary))
        } icon: {
            Image(systemName: symbol).foregroundStyle(color)
        }
        .font(.callout)
    }

    private var symbol: String {
        switch kind {
        case .ready: "checkmark.circle"
        case .warning: "exclamationmark.triangle"
        case .problem: "xmark.octagon"
        case .neutral: "circle.dashed"
        }
    }

    private var color: Color {
        switch kind {
        case .ready: .green
        case .warning: .orange
        case .problem: .red
        case .neutral: .secondary
        }
    }
}
