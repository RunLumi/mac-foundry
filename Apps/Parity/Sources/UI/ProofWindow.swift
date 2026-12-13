import AppKit
import SwiftUI
import UniformTypeIdentifiers
import FoundryUI

/// The proof sheet: checks on the left, the flagged segments as a bilingual galley in the middle,
/// and the delivery verdict along the bottom.
struct ProofWindow: View {
    @State private var session = ProofSession()
    @State private var importingFiles = false
    @State private var importingGlossary = false
    @State private var exportDocument: ExportDocument?
    @State private var exportType: UTType = .pdf
    @State private var exportName = ""
    @State private var exporting = false
    @State private var dropTargeted = false
    @State private var preparingExport = false
    @Environment(\.undoManager) private var undoManager

    var body: some View {
        content
            .frame(minWidth: 780, minHeight: 480)
            .navigationTitle(session.title)
            .toolbar { toolbar }
            .onDrop(of: [.fileURL], isTargeted: $dropTargeted) { providers in
                accept(providers)
                return true
            }
            .fileImporter(isPresented: $importingFiles, allowedContentTypes: Self.xliffTypes,
                          allowsMultipleSelection: true) { result in
                switch result {
                case .success(let urls): session.add(urls)
                case .failure(let error): session.report(error, title: "The files could not be opened")
                }
            }
            .fileExporter(isPresented: $exporting, document: exportDocument, contentType: exportType,
                          defaultFilename: exportName) { result in
                if case .failure(let error) = result { session.report(error, title: "The report was not saved") }
                exportDocument = nil
            }
            .alert(session.problem?.title ?? "", isPresented: Binding(
                get: { session.problem != nil }, set: { if !$0 { session.problem = nil } }
            )) {
                Button("OK", role: .cancel) { session.problem = nil }
            } message: {
                Text(session.problem?.message ?? "")
            }
            // A second importer on its own view: two on one view conflict, and toolbar items can move to overflow.
            .background {
                Color.clear.fileImporter(isPresented: $importingGlossary,
                                         allowedContentTypes: [.commaSeparatedText, .tabSeparatedText, .plainText]) { result in
                    switch result {
                    case .success(let url): session.setGlossary(url)
                    case .failure(let error): session.report(error, title: "The glossary could not be opened")
                    }
                }
            }
            .focusedSceneValue(\.parityActions, actions)
            .onAppear { session.undoManager = undoManager }
            .onChange(of: undoManager) { _, manager in session.undoManager = manager }
            .onDisappear { session.close() }
            .task { await runDemoIfRequested() }
    }

