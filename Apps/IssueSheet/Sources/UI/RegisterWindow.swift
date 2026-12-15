import SwiftUI
import UniformTypeIdentifiers
import FoundryUI

/// One window per register. The issue sheet fills the window; the inspector holds the next issue.
struct RegisterWindow: View {
    @Binding var document: RegisterDocument
    @State private var session = IssueSession()
    @State private var choosingFiles = false
    @State private var export: PendingExport?
    @State private var dropTargeted = false
    @State private var showInspector = true
    @Environment(\.undoManager) private var undoManager

    private var register: Register { document.register }
    private var lines: [SheetLine] { SheetLine.lines(register: register, draft: session.draft) }

    var body: some View {
        content
            .frame(minWidth: 820, minHeight: 520)
            .navigationSubtitle(subtitle)
            .toolbar { toolbar }
            .inspector(isPresented: $showInspector) {
                Inspector(session: session, register: register, lines: lines, onIssue: issue,
                          onExportTransmittal: { exportTransmittal($0) }, onRetitle: retitle)
                    .inspectorColumnWidth(min: 280, ideal: SheetStyle.inspectorWidth, max: 420)
            }
            .dropDestination(for: URL.self) { urls, _ in
                session.addDrawings(urls)
                return true
            } isTargeted: { dropTargeted = $0 }
            .fileImporter(isPresented: $choosingFiles, allowedContentTypes: [.item, .folder],
                          allowsMultipleSelection: true) { result in
                switch result {
                case .success(let urls): session.addDrawings(urls)
                case .failure(let error): session.errorMessage = error.localizedDescription
                }
            }
            .fileExporter(isPresented: Binding(get: { export != nil }, set: { if !$0 { export = nil } }),
                          document: export?.document, contentType: export?.type ?? .pdf,
                          defaultFilename: export?.filename) { result in
                if case .failure(let error) = result { session.errorMessage = error.localizedDescription }
                export = nil
            }
            .alert("Issue Sheet", isPresented: Binding(get: { session.errorMessage != nil },
                                                       set: { if !$0 { session.errorMessage = nil } })) {
                Button("OK") { session.errorMessage = nil }
            } message: { Text(session.errorMessage ?? "") }
            .onChange(of: document.register) { session.refresh(against: register) }
            .onAppear { let binding = $document; session.currentRegister = { binding.wrappedValue.register } }
            .focusedSceneValue(\.issueSheetActions, actions)
            #if DEBUG
            .task { await loadDemoIfRequested() }
            #endif
    }

    @ViewBuilder private var content: some View {
        if register.sheets.isEmpty && session.draft == nil {
            EmptyRegister(project: projectBinding, reading: session.isReading,
                          targeted: dropTargeted, onAdd: { choosingFiles = true }, onCancel: session.cancelReading)
        } else {
            IssueGrid(register: register, lines: lines, hasDraft: session.draft != nil, selection: $session.selection)
                .overlay(alignment: .bottom) { statusBar }
                .overlay { if dropTargeted { DropHighlight() } }
        }
    }

