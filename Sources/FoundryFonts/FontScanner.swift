import Foundation
import FoundryCore

/// Scans folders and files for fonts with bounded parallelism. Cancelling the calling task stops
/// new work; the report then contains only finished files and says how many were not scanned.
public struct FontScanner: Sendable {
    public let maxConcurrent: Int

    public init(maxConcurrent: Int = max(2, min(8, ProcessInfo.processInfo.activeProcessorCount))) {
        self.maxConcurrent = max(1, maxConcurrent)
    }

    enum FileOutcome: Sendable {
        case faces([FontFace])
        case issue(ScanIssue)
        case skipped
    }

    public func scan(_ roots: [URL], progress: @escaping @Sendable (JobProgress) -> Void = { _ in }) async -> ScanReport {
        let access = roots.map { ($0, $0.startAccessingSecurityScopedResource()) }
        defer { for (url, granted) in access where granted { url.stopAccessingSecurityScopedResource() } }
        let listing = FontFileFinder.find(in: roots)
        return await scanFiles(listing.files, initialIssues: listing.issues, progress: progress)
    }

    func scanFiles(_ files: [URL], initialIssues: [ScanIssue],
                   progress: @escaping @Sendable (JobProgress) -> Void) async -> ScanReport {
        let total = files.count
        let stride = max(1, total / 200)
        progress(JobProgress(completed: 0, total: total))
        var faces: [FontFace] = [], issues = initialIssues
        var scanned = 0, finished = 0, next = 0
        var cancelled = Task.isCancelled
        await withTaskGroup(of: FileOutcome.self) { group in
            while next < min(maxConcurrent, total), !cancelled {
                let file = files[next]; next += 1
                group.addTask { Self.read(file) }
            }
            for await outcome in group {
                finished += 1
                switch outcome {
                case .faces(let found): faces += found; scanned += 1
                case .issue(let issue): issues.append(issue); scanned += 1
                case .skipped: break
                }
                if finished % stride == 0 { progress(JobProgress(completed: scanned, total: total)) }
                if Task.isCancelled { cancelled = true; group.cancelAll(); continue }
                if next < total {
                    let file = files[next]; next += 1
                    group.addTask { Self.read(file) }
                }
            }
        }
        progress(JobProgress(completed: scanned, total: total))
        faces.sort(by: FontOrdering.libraryOrder)
        return ScanReport(faces: faces, issues: issues, filesFound: total, filesScanned: scanned,
                          cancelled: cancelled || scanned < total)
    }

    static func read(_ url: URL) -> FileOutcome {
        if Task.isCancelled { return .skipped }
        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize).map(Int64.init) ?? 0
        let descriptors = FontMetadataReader.descriptors(for: url)
        guard !descriptors.isEmpty else {
            let reason = FileManager.default.isReadableFile(atPath: url.path)
                ? "No readable font faces. The file is damaged or not a font CoreText supports."
                : "Cannot read this file. Check permissions or add its folder again."
            return .issue(ScanIssue(filePath: url.path, reason: reason))
        }
        let digest: String
        do { digest = try FileDigest.sha256(of: url) } catch is CancellationError {
            return .skipped
        } catch {
            return .issue(ScanIssue(filePath: url.path, reason: "Could not read the file to fingerprint it: \(error.localizedDescription)"))
        }
        let faces = descriptors.enumerated().map { index, descriptor in
            FontMetadataReader.face(from: descriptor, path: url.path, index: index, fileSize: size, sha256: digest)
        }
        return .faces(faces)
    }
}

public enum FontOrdering {
    /// Family, then weight, width, upright before italic, then file and face index.
    @Sendable public static func libraryOrder(_ a: FontFace, _ b: FontFace) -> Bool {
        let family = a.familyName.localizedStandardCompare(b.familyName)
        if family != .orderedSame { return family == .orderedAscending }
        if a.weight != b.weight { return a.weight < b.weight }
        if a.width != b.width { return a.width < b.width }
        if a.isItalic != b.isItalic { return !a.isItalic }
        if a.filePath != b.filePath { return a.filePath < b.filePath }
        return a.faceIndex < b.faceIndex
    }
}
