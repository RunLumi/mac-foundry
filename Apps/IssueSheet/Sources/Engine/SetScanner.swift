import CryptoKit
import Foundation

/// Streaming SHA-256 so a 500 MB drawing set never sits in memory at once.
enum FileFingerprint {
    static func sha256(of url: URL, chunkSize: Int = 1_048_576,
                       onChunk: (Int) -> Void = { _ in }) async throws -> String {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        while true {
            try Task.checkCancellation()
            let chunk = try autoreleasepool { try handle.read(upToCount: chunkSize) }
            guard let chunk, !chunk.isEmpty else { break }
            hasher.update(data: chunk)
            onChunk(chunk.count)
            await Task.yield()
        }
        return hex(hasher.finalize())
    }

    static func sha256(of data: Data) -> String { hex(SHA256.hash(data: data)) }

    private static func hex(_ digest: SHA256.Digest) -> String {
        digest.map { String(format: "%02x", $0) }.joined()
    }
}

/// Collects the files dropped or chosen for an issue and reads them without changing them.
struct SetScanner: Sendable {
    enum Failure: Error, Equatable, LocalizedError {
        case tooManyFiles(limit: Int)

        var errorDescription: String? {
            switch self {
            case .tooManyFiles(let limit): "That is more than \(limit) files. Choose the folder for one issue at a time."
            }
        }
    }

    struct Skipped: Equatable, Sendable {
        let filename: String
        let reason: String
    }

    struct Result: Equatable, Sendable {
        let inputs: [DraftInput]
        let skipped: [Skipped]
    }

    /// Drawing deliverables that commonly travel together on a transmittal.
    static let supportedExtensions: Set<String> = ["pdf", "dwg", "dxf", "ifc", "rvt", "pln", "vwx"]

    var fileLimit = 2_000
    /// Skipped items are listed individually up to this count, then summarised.
    static let skippedListLimit = 200

    func scan(_ urls: [URL]) async throws -> Result {
        var files: [URL] = []
        var skipped: [Skipped] = []
        for url in urls {
            try Task.checkCancellation()
            let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isRegularFileKey])
            if values?.isDirectory == true {
                do {
                    let (found, rejected) = try contents(of: url)
                    files += found
                    skipped += rejected
                } catch let failure as Failure {
                    throw failure
                } catch {
                    skipped.append(Skipped(filename: url.lastPathComponent, reason: "Folder could not be read"))
                }
            } else if values == nil || values?.isRegularFile == true {
                files.append(url) // a missing file is reported below as unreadable
            } else {
                skipped.append(Skipped(filename: url.lastPathComponent, reason: "Not a regular file"))
            }
            if files.count > fileLimit { throw Failure.tooManyFiles(limit: fileLimit) }
        }

        var inputs: [DraftInput] = []
        for file in files {
            try Task.checkCancellation()
            let name = file.lastPathComponent
            guard Self.supportedExtensions.contains(file.pathExtension.lowercased()) else {
                skipped.append(Skipped(filename: name, reason: "Not a drawing file"))
                continue
            }
            do {
                // Size is counted from the bytes actually hashed, so the two always agree.
                var size: Int64 = 0
                let fingerprint = try await FileFingerprint.sha256(of: file) { size += Int64($0) }
                let parsed = SheetNameParser.parse(filename: name)
                inputs.append(DraftInput(filename: name, fingerprint: fingerprint, byteCount: size,
                                         number: parsed?.number, revision: parsed?.revision,
                                         title: parsed?.title ?? "", revisionGuessed: parsed?.revisionGuessed ?? false))
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                skipped.append(Skipped(filename: name, reason: "Could not be read"))
            }
        }
        inputs.sort { $0.filename.localizedStandardCompare($1.filename) == .orderedAscending }
        if skipped.count > Self.skippedListLimit {
            let more = skipped.count - Self.skippedListLimit
            skipped = Array(skipped.prefix(Self.skippedListLimit))
                + [Skipped(filename: "\(more) more", reason: "Not listed individually")]
        }
        return Result(inputs: inputs, skipped: skipped)
    }

    /// One folder level: an issue folder holds the set; subfolders are usually older issues.
    private func contents(of folder: URL) throws -> ([URL], [Skipped]) {
        let items = try FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles])
        var files: [URL] = []
        var skipped: [Skipped] = []
        for item in items.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            let regular = (try? item.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) ?? false
            if regular {
                files.append(item)
            } else {
                skipped.append(Skipped(filename: item.lastPathComponent, reason: "Folder not included"))
            }
            if files.count > fileLimit { throw Failure.tooManyFiles(limit: fileLimit) }
        }
        return (files, skipped)
    }
}
