import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main struct LegalBinderApp: App {
    var body: some Scene {
        WindowGroup { BinderWorkspace().frame(minWidth: 800, minHeight: 520) }
        Window("Visual Masking Lab", id: "mask-lab") { MaskWorkspace().frame(minWidth: 800, minHeight: 650) }
    }
}
struct BinderWorkspace: View {
    @Environment(\.openWindow) private var openWindow
    @State private var files: [URL] = []
    @State private var scans: [ExhibitScan] = []
    @State private var prefix = "EX-"
    @State private var start = 1
    @State private var labelExhibits = true
    @State private var includeIndex = true
    @State private var importing = false
    @State private var exporting = false
    @State private var report: ExportDocument?
    @State private var busy = false
    @State private var reviewed = false
    @State private var error: String?
    @State private var work: Task<Void, Never>?
    private let engine = ExhibitEngine()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Legal Binder").font(.largeTitle.bold())
            ProductNotice("Exhibit assembly only. Output is NOT redacted. Review every page before filing or disclosure.")
            HStack {
                Button("Add PDFs", systemImage: "folder.badge.plus") { importing = true }.disabled(busy)
                Button("Visual masking lab", systemImage: "eye.slash") { openWindow(id: "mask-lab") }
                Button("Clear") { files = []; invalidate() }.disabled(busy || files.isEmpty)
                Spacer()
                Button("Scan text") { runScan() }.disabled(busy || files.isEmpty)
                if busy { Button("Cancel") { work?.cancel() } }
            }
            if files.isEmpty {
                ContentUnavailableView("Create an exhibit binder", systemImage: "books.vertical", description: Text("Add PDFs, set their order and review possible sensitive content."))
                    .frame(maxHeight: .infinity)
            } else {
                List {
                    ForEach(Array(files.enumerated()), id: \.offset) { index, url in
                        HStack {
                            Text(String(index + 1)).monospacedDigit().foregroundStyle(.secondary)
                            VStack(alignment: .leading) {
                                Text(url.lastPathComponent).lineLimit(1)
                                if scans.indices.contains(index) {
                                    let scan = scans[index]
                                    Text("\(scan.pages) pages • possible identifiers: \(scan.possibleSensitivePages.map(String.init).joined(separator: ", ")) • no text: \(scan.noTextPages.map(String.init).joined(separator: ", "))")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Button("Up", systemImage: "chevron.up") {
                                files.swapAt(index, index - 1); invalidate()
                            }.labelStyle(.iconOnly).disabled(index == 0 || busy)
                            Button("Down", systemImage: "chevron.down") {
                                files.swapAt(index, index + 1); invalidate()
                            }.labelStyle(.iconOnly).disabled(index == files.count - 1 || busy)
                            Button("Remove", systemImage: "minus.circle") {
                                files.remove(at: index); invalidate()
                            }.labelStyle(.iconOnly).disabled(busy)
                        }
                    }
                }
            }
            if busy { ProgressView("Processing locally…") }
            HStack {
                Text("Bates prefix")
                TextField("Prefix", text: $prefix).frame(width: 110)
                Text("Start")
                TextField("Start", value: $start, format: .number).frame(width: 100)
                Toggle("Stamp Exhibit A, B, C…", isOn: $labelExhibits).onChange(of: labelExhibits) { report = nil }
                Toggle("Index page", isOn: $includeIndex).onChange(of: includeIndex) { report = nil }
                Spacer()
                Text("\(scans.reduce(0) { $0 + $1.pages }) scanned pages").foregroundStyle(.secondary)
            }.disabled(busy)
            Toggle("I understand text flags are incomplete, scanned pages need OCR, and output is not redacted.", isOn: $reviewed)
                .disabled(busy || scans.isEmpty)
            HStack {
                ProductNotice("Page graphics are reconstructed; interactive forms, annotations, signatures and links may be lost.")
                Spacer()
                Button("Build exhibit PDF", systemImage: "doc.on.doc") { build() }
                    .buttonStyle(.borderedProminent).disabled(busy || !reviewed || scans.isEmpty)
            }
        }.padding(22)
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf], allowsMultipleSelection: true) { result in
            do { files += try result.get(); invalidate() } catch { self.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $exporting, document: report, contentType: .pdf, defaultFilename: "Exhibit-Binder-UNREDACTED") { result in
            if case .failure(let failure) = result { error = failure.localizedDescription }
            report = nil
        }
        .alert("Legal Binder", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
        .onDisappear { work?.cancel() }
    }
    private func invalidate() { scans = []; reviewed = false; report = nil }
    private func runScan() {
        invalidate(); busy = true
        let input = files
        work = Task {
            defer { busy = false }
            do { scans = try await engine.scan(input) }
            catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
    private func build() {
        busy = true
        let input = files, p = prefix, n = start
        let options = BinderOptions(labelExhibits: labelExhibits, includeIndex: includeIndex)
        work = Task {
            defer { busy = false }
            do {
                report = ExportDocument(data: try await engine.build(input, prefix: p, start: n, options: options))
                try Task.checkCancellation()
                exporting = true
            } catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
}
