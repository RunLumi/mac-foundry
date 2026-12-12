import Foundation
import Testing
@testable import FoundryCore

@Test func progressClamps() {
    #expect(JobProgress(completed: 7, total: 4).fraction == 1)
    #expect(JobProgress(completed: 1, total: 0).fraction == 0)
}
@Test func exportNeverReplacesOriginal() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let file = folder.appendingPathComponent("test.txt")
    let original = Data("original".utf8)
    try LocalFiles.exportNew(original, to: file)
    #expect(throws: (any Error).self) { try LocalFiles.exportNew(Data("replacement".utf8), to: file) }
    #expect(try Data(contentsOf: file) == original)
}
/// Copy-based export (CutFast's trimmed video) follows the same rules: no sibling stage, no replacement.
@Test func copyExportStagesOutsideTheDestinationFolderAndNeverReplaces() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let source = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    try Data("clip".utf8).write(to: source)
    defer { try? FileManager.default.removeItem(at: source) }
    let file = folder.appendingPathComponent("Trimmed.mov")
    try LocalFiles.exportNew(copying: source, to: file)
    #expect(try Data(contentsOf: file) == Data("clip".utf8))
    #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path) == ["Trimmed.mov"])
    #expect(throws: (any Error).self) { try LocalFiles.exportNew(copying: source, to: file) }
    #expect(FileManager.default.fileExists(atPath: source.path), "The source is copied, never moved")
}
/// A sandboxed Save panel grants the chosen file only, so the export must not stage beside it.
@Test func exportStagesOutsideTheDestinationFolder() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let file = folder.appendingPathComponent("export.zip")
    try LocalFiles.exportNew(Data("zip".utf8), to: file)
    #expect(try Data(contentsOf: file) == Data("zip".utf8))
    #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path) == ["export.zip"])
}
