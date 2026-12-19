import SwiftUI
import AppKit
import FoundryMerge
import FoundryUI

@main
struct FormMergeApp: App {
    @State private var model = WorkspaceModel()

    init() {
        TelemetryRuntime.start()
    }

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
        Settings {
            TelemetrySettingsPane()
        }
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
        CommandGroup(after: .sidebar) {
            Button(model.showsTrays ? "Hide Trays" : "Show Trays") { model.showsTrays.toggle() }
                .keyboardShortcut("i", modifiers: [.command, .option])
            Divider()
            Button("Mapping") { showTray(.mapping) }
                .keyboardShortcut("1", modifiers: .command)
            Button("Rows") { showTray(.rows) }
                .keyboardShortcut("2", modifiers: .command)
            Button("Check") { showTray(.check) }
                .keyboardShortcut("3", modifiers: .command)
            Button("Results") { showTray(.results) }
                .keyboardShortcut("4", modifiers: .command)
        }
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
            Divider()
            Button("Reload Inputs") { model.reloadInputs() }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(!model.canReload)
        }
        CommandMenu("Merge") {
            Button("Previous Row") { model.step(-1) }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(model.previewRow <= 1)
            Button("Next Row") { model.step(1) }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(model.previewRow >= model.rowCount)
            Button("Previous Row With Problem") { model.showPreviousProblemRow() }
                .keyboardShortcut("[", modifiers: [.command, .option])
                .disabled(!model.hasProblemRows)
            Button("Next Row With Problem") { model.showNextProblemRow() }
                .keyboardShortcut("]", modifiers: [.command, .option])
                .disabled(!model.hasProblemRows)
            Button("Copy Row Values") { model.copyRowToPasteboard() }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(!model.canCopyRow)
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

    private func showTray(_ tab: InspectorTab) {
        model.inspectorTab = tab
        model.showsTrays = true
    }
}

/// Identity colour for the row slug and icon motif only; never used for status.
enum Ink {
    typealias RGB = (Double, Double, Double)

    static let lightAccentRGB: RGB = (0.62, 0.27, 0.13)
    static let darkAccentRGB: RGB = (0.94, 0.63, 0.48)
    /// Text drawn on the accent: white on the dark ink in light mode, near-black on the peach ink in dark mode.
    static let lightOnAccentRGB: RGB = (1, 1, 1)
    static let darkOnAccentRGB: RGB = (0.11, 0.07, 0.05)

    static let accent = dynamicColor(light: lightAccentRGB, dark: darkAccentRGB, name: "FormMergeInk")
    static let onAccent = dynamicColor(light: lightOnAccentRGB, dark: darkOnAccentRGB, name: "FormMergeOnInk")

    /// WCAG 2 contrast ratio between two sRGB colours, from 1 to 21.
    static func contrastRatio(_ a: RGB, _ b: RGB) -> Double {
        let luminanceA = relativeLuminance(a), luminanceB = relativeLuminance(b)
        return (max(luminanceA, luminanceB) + 0.05) / (min(luminanceA, luminanceB) + 0.05)
    }

    private static func dynamicColor(light: RGB, dark: RGB, name: String) -> Color {
        Color(nsColor: NSColor(name: name) { appearance in
            let rgb = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: rgb.0, green: rgb.1, blue: rgb.2, alpha: 1)
        })
    }

    private static func relativeLuminance(_ colour: RGB) -> Double {
        func linear(_ channel: Double) -> Double {
            channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(colour.0) + 0.7152 * linear(colour.1) + 0.0722 * linear(colour.2)
    }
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
