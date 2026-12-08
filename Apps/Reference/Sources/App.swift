import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main
struct ReferenceApp: App {
    var body: some Scene {
        WindowGroup {
            Workspace()
                .frame(minWidth: 640, minHeight: 420).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "doc.text.magnifyingglass", red: 0.33, green: 0.4, blue: 0.47))
        }
    }
}

struct Workspace: View {
    @State private var importing = false
    @State private var pageCount: Int?
    @State private var lines: [String] = []
    @State private var error: String?
    @State private var work: Task<Void, Never>?
    @State private var busy = false
    private let engine = PDFInspection()

    var body: some View {
        Group {
            if busy {
                VStack(spacing: 16) {
                    ProgressView("Inspecting locally…")
                    Button("Cancel") { work?.cancel() }
                }
            } else if let pageCount {
                VStack(alignment: .leading, spacing: 16) {
                    WorkspaceTitle("PDF inspection", subtitle: "\(pageCount) pages")
                    Text("First-page OCR").font(.headline)
                    ScrollView {
                        Text(lines.isEmpty ? "No text recognized." : lines.joined(separator: "\n"))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }.foundryWorkspace()
            } else {
                WorkspacePlaceholder(title: "Open a PDF",
                    detail: "Inspect and recognize text on this Mac. No uploads.",
                    actionTitle: "Choose PDF") { importing = true }
            }
        }
        .toolbar {
            Button("Open PDF", systemImage: "folder") { importing = true }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(busy)
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf]) { result in
            switch result {
            case .success(let url): inspect(url)
            case .failure(let failure): error = failure.localizedDescription
            }
        }
        .alert("Could not inspect file", isPresented: Binding(
            get: { error != nil }, set: { if !$0 { error = nil } }
        )) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
        .onDisappear { work?.cancel() }
    }

    @MainActor private func inspect(_ url: URL) {
        busy = true
        pageCount = nil
        lines = []
        work = Task {
            defer { busy = false }
            // Hold the picker grant over both asynchronous operations.
            let granted = url.startAccessingSecurityScopedResource()
            defer { if granted { url.stopAccessingSecurityScopedResource() } }
            do {
                let summary = try await engine.summary(for: url)
                let recognized = try await engine.recognizeFirstPage(at: url)
                try Task.checkCancellation()
                pageCount = summary.pageCount
                lines = recognized
            } catch is CancellationError {
                // Cancellation is not a failure.
            } catch let failure {
                if !Task.isCancelled { error = failure.localizedDescription }
            }
        }
    }
}
