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
