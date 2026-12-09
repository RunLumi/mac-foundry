import SwiftUI
import FoundryDocuments
import FoundryUI

/// Runs a preflight inspection. Injected so tests can control timing, failure and cancellation.
typealias PreflightInspector = @Sendable (_ urls: [URL], _ minimumBleedMM: Double, _ targetWidthMM: Double, _ targetHeightMM: Double) async throws -> [PreflightFinding]

extension PreflightFinding {
    var levelLabel: String { level.rawValue.uppercased() }
    var isWarning: Bool { level == .warning }
    var rowTitle: String { file + (page.map { " • Page \($0)" } ?? "") }
}

@MainActor @Observable final class PreflightModel {
    var files: [URL] = []
    var findings: [PreflightFinding] = []
    var bleed = 3.0
    var targetWidth = 0.0
    var targetHeight = 0.0
    var checkedCriteria = ""
    var warningsOnly = false
    var report: ExportDocument?
    var busy = false
    var error: String?
    var client = ""
    private(set) var work: Task<Void, Never>?
    @ObservationIgnored private let inspector: PreflightInspector

    init(inspector: @escaping PreflightInspector = PreflightModel.engineInspector()) { self.inspector = inspector }

    static func engineInspector() -> PreflightInspector {
        let engine = PreflightEngine()
        return { urls, bleed, width, height in
            try await engine.inspect(urls, minimumBleedMM: bleed, targetWidthMM: width, targetHeightMM: height)
        }
    }

    var visibleFindings: [PreflightFinding] { findings.filter { !warningsOnly || $0.level != .info } }
    var warningCount: Int { findings.filter { $0.level == .warning }.count }

    /// Editing the job specification invalidates earlier results, unless an inspection is running.
    func inputChanged() { if !busy { findings = [] } }

    func filesChosen(_ result: Result<[URL], Error>) {
        do { files = try result.get(); findings = [] } catch { self.error = error.localizedDescription }
    }

    func exportFinished(_ result: Result<URL, Error>) {
        if case .failure(let failure) = result { error = failure.localizedDescription }
    }

    func cancel() { work?.cancel() }

    func inspect() {
        busy = true; findings = []
        let input = files, mm = bleed, w = targetWidth, h = targetHeight
        let inspector = self.inspector
        checkedCriteria = "Minimum bleed: \(mm) mm; target trim: \(w) × \(h) mm (0 × 0 = any)"
        work = Task {
            defer { busy = false }
            do { findings = try await inspector(input, mm, w, h) }
            catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }

    /// Builds the review PDF. Returns true when it is ready to export.
    func makeReport() -> Bool {
        do {
            let data = try PreflightReviewReport.make(client: client, criteria: checkedCriteria, findings: findings)
            report = ExportDocument(data: data)
            return true
        } catch { self.error = error.localizedDescription; return false }
    }
}
