import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main struct PrintPreflightApp: App {
    var body: some Scene { WindowGroup { PreflightWorkspace().frame(minWidth: 760, minHeight: 500).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "viewfinder", red: 0.189, green: 0.482, blue: 0.55)) } }
}

struct PreflightWorkspace: View {
    @State private var files: [URL] = []
    @State private var findings: [PreflightFinding] = []
    @State private var bleed = 3.0
    @State private var targetWidth = 0.0
    @State private var targetHeight = 0.0
    @State private var checkedCriteria = ""
    @State private var warningsOnly = false
    @State private var importing = false
    @State private var exporting = false
    @State private var report: ExportDocument?
    @State private var busy = false
    @State private var error: String?
    @State private var work: Task<Void, Never>?
    @State private var client = ""
    private let engine = PreflightEngine()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            WorkspaceTitle("Print Preflight", subtitle: "Proofing bench for PDF page geometry")
            ProductNotice("Checks PDF page geometry on this Mac. This does not certify print readiness.")
            HStack {
                Button("Choose PDFs or folders", systemImage: "folder") { importing = true }.disabled(busy)
                Text("\(files.count) selected").foregroundStyle(.foundrySecondary)
                Spacer()
                Text("Minimum bleed")
                TextField("mm", value: $bleed, format: .number).frame(width: 65).disabled(busy)
                    .accessibilityLabel("Minimum bleed in millimetres")
                Text("mm")
                Button("Inspect", systemImage: "doc.text.magnifyingglass") { inspect() }
                    .buttonStyle(.borderedProminent).disabled(busy || files.isEmpty)
                if busy { Button("Cancel") { work?.cancel() } }
            }
            HStack {
                Text("Target trim (optional)")
                TextField("Width", value: $targetWidth, format: .number).frame(width: 72).accessibilityLabel("Target trim width in millimetres")
                Text("×")
                TextField("Height", value: $targetHeight, format: .number).frame(width: 72).accessibilityLabel("Target trim height in millimetres")
                Text("mm • 0 × 0 = any").foregroundStyle(.foundrySecondary)
                Spacer()
                Toggle("Hide informational results", isOn: $warningsOnly)
            }.disabled(busy)
            TextField("Client / job reference (optional)", text: $client).accessibilityLabel("Client or job reference, optional")
            if busy { ProgressView("Inspecting locally…") }
            if findings.isEmpty {
                WorkspaceEmptyState("No findings yet", systemImage: "doc.text.magnifyingglass", detail: "Choose PDFs or a job folder and check effective page boxes against the job specification.")
                    .frame(maxHeight: .infinity)
            } else {
                List(findings.filter { !warningsOnly || $0.level != .info }) { finding in
                    HStack(alignment: .top) {
                        Text(finding.level.rawValue.uppercased()).font(.caption.bold())
                            .foregroundStyle(finding.level == .warning ? Color.orange : Color.secondary)
                            .frame(width: 80, alignment: .leading)
                        VStack(alignment: .leading) {
                            Text(finding.file + (finding.page.map { " • Page \($0)" } ?? "")).font(.headline)
                            Text(finding.message).foregroundStyle(.foundrySecondary)
                        }
                    }
                }
            }
            HStack {
                Text("\(findings.filter { $0.level == .warning }.count) warnings • untested checks require review").foregroundStyle(.foundrySecondary)
                Spacer()
                Button("Export review PDF", systemImage: "square.and.arrow.up") { makeReport() }
                    .disabled(findings.isEmpty || busy)
            }
        }.foundryWorkspace()
        .onChange(of: bleed) { _, _ in if !busy { findings = [] } }
        .onChange(of: targetWidth) { _, _ in if !busy { findings = [] } }
        .onChange(of: targetHeight) { _, _ in if !busy { findings = [] } }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf, .folder], allowsMultipleSelection: true) { result in
            do { files = try result.get(); findings = [] } catch { self.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $exporting, document: report, contentType: .pdf, defaultFilename: "Preflight-Review") { result in
            if case .failure(let failure) = result { error = failure.localizedDescription }
        }
        .alert("Preflight", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
        .onDisappear { work?.cancel() }
    }

    private func inspect() {
        busy = true; findings = []
        let input = files, mm = bleed, w = targetWidth, h = targetHeight
        checkedCriteria = "Minimum bleed: \(mm) mm; target trim: \(w) × \(h) mm (0 × 0 = any)"
        work = Task {
            defer { busy = false }
            do { findings = try await engine.inspect(input, minimumBleedMM: mm, targetWidthMM: w, targetHeightMM: h) }
            catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
    private func makeReport() {
        do {
            let data = try PreflightReviewReport.make(client: client, criteria: checkedCriteria, findings: findings)
            report = ExportDocument(data: data)
            exporting = true
        } catch { self.error = error.localizedDescription }
    }
}
