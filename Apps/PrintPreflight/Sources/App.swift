import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main struct PrintPreflightApp: App {
    var body: some Scene { WindowGroup { PreflightWorkspace().frame(minWidth: 760, minHeight: 500).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "viewfinder", red: 0.189, green: 0.482, blue: 0.55)) } }
}

struct PreflightWorkspace: View {
    @State private var model = PreflightModel()
    @State private var importing = false
    @State private var exporting = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            WorkspaceTitle("Print Preflight", subtitle: "Proofing bench for PDF page geometry")
            ProductNotice("Local PDF geometry preview. This does not certify print readiness.")
            HStack {
                Button("Choose PDFs or folders", systemImage: "folder") { importing = true }.disabled(model.busy)
                Text("\(model.files.count) selected").foregroundStyle(.secondary)
                Spacer()
                Text("Minimum bleed")
                TextField("mm", value: $model.bleed, format: .number).frame(width: 65).disabled(model.busy)
                    .accessibilityLabel("Minimum bleed in millimetres")
                Text("mm")
                Button("Inspect", systemImage: "doc.text.magnifyingglass") { model.inspect() }
                    .buttonStyle(.borderedProminent).disabled(model.busy || model.files.isEmpty)
                if model.busy { Button("Cancel") { model.cancel() } }
            }
            HStack {
                Text("Target trim (optional)")
                TextField("Width", value: $model.targetWidth, format: .number).frame(width: 72).accessibilityLabel("Target trim width in millimetres")
                Text("×")
                TextField("Height", value: $model.targetHeight, format: .number).frame(width: 72).accessibilityLabel("Target trim height in millimetres")
                Text("mm • 0 × 0 = any").foregroundStyle(.secondary)
                Spacer()
                Toggle("Hide informational results", isOn: $model.warningsOnly)
            }.disabled(model.busy)
            TextField("Client / job reference (optional)", text: $model.client).accessibilityLabel("Client or job reference, optional")
            if model.busy { ProgressView("Inspecting locally…") }
            if model.findings.isEmpty {
                WorkspaceEmptyState("No findings yet", systemImage: "doc.text.magnifyingglass", detail: "Choose PDFs or a job folder and check effective page boxes against the job specification.")
                    .frame(maxHeight: .infinity)
            } else {
                List(model.visibleFindings) { FindingRow(finding: $0) }
            }
            HStack {
                Text("\(model.warningCount) warnings • untested checks require review").foregroundStyle(.secondary)
                Spacer()
                Button("Export review PDF", systemImage: "square.and.arrow.up") { if model.makeReport() { exporting = true } }
                    .disabled(model.findings.isEmpty || model.busy)
            }
        }.foundryWorkspace()
        .onChange(of: model.bleed) { _, _ in model.inputChanged() }
        .onChange(of: model.targetWidth) { _, _ in model.inputChanged() }
        .onChange(of: model.targetHeight) { _, _ in model.inputChanged() }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf, .folder], allowsMultipleSelection: true) { result in
            model.filesChosen(result)
        }
        .fileExporter(isPresented: $exporting, document: model.report, contentType: .pdf, defaultFilename: "Preflight-Review") { result in
            model.exportFinished(result)
        }
        .alert("Preflight", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
            Button("OK") { model.error = nil }
        } message: { Text(model.error ?? "") }
        .onDisappear { model.cancel() }
    }
}

struct FindingRow: View {
    let finding: PreflightFinding
    var body: some View {
        HStack(alignment: .top) {
            Text(finding.levelLabel).font(.caption.bold())
                .foregroundStyle(finding.isWarning ? Color.orange : Color.secondary)
                .frame(width: 80, alignment: .leading)
            VStack(alignment: .leading) {
                Text(finding.rowTitle).font(.headline)
                Text(finding.message).foregroundStyle(.secondary)
            }
        }
    }
}
