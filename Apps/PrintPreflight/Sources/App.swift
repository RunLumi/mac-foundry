import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main struct PrintPreflightApp: App {
    var body: some Scene { WindowGroup { PreflightWorkspace().frame(minWidth: 760, minHeight: 500) } }
}

struct PreflightWorkspace: View {
    @State private var files: [URL] = []
    @State private var findings: [PreflightFinding] = []
    @State private var bleed = 3.0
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
            Text("Print Preflight").font(.largeTitle.bold())
            ProductNotice("Local PDF geometry preview. This does not certify print readiness.")
            HStack {
                Button("Choose PDFs", systemImage: "folder") { importing = true }.disabled(busy)
                Text("\(files.count) selected").foregroundStyle(.secondary)
                Spacer()
                Text("Minimum bleed")
                TextField("mm", value: $bleed, format: .number).frame(width: 65).disabled(busy)
                Text("mm")
                Button("Inspect", systemImage: "checkmark.magnifyingglass") { inspect() }
                    .buttonStyle(.borderedProminent).disabled(busy || files.isEmpty)
                if busy { Button("Cancel") { work?.cancel() } }
            }
            TextField("Client / job reference (optional)", text: $client)
            if busy { ProgressView("Inspecting locally…") }
            if findings.isEmpty {
                ContentUnavailableView("No findings yet", systemImage: "doc.text.magnifyingglass", description: Text("Choose one or more print PDFs and inspect their effective page boxes."))
                    .frame(maxHeight: .infinity)
            } else {
                List(findings) { finding in
                    HStack(alignment: .top) {
                        Text(finding.level.rawValue.uppercased()).font(.caption.bold())
                            .foregroundStyle(finding.level == .warning ? Color.orange : Color.secondary)
                            .frame(width: 80, alignment: .leading)
                        VStack(alignment: .leading) {
                            Text(finding.file + (finding.page.map { " • Page \($0)" } ?? "")).font(.headline)
                            Text(finding.message).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            HStack {
                Text("\(findings.filter { $0.level == .warning }.count) warnings • untested checks require review").foregroundStyle(.secondary)
                Spacer()
                Button("Export review PDF", systemImage: "square.and.arrow.up") { makeReport() }
                    .disabled(findings.isEmpty || busy)
            }
        }.padding(22)
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf], allowsMultipleSelection: true) { result in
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
        let input = files, mm = bleed
        work = Task {
            defer { busy = false }
            do { findings = try await engine.inspect(input, minimumBleedMM: mm) }
            catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
    private func makeReport() {
        do {
            let lines = ["Job: \(client)", "Geometric review only — NOT print certification.", "Manual printer approval required.", ""] + findings.map(\.line)
            report = ExportDocument(data: try ReportPDF.make(title: "Print Preflight • Review", lines: lines))
            exporting = true
        } catch { self.error = error.localizedDescription }
    }
}
