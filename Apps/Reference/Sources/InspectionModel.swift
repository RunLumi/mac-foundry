import Foundation
import Observation
import FoundryDocuments

/// The result of inspecting one PDF.
struct PDFInspectionOutcome: Sendable, Equatable {
    let pageCount: Int
    let lines: [String]
}

/// State machine behind the Reference workspace, kept out of the view so it can be unit tested.
@MainActor @Observable final class InspectionModel {
    typealias Inspector = @Sendable (URL) async throws -> PDFInspectionOutcome

    private(set) var busy = false
    private(set) var pageCount: Int?
    private(set) var lines: [String] = []
    var error: String?
    private(set) var work: Task<Void, Never>?
    private let inspector: Inspector

    init(inspector: @escaping Inspector = InspectionModel.inspectWithEngine) { self.inspector = inspector }

    /// Text shown under "First-page OCR".
    var recognizedText: String { lines.isEmpty ? "No text recognized." : lines.joined(separator: "\n") }

    /// Holds the picker's security-scoped grant over both asynchronous engine calls.
    nonisolated static func inspectWithEngine(_ url: URL) async throws -> PDFInspectionOutcome {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        let engine = PDFInspection()
        let summary = try await engine.summary(for: url)
        let recognized = try await engine.recognizeFirstPage(at: url)
        return PDFInspectionOutcome(pageCount: summary.pageCount, lines: recognized)
    }

    func handle(_ selection: Result<URL, Error>) {
        switch selection {
        case .success(let url): inspect(url)
        case .failure(let failure): error = failure.localizedDescription
        }
    }

    func inspect(_ url: URL) {
        busy = true
        pageCount = nil
        lines = []
        let inspector = inspector
        work = Task {
            defer { busy = false }
            do {
                let outcome = try await inspector(url)
                try Task.checkCancellation()
                pageCount = outcome.pageCount
                lines = outcome.lines
            } catch is CancellationError {
                // Cancellation is not a failure.
            } catch let failure {
                if !Task.isCancelled { error = failure.localizedDescription }
            }
        }
    }

    func cancel() { work?.cancel() }
}
