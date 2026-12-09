import Testing
import Foundation
import FoundryCore
@testable import FoundryFonts

@Suite struct ScanTests {
    @Test func findsFacesIncludingEveryFaceInACollection() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        try Fixtures.copy(Fixtures.ttf, to: folder)
        try Fixtures.copy(Fixtures.ttc, to: folder, as: "nested/Baghdad.ttc")
        try Data("not a font".utf8).write(to: folder.appendingPathComponent("readme.txt"))
        try Fixtures.copy(Fixtures.ttf, to: folder, as: ".hidden/Andale Mono.ttf")
        try Fixtures.copy(Fixtures.ttf, to: folder, as: "Kit.bundle/Contents/Andale Mono.ttf")

        let report = await FontScanner(maxConcurrent: 2).scan([folder])

        #expect(report.filesFound == 2, "hidden folders and package contents are skipped")
        #expect(report.filesScanned == 2 && !report.cancelled && report.issues.isEmpty)
        let andale = try #require(report.faces.first { $0.postScriptName == "AndaleMono" })
        #expect(andale.familyName == "Andale Mono" && andale.isMonospaced && !andale.isItalic)
        #expect(andale.fileSize == Int64(try Data(contentsOf: Fixtures.ttf).count))
        #expect(andale.sha256.count == 64)
        let baghdad = report.faces.filter { $0.fileExtension == "ttc" }
        #expect(baghdad.count == 2, "a .ttc yields one face per collection entry")
        #expect(Set(baghdad.map(\.faceIndex)) == [0, 1])
        #expect(Set(baghdad.map(\.sha256)).count == 1)
    }

    @Test func reportsCorruptAndMissingFilesWithReasons() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        let bad = folder.appendingPathComponent("Broken.otf")
        try Fixtures.randomBytes(4096).write(to: bad)
        let missing = folder.appendingPathComponent("gone")

        let report = await FontScanner().scan([folder, missing])

        #expect(report.faces.isEmpty)
        let corrupt = try #require(report.issues.first { $0.fileName == "Broken.otf" })
        #expect(corrupt.reason.contains("damaged"))
        #expect(report.issues.contains { $0.filePath == missing.path && $0.reason.contains("no longer exists") })
    }

    @Test func neverModifiesFontFiles() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        let file = try Fixtures.copy(Fixtures.ttc, to: folder)
        let before = try FileDigest.sha256(of: file)
        let modified = try file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
        let report = await FontScanner().scan([file])
        #expect(report.faces.count == 2)
        #expect(try FileDigest.sha256(of: file) == before)
        #expect(try file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate == modified)
    }

    @Test func progressReachesTotal() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        for index in 0..<6 { try Fixtures.copy(Fixtures.ttf, to: folder, as: "copy\(index).ttf") }
        let seen = Recorder<JobProgress>()
        let report = await FontScanner(maxConcurrent: 3).scan([folder]) { seen.append($0) }
        #expect(report.faces.count == 6)
        #expect(seen.values.first == JobProgress(completed: 0, total: 6))
        #expect(seen.values.last == JobProgress(completed: 6, total: 6))
    }

    @Test func cancellationMidScanKeepsOnlyFinishedFiles() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        for index in 0..<120 { try Fixtures.copy(Fixtures.ttf, to: folder, as: "copy\(index).ttf") }
        let scanner = FontScanner(maxConcurrent: 2)
        // The progress callback runs on the scanning task, so cancelling the current task there
        // cancels the scan deterministically after five finished files.
        let report = await Task {
            await scanner.scan([folder]) { progress in
                if progress.completed >= 5 { withUnsafeCurrentTask { $0?.cancel() } }
            }
        }.value
        #expect(report.cancelled)
        #expect(report.filesFound == 120)
        #expect(report.filesScanned >= 5 && report.filesScanned < 120)
        #expect(report.faces.count == report.filesScanned)
        #expect(report.summary.contains("not scanned"))
    }

    @Test func cancellationBeforeStartScansNothing() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        try Fixtures.copy(Fixtures.ttf, to: folder)
        let report = await Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return await FontScanner().scan([folder])
        }.value
        #expect(report.cancelled && report.filesScanned == 0 && report.faces.isEmpty)
    }
}

final class Recorder<Value: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [Value] = []
    func append(_ value: Value) { lock.withLock { storage.append(value) } }
    var values: [Value] { lock.withLock { storage } }
}
