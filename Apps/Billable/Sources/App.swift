import SwiftUI
import FoundryUI
import FoundryInvoice

@main struct BillableApp: App {
    @State private var model = BillableModel()

    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        Window("Billable", id: "ledger-desk") {
            LedgerDesk(model: model)
                .frame(minWidth: 980, minHeight: 560)
                #if DEBUG
                .task { await loadDemoIfRequested() }
                #endif
        }
        .defaultSize(width: 1280, height: 780)
        .commands { BillableCommands(model: model) }

        Settings {
            SettingsView(model: model)
        }
    }
}

struct BillableCommands: Commands {
    let model: BillableModel

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("Import Time Export…") { model.requestImport = true }
                .keyboardShortcut("o", modifiers: .command)
        }
        CommandGroup(before: .textEditing) {
            // Listed before the standard Find submenu so ⌘F reaches the journal's search field first.
            Button("Find Entries…") { model.findEntries() }
                .keyboardShortcut("f", modifiers: .command)
                .disabled(!model.canFindEntries)
        }
        CommandGroup(after: .sidebar) {
            Button("Next Client") { model.selectAdjacentClient(offset: 1) }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(!model.canSelectNextClient)
            Button("Previous Client") { model.selectAdjacentClient(offset: -1) }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(!model.canSelectPreviousClient)
        }
        CommandMenu("Entries") {
            Button("Include Selected") { model.includeSelected() }
                .disabled(!model.hasVisibleSelection)
            Button("Exclude Selected") { model.excludeSelected() }
                .disabled(!model.hasVisibleSelection)
            Button("Toggle Selected") { model.toggleSelected() }
                .keyboardShortcut("t", modifiers: [.command, .option])
                .disabled(!model.hasVisibleSelection)
            Divider()
            Button("Include All") { model.includeAllVisible() }
                .keyboardShortcut("a", modifiers: [.command, .option])
                .disabled(!model.hasVisibleEntries)
            Button("Exclude Already Billed") { model.excludeBilledVisible() }
                .keyboardShortcut("b", modifiers: [.command, .shift])
                .disabled(!model.hasBilledVisible)
        }
        CommandMenu("Invoice") {
            Button("Issue Invoice…") { model.issuing = true }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(!model.canIssue)
            Divider()
            Button("Export Lines as CSV…") { model.exportLines() }
                .disabled(model.lastIssuedNumber == nil)
            Button("Export JSON Snapshot…") { model.exportSnapshot() }
                .disabled(model.lastIssuedNumber == nil)
            Button("Show Issued PDF in Finder") { model.revealSavedPDF() }
                .keyboardShortcut("r", modifiers: [.command, .option])
                .disabled(!model.canRevealSavedPDF)
        }
    }
}

#if DEBUG
extension BillableApp {
    /// `FOUNDRY_DEMO_INPUT=<time export CSV>` with `FOUNDRY_STORE_DIR` imports a synthetic export;
    /// `FOUNDRY_DEMO_ACCEPT=1` also accepts the detected mapping (Debug builds only).
    @MainActor func loadDemoIfRequested() async {
        DebugSnapshot.scheduleIfRequested(after: .seconds(6))
        let env = ProcessInfo.processInfo.environment
        guard let path = env["FOUNDRY_DEMO_INPUT"], env["FOUNDRY_STORE_DIR"] != nil else { return }
        model.read(URL(fileURLWithPath: path))
        guard env["FOUNDRY_DEMO_ACCEPT"] == "1" else { return }
        try? await Task.sleep(for: .seconds(2))
        if let pending = model.pending, case .success(let result) = model.preview(pending) {
            model.accept(result, from: pending)
        }
    }
}
#endif
