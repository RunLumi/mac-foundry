import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main
struct ReferenceApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup {
            Workspace()
                .frame(minWidth: 640, minHeight: 420).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "doc.text.magnifyingglass", red: 0.33, green: 0.4, blue: 0.47))
        }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

struct Workspace: View {
    @State private var importing = false
    @State private var model = InspectionModel()

    var body: some View {
        Group {
            if model.busy {
                VStack(spacing: 16) {
                    ProgressView("Inspecting locally…")
                    Button("Cancel") { model.cancel() }
                }
            } else if let pageCount = model.pageCount {
                VStack(alignment: .leading, spacing: 16) {
                    WorkspaceTitle("PDF inspection", subtitle: "\(pageCount) pages")
                    Text("First-page OCR").font(.headline)
                    ScrollView {
                        Text(model.recognizedText)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }.foundryWorkspace()
            } else {
                WorkspacePlaceholder(title: "Open a PDF",
                    detail: "Inspect and recognize text on this Mac. Your files are not uploaded.",
                    actionTitle: "Choose PDF") { importing = true }
            }
        }
        .toolbar {
            Button("Open PDF", systemImage: "folder") { importing = true }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(model.busy)
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf]) { model.handle($0) }
        .alert("Could not inspect file", isPresented: Binding(
            get: { model.error != nil }, set: { if !$0 { model.error = nil } }
        )) {
            Button("OK") { model.error = nil }
        } message: { Text(model.error ?? "") }
        .onDisappear { model.cancel() }
    }
}
