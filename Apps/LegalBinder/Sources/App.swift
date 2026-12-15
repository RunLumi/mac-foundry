import FoundryCore
import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main struct LegalBinderApp: App {
    @State private var model = BinderModel()

    var body: some Scene {
        Window("Legal Binder", id: "case-desk") {
            CaseDesk(model: model).frame(minWidth: 800, minHeight: 560)
        }
        .defaultSize(width: 1200, height: 780)
        .commands { BinderCommands(model: model) }
        Window("Visual Masking Lab", id: "mask-lab") { MaskWorkspace().frame(minWidth: 800, minHeight: 650) }
    }
}

struct BinderCommands: Commands {
    let model: BinderModel
    @FocusedValue(\.addExhibits) private var addExhibits

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("Add Exhibits…") { addExhibits?() }.keyboardShortcut("o").disabled(model.busy)
        }
        CommandMenu("Binder") {
            Button("Move Exhibit Up") { model.moveSelected(by: -1) }
                .keyboardShortcut(.upArrow, modifiers: [.command, .option]).disabled(model.busy)
            Button("Move Exhibit Down") { model.moveSelected(by: 1) }
                .keyboardShortcut(.downArrow, modifiers: [.command, .option]).disabled(model.busy)
            Divider()
            Button("Scan Text") { model.scan() }.keyboardShortcut("r").disabled(model.busy || model.exhibits.isEmpty)
            Button("Next Finding") { model.step(finding: 1) }.keyboardShortcut("]").disabled(model.findings.isEmpty)
            Button("Previous Finding") { model.step(finding: -1) }.keyboardShortcut("[").disabled(model.findings.isEmpty)
            Button(reviewToggleTitle) {
                model.toggleCurrentReviewed()
            }
                .keyboardShortcut(.return, modifiers: .command).disabled(model.busy || model.currentFinding == nil)
            Button("Mark Reviewed and Show Next") { model.reviewCurrentAndAdvance() }
                .keyboardShortcut(.return, modifiers: [.command, .shift]).disabled(model.busy || model.currentFinding == nil)
            Divider()
            Button("Build Exhibit PDF…") { model.build() }.keyboardShortcut("b").disabled(!model.canBuild)
        }
    }

    /// Shown for the finding on the current page; the title follows the review state.
    private var reviewToggleTitle: String {
        let isReviewed = model.currentFinding.map { model.reviewed.contains($0.id) } == true
        return isReviewed ? String(localized: "Mark Not Reviewed") : String(localized: "Mark Reviewed")
    }
}

struct AddExhibitsKey: FocusedValueKey { typealias Value = () -> Void }
extension FocusedValues {
    var addExhibits: (() -> Void)? {
        get { self[AddExhibitsKey.self] }
        set { self[AddExhibitsKey.self] = newValue }
    }
}

/// The Case Desk: exhibit navigator → evidence canvas → review ledger and export plan.
struct CaseDesk: View {
    @Bindable var model: BinderModel
    @Environment(\.openWindow) private var openWindow
    @Environment(\.undoManager) private var undoManager
    @State private var importing = false
    @State private var showLedger = true

    var body: some View {
        NavigationSplitView {
            ExhibitNavigator(model: model).navigationSplitViewColumnWidth(min: 220, ideal: 260, max: 340)
        } detail: {
            HSplitView {
                EvidenceCanvas(model: model).frame(minWidth: 360)
                if showLedger { ReviewLedger(model: model).frame(minWidth: 280, idealWidth: 310, maxWidth: 380) }
            }
        }
        .navigationTitle(model.exhibits.isEmpty ? String(localized: "Legal Binder")
                         : String(localized: "Legal Binder — \(LocalizedCount.exhibits(model.exhibits.count))"))
        .toolbar { toolbar }
        .onAppear { model.undoManager = undoManager }
        .onChange(of: undoManager) { _, new in model.undoManager = new }
        .focusedSceneValue(\.addExhibits) { importing = true }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf], allowsMultipleSelection: true) { result in
            model.importFinished(result)
        }
        .fileExporter(isPresented: $model.exporting, document: model.output, contentType: .pdf,
                      defaultFilename: "\(model.prefix) Exhibit Binder - UNREDACTED.pdf") { result in
            model.exportFinished(result)
        }
        .alert("Legal Binder", isPresented: $model.errorShown) {
            Button("OK") { model.error = nil }
        } message: { Text(model.error ?? "") }
        #if DEBUG
        .task { loadDemoIfRequested() }
        #endif
    }

    #if DEBUG
    /// `FOUNDRY_DEMO_INPUT=<folder of PDFs>` loads and scans the synthetic demo set (Debug builds only).
    private func loadDemoIfRequested() {
        DebugSnapshot.scheduleIfRequested(after: .seconds(4))
        guard let dir = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_INPUT"] else { return }
        model.loadDemo(from: dir)
    }
    #endif

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItemGroup {
            Button("Add Exhibits", systemImage: "folder.badge.plus") { importing = true }.disabled(model.busy)
            Button("Scan Text", systemImage: "text.magnifyingglass") { model.scan() }
                .disabled(model.busy || model.exhibits.isEmpty)
            if model.busy {
                ProgressView().controlSize(.small)
                Button("Cancel", systemImage: "xmark.circle") { model.cancel() }
            }
            Button("Visual Masking Lab", systemImage: "eye.slash") { openWindow(id: "mask-lab") }
            Toggle(isOn: $showLedger) { Label("Review Ledger", systemImage: "sidebar.trailing") }
        }
    }
}
