import Foundation
import ObjectiveC
import FoundryCore

/// Fills a template once per CSV row. Runs off the main actor; cancellation is checked between rows.
public enum MergeEngine {
    /// The exact bytes that row `row` would produce, for preview. Values with problems are left out.
    public static func preview(_ plan: MergePlan, row: Int) throws -> Data {
        let resolution = plan.resolve(row: row)
        let doc = try FormFiller.filledDocument(plan.template, values: resolution.values)
        return try FormFiller.output(doc, flatten: plan.settings.flattensOutput)
    }

    /// Writes into `folder` (held under its security scope for the whole run). Never overwrites a file
    /// and never touches the template. Refuses to start while the validation report has errors.
    public static func run(_ plan: MergePlan, into folder: URL,
                           progress: @Sendable (JobProgress) -> Void = { _ in }) async throws -> MergeSummary {
        let report = plan.validate()
        guard report.canMerge else { throw MergeError.notReady(errors: max(1, report.errorCount)) }
        let granted = folder.startAccessingSecurityScopedResource()
        defer { if granted { folder.stopAccessingSecurityScopedResource() } }
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            throw MergeError.folderUnavailable
        }
        switch plan.settings.output {
        case .separateFiles: return runSeparate(plan, folder: folder, progress: progress)
        case .combinedPDF: return try runCombined(plan, folder: folder, progress: progress)
        }
    }

    /// One row's verified output bytes. Each document is created and released inside an autorelease pool.
    static func render(_ plan: MergePlan, row: Int, flatten: Bool) throws -> Data {
        try autoreleasepool {
            let resolution = plan.resolve(row: row)
            if let problem = resolution.issues.first { throw MergeError.outputCheckFailed(problem.message) }
            let doc = try FormFiller.filledDocument(plan.template, values: resolution.values)
            let data = try FormFiller.output(doc, flatten: flatten)
            try OutputCheck.verify(data, template: plan.template, values: resolution.values, flattened: flatten)
            return data
        }
    }

    static func runSeparate(_ plan: MergePlan, folder: URL, progress: (JobProgress) -> Void) -> MergeSummary {
        let rows = plan.includedRows
        let names = plan.fileNames()
        var results: [RowResult] = []
        var cancelled = false
        for (index, row) in rows.enumerated() {
            if Task.isCancelled {
                cancelled = true
                results += rows[index...].map { RowResult(row: $0, outcome: .notRun("cancelled")) }
                break
            }
            do {
                let data = try render(plan, row: row, flatten: plan.settings.flatten)
                let url = try publish(data, base: names[row] ?? "Row \(row)", in: folder)
                results.append(RowResult(row: row, outcome: .written(fileName: url.lastPathComponent)))
            } catch {
                results.append(RowResult(row: row, outcome: .failed(error.localizedDescription)))
            }
            progress(JobProgress(completed: index + 1, total: rows.count))
        }
        return MergeSummary(folder: folder, results: results, combinedFile: nil,
                            wasCancelled: cancelled, flattened: plan.settings.flatten)
    }

    static func runCombined(_ plan: MergePlan, folder: URL, progress: (JobProgress) -> Void) throws -> MergeSummary {
        let rows = plan.includedRows
        let writer = try CombinedWriter(folder: folder)
        var results: [RowResult] = []
        for (index, row) in rows.enumerated() {
            if Task.isCancelled {
                writer.discard()
                let reason = "cancelled; the combined PDF was not saved"
                let all = rows.map { RowResult(row: $0, outcome: .notRun(reason)) }
                return MergeSummary(folder: folder, results: all, combinedFile: nil, wasCancelled: true, flattened: true)
            }
            do {
                let range = try writer.append(try render(plan, row: row, flatten: true))
                results.append(RowResult(row: row, outcome: .combined(firstPage: range.lowerBound, lastPage: range.upperBound)))
            } catch {
                results.append(RowResult(row: row, outcome: .failed(error.localizedDescription)))
            }
            progress(JobProgress(completed: index + 1, total: rows.count))
        }
        guard writer.pageCount > 0 else {
            writer.discard()
            return MergeSummary(folder: folder, results: results, combinedFile: nil, wasCancelled: false, flattened: true)
        }
        let base = FileNaming.sanitize(plan.settings.combinedFileName)
        do {
            let url = try writer.publish(as: base.isEmpty ? "Merged forms" : base, in: folder)
            return MergeSummary(folder: folder, results: results, combinedFile: url, wasCancelled: false, flattened: true)
        } catch {
            let failed = results.map { result in
                result.outcome.succeeded ? RowResult(row: result.row, outcome: .failed(error.localizedDescription)) : result
            }
            return MergeSummary(folder: folder, results: failed, combinedFile: nil, wasCancelled: false, flattened: true)
        }
    }

    /// Publishes with LocalFiles.exportNew (stage, then move without replacing). An existing name gets
    /// " (2)", " (3)" … instead.
    static func publish(_ data: Data, base: String, in folder: URL) throws -> URL {
        for attempt in 1...999 {
            let url = folder.appendingPathComponent(FileNaming.candidate(base, attempt: attempt) + ".pdf")
            if FileManager.default.fileExists(atPath: url.path) { continue }
            do {
                try LocalFiles.exportNew(data, to: url)
                return url
            } catch let error as CocoaError where error.code == .fileWriteFileExists {
                continue
            }
        }
        throw MergeError.noFreeName(base)
    }
}
