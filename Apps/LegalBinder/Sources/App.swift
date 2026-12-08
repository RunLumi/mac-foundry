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
            Divider()
            Button("Build Exhibit PDF…") { model.build() }.keyboardShortcut("b").disabled(!model.canBuild)
        }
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
        .navigationTitle(model.exhibits.isEmpty ? "Legal Binder" : "Legal Binder — \(counted(model.exhibits.count, "exhibit"))")
        .toolbar { toolbar }
        .focusedSceneValue(\.addExhibits) { importing = true }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf], allowsMultipleSelection: true) { result in
            do { model.add(try result.get()) } catch { model.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $model.exporting, document: model.output, contentType: .pdf,
                      defaultFilename: "\(model.prefix) Exhibit Binder - UNREDACTED") { result in
            if case .failure(let failure) = result { model.error = failure.localizedDescription }
            model.invalidateOutput()
        }
        .alert("Legal Binder", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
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
        guard let dir = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_INPUT"],
              let names = try? FileManager.default.contentsOfDirectory(atPath: dir) else { return }
        model.add(names.filter { $0.hasSuffix(".pdf") && !$0.contains("Binder") }.sorted()
            .map { URL(fileURLWithPath: dir).appendingPathComponent($0) })
        model.prefix = "SMITH"
        model.scan()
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
