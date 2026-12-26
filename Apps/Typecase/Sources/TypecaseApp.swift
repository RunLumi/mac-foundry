import SwiftUI
import AppKit
import FoundryFonts
import FoundryUI

@main struct TypecaseApp: App {
    @State private var model = LibraryModel()

    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        // One library window: a second window would share and fight over the same session activations.
        Window("Typecase", id: "library") {
            LibraryWindow()
                .environment(model)
                .frame(minWidth: 900, minHeight: 560)
                #if DEBUG
                .task {
                    // `FOUNDRY_DEMO_INPUT` (with `FOUNDRY_STORE_DIR`) scans a demo font folder (Debug builds only).
                    DebugSnapshot.scheduleIfRequested(after: .seconds(6))
                    if let dir = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_INPUT"],
                       ProcessInfo.processInfo.environment["FOUNDRY_STORE_DIR"] != nil {
                        model.addSources([URL(fileURLWithPath: dir)])
                    }
                    await DebugActivationCheck.runIfRequested(model)
                }
                #endif
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
                    model.save()
                    model.stopAccess()
                }
        }
        .defaultSize(width: 1240, height: 780)
        .commands { TypecaseCommands(model: model) }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

struct TypecaseCommands: Commands {
    let model: LibraryModel

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Project") { model.newProjectRequested = true }
                .keyboardShortcut("n")
            Button("Add Fonts or Folders…") { model.importRequested = true }
                .keyboardShortcut("o")
        }
        CommandMenu("Library") {
            Button("Rescan Library") { model.rescanAll() }
                .keyboardShortcut("r")
                .disabled(model.scanning || model.library.sources.isEmpty)
            Button("Stop Scan") { model.cancelScan() }
                .keyboardShortcut(".")
                .disabled(!model.scanning)
            Divider()
            Menu(TypecaseText.addSelectionToProject) {
                ForEach(model.library.projects) { project in
                    Button(project.name) { model.add(Array(model.selectedFaceIDs), to: project.id) }
                }
                if model.library.projects.isEmpty {
                    Button(String(localized: "Create a project first")) {}.disabled(true)
                }
            }
            .disabled(model.selectedFaceIDs.isEmpty)
        }
    }
}

/// Visual identity: the letterpress type case. Printer's-ink magenta is the only brand accent and
/// is never used for licence or activation status, which keep their semantic colours and symbols.
enum CaseStyle {
    static let ink = Color(nsColor: NSColor(name: "TypecaseInk") { appearance in
        appearance.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
            ? NSColor(srgbRed: 0.93, green: 0.55, blue: 0.78, alpha: 1)
            : NSColor(srgbRed: 0.62, green: 0.12, blue: 0.42, alpha: 1)
    })
    /// Warm "case wood" tint for the composing stick and drawer labels, kept subtle.
    static let wood = Color(nsColor: NSColor(name: "TypecaseWood") { appearance in
        appearance.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
            ? NSColor(srgbRed: 0.24, green: 0.20, blue: 0.17, alpha: 1)
            : NSColor(srgbRed: 0.96, green: 0.93, blue: 0.88, alpha: 1)
    })
    static let rule = Color.primary.opacity(0.18)
}

extension CoverageStatus {
    var symbol: String {
        switch self {
        case .covered: "checkmark.seal.fill"
        case .notCovered: "xmark.octagon.fill"
        case .unknown: "questionmark.diamond.fill"
        }
    }
    var tint: Color {
        switch self {
        case .covered: .green
        case .notCovered: .red
        case .unknown: .orange
        }
    }
}

/// Status shown as symbol + word + colour, so it never relies on colour alone.
struct StatusBadge: View {
    let status: CoverageStatus
    var body: some View {
        Label(status.label, systemImage: status.symbol)
            .labelStyle(.titleAndIcon)
            .foregroundStyle(status.tint)
            .fontWeight(.medium)
            .accessibilityLabel(TypecaseText.licenceStatus(status.label))
    }
}