    @ViewBuilder private var statusBar: some View {
        if session.isReading {
            HStack(spacing: 10) {
                ProgressView().controlSize(.small)
                Text("Reading drawings…")
                Button("Cancel", action: session.cancelReading).keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(.regularMaterial, in: Capsule())
            .padding(12)
        }
    }

    private var subtitle: String {
        let sheets = register.sheets.count, issues = register.issues.count
        return "\(sheets) \(sheets == 1 ? "sheet" : "sheets") · \(issues) \(issues == 1 ? "issue" : "issues")"
    }

    private var projectBinding: Binding<String> {
        // Typing is undone by the text field itself; one register undo step per keystroke would be noise.
        Binding(get: { register.project }, set: { document.register = register.renamingProject($0) })
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            TextField("Project", text: projectBinding, prompt: Text("Project name"))
                .textFieldStyle(.roundedBorder).frame(width: 220)
                .accessibilityLabel("Project name")
        }
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Add Drawings", systemImage: "plus.rectangle.on.folder") { choosingFiles = true }
                .help("Add drawings to the next issue (⇧⌘O)")
                .disabled(session.isReading)
            Menu("Export", systemImage: "square.and.arrow.up") {
                Button("Issue Sheet PDF…", action: exportSheetPDF)
                Button("Issue Sheet CSV…", action: exportSheetCSV)
                Button("Latest Transmittal PDF…") { if let id = register.issues.last?.id { exportTransmittal(id) } }
                    .disabled(register.issues.isEmpty)
            }
            .disabled(register.sheets.isEmpty)
            Button("Inspector", systemImage: "sidebar.trailing") { showInspector.toggle() }
                .help("Show or hide the inspector (⌥⌘I)")
        }
    }

    private var actions: IssueSheetActions {
        var actions = IssueSheetActions()
        let hasSheets = !register.sheets.isEmpty
        if !session.isReading { actions.addDrawings = { choosingFiles = true } }
        if session.draft?.canIssue == true, !session.isReading { actions.issue = { issue() } }
        if session.draft != nil { actions.discard = { session.discardDraft() } }
        if hasSheets {
            actions.exportSheetPDF = { exportSheetPDF() }
            actions.exportSheetCSV = { exportSheetCSV() }
        }
        if let last = register.issues.last?.id { actions.exportTransmittal = { exportTransmittal(last) } }
        actions.toggleInspector = { showInspector.toggle() }
        return actions
    }

    // MARK: Changes (each one undoable)

    private func apply(_ next: Register, _ name: String) {
        Self.apply(next, name, to: $document, undoManager: undoManager)
    }

    /// Sets the register and registers the inverse, which registers its own inverse: undo and redo.
    private static func apply(_ next: Register, _ name: String, to binding: Binding<RegisterDocument>,
                              undoManager: UndoManager?) {
        let previous = binding.wrappedValue.register
        guard next != previous else { return }
        binding.wrappedValue.register = next
        undoManager?.registerUndo(withTarget: UndoTarget.shared) { _ in
            MainActor.assumeIsolated { apply(previous, name, to: binding, undoManager: undoManager) }
        }
        undoManager?.setActionName(name)
    }

    private func issue() {
        if let next = session.issue(from: register) {
            apply(next, "Issue Drawings")
            session.selection = []
        }
    }

    private func retitle(_ number: String, _ title: String) {
        apply(register.retitling(sheet: number, to: title.trimmingCharacters(in: .whitespaces)), "Rename Sheet")
    }

    // MARK: Exports (verified before the save panel appears)

    private func exportSheetPDF() {
        prepare(name: "\(projectName) Issue Sheet", type: .pdf, tokens: register.sheets.map(\.number)) {
            try RegisterExport.issueSheetPDF(register)
        }
    }

    private func exportSheetCSV() {
        export = PendingExport(document: ExportDocument(data: RegisterExport.issueSheetCSVData(register)),
                               type: .commaSeparatedText, filename: "\(projectName) Issue Sheet")
    }

    private func exportTransmittal(_ id: UUID) {
        guard let issue = register.issues.first(where: { $0.id == id }) else { return }
        prepare(name: "\(projectName) Transmittal \(RegisterExport.dateText(issue.date))", type: .pdf,
                tokens: issue.entries.map(\.number)) {
            try RegisterExport.transmittalPDF(register, issueID: id)
        }
    }

    private func prepare(name: String, type: UTType, tokens: [String], make: () throws -> Data) {
        do {
            let data = try make()
            switch ExportVerifier.verify(pdf: data, mustContain: tokens) {
            case .verified:
                export = PendingExport(document: ExportDocument(data: data), type: type, filename: name)
            case .missing(let missing):
                session.errorMessage = "The PDF was not saved: \(missing.count) sheet \(missing.count == 1 ? "number is" : "numbers are") missing from it when read back (\(missing.prefix(3).joined(separator: ", "))). Export CSV instead."
            case .unreadable:
                session.errorMessage = "The PDF was not saved: it could not be read back. Export CSV instead."
            }
        } catch {
            session.errorMessage = error.localizedDescription
        }
    }

    private var projectName: String {
        let trimmed = register.project.trimmingCharacters(in: .whitespaces)
        return (trimmed.isEmpty ? "Untitled" : trimmed).replacingOccurrences(of: "/", with: "-")
    }

    #if DEBUG
    /// `FOUNDRY_DEMO_DRAWINGS=<folder>` stages a synthetic set into the open register (Debug only).
    private func loadDemoIfRequested() async {
        DebugSnapshot.scheduleIfRequested(after: .seconds(4))
        let env = ProcessInfo.processInfo.environment
        if env["FOUNDRY_DEMO_NEW"] == "sample", register.sheets.isEmpty {
            document.register = SampleRegister.make()
            session.selection = ["A-101"]
        }
        if let folder = env["FOUNDRY_DEMO_DRAWINGS"] {
            session.purpose = env["FOUNDRY_DEMO_PURPOSE"] ?? ""
            let binding = $document
            session.currentRegister = { binding.wrappedValue.register }
            session.addDrawings([URL(fileURLWithPath: folder)])
        }
    }
    #endif
}

private struct PendingExport {
    let document: ExportDocument
    let type: UTType
    let filename: String
}

/// Stable undo target; the undo closure restores the document binding it captured.
private final class UndoTarget: Sendable {
    static let shared = UndoTarget()
}

private struct DropHighlight: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(SheetStyle.ink, style: StrokeStyle(lineWidth: 3, dash: [8, 6]))
            .padding(6)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