    @ViewBuilder private var content: some View {
        if session.sources.isEmpty {
            EmptyProofView(targeted: dropTargeted, addFiles: { importingFiles = true }, openSample: openSample)
        } else {
            NavigationSplitView {
                ChecksColumn(session: session)
                    .navigationSplitViewColumnWidth(min: ParityStyle.sidebarMinWidth, ideal: 250, max: 320)
            } detail: {
                VStack(spacing: 0) {
                    ProofSheet(session: session)
                    Divider()
                    VerdictBar(session: session, export: { exportPDF() })
                }
                .frame(minWidth: ParityStyle.sheetMinWidth)
                .overlay {
                    if dropTargeted {
                        RoundedRectangle(cornerRadius: 10).strokeBorder(ParityStyle.accent, lineWidth: 3).padding(6)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Add Files…", systemImage: "plus") { importingFiles = true }
                .help("Add bilingual XLIFF files (⌘O)")
            glossaryMenu
            Button("Check Again", systemImage: "arrow.clockwise") { session.recheck() }
                .help("Read the files again after fixing them in your CAT tool (⌘R)")
                .disabled(session.sources.isEmpty || session.isChecking)
            Menu("Export", systemImage: "square.and.arrow.up") {
                Button("QA Report (PDF)…") { exportPDF() }
                Button("Findings (CSV)…") { exportCSV() }
            }
            .help("Export the QA report")
            .disabled(session.result == nil)
        }
    }

    private var glossaryMenu: some View {
        Menu {
            Button("Choose Glossary…") { importingGlossary = true }
            if session.glossary != nil {
                Button("Remove Glossary") { session.clearGlossary() }
            }
        } label: {
            Label(session.glossary.map { "Glossary: \($0.name)" } ?? "Glossary", systemImage: "character.book.closed")
        }
        .help(session.glossary.map { "\($0.entries.count) required terms from \($0.name) (⇧⌘G)" }
              ?? "Choose a CSV of required terms (⇧⌘G)")
    }

    // MARK: Actions

    private var actions: ParityActions {
        let hasResult = session.result != nil
        let hasSelection = session.selectedFinding != nil
        return ParityActions(
            addFiles: { importingFiles = true },
            chooseGlossary: { importingGlossary = true },
            recheck: session.sources.isEmpty ? nil : { session.recheck() },
            exportPDF: hasResult ? { exportPDF() } : nil,
            exportCSV: hasResult ? { exportCSV() } : nil,
            nextFinding: hasResult ? { session.selectNext() } : nil,
            previousFinding: hasResult ? { session.selectPrevious() } : nil,
            toggleNotAnError: hasSelection ? { if let id = session.selection { session.toggleDismissed(id) } } : nil,
            copySegmentID: hasSelection ? { copySegmentID() } : nil,
            openSample: openSample
        )
    }

    private func openSample() {
        if let glossary = SampleProject.glossary { session.setGlossary(glossary) }
        session.add(SampleProject.files)
    }

    private func copySegmentID() {
        guard let finding = session.selectedFinding else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(finding.segment.label, forType: .string)
    }

    /// Builds and verifies the PDF off the main thread, then opens the save panel.
    private func exportPDF() {
        guard let report = session.report, !preparingExport else { return }
        preparingExport = true
        let name = baseName + " QA report.pdf"
        Task {
            let outcome = await Task.detached(priority: .userInitiated) { Result { try report.pdf() } }.value
            preparingExport = false
            switch outcome {
            case .success(let data):
                exportDocument = ExportDocument(data: data)
                exportType = .pdf
                exportName = name
                exporting = true
            case .failure(let error):
                session.report(error, title: "The report was not saved")
            }
        }
    }

    private func exportCSV() {
        guard let report = session.report else { return }
        exportDocument = ExportDocument(data: report.csv())
        exportType = .commaSeparatedText
        exportName = baseName + " findings.csv"
        exporting = true
    }

    private var baseName: String {
        session.sources.first.map { $0.deletingPathExtension().lastPathComponent } ?? "Parity"
    }

    private func accept(_ providers: [NSItemProvider]) {
        Task { @MainActor in
            var urls: [URL] = []
            for provider in providers {
                if let url = try? await provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier) as? Data,
                   let fileURL = URL(dataRepresentation: url, relativeTo: nil) {
                    urls.append(fileURL)
                }
            }
            guard !urls.isEmpty else { return }
            let glossaries = urls.filter { ["csv", "tsv", "txt"].contains($0.pathExtension.lowercased()) }
            if let glossary = glossaries.first { session.setGlossary(glossary) }
            let files = urls.filter { !glossaries.contains($0) }
            if !files.isEmpty { session.add(files) }
        }
    }

    static let xliffTypes: [UTType] = ["xlf", "xliff", "sdlxliff", "mqxliff", "mxliff", "txlf"].compactMap {
        UTType(filenameExtension: $0)
    } + [.xml]

    // MARK: Debug demo

    private func runDemoIfRequested() async {
        #if DEBUG
        let env = ProcessInfo.processInfo.environment
        // Schedule first, so a requested window size applies before the findings are laid out.
        DebugSnapshot.scheduleIfRequested(after: .seconds(3))
        if let glossary = env["FOUNDRY_DEMO_GLOSSARY"] { session.setGlossary(URL(fileURLWithPath: glossary)) }
        if let files = env["FOUNDRY_DEMO_FILES"] {
            await session.add(files.split(separator: ":").map { URL(fileURLWithPath: String($0)) })?.value
            if env["FOUNDRY_DEMO_DISMISS"] != nil, let first = session.findings.first(where: { $0.kind == .sameAsSource }) {
                session.toggleDismissed(first.id)
            }
            if let kind = env["FOUNDRY_DEMO_FILTER"].flatMap(CheckKind.init(rawValue:)) { session.filter = .kind(kind) }
            if env["FOUNDRY_DEMO_SELECT"] != nil { session.selectNext() }
        }
        #endif
    }
}
