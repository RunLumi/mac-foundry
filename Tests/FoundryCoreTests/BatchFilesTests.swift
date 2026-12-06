import Foundation
import Testing
@testable import FoundryCore

@Test func nestedPDFsAndLimits() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    let child = root.appendingPathComponent("nested")
    try FileManager.default.createDirectory(at: child, withIntermediateDirectories: true)
    try Data("fixture".utf8).write(to: root.appendingPathComponent("a.PDF"))
    try Data("fixture".utf8).write(to: child.appendingPathComponent("b.pdf"))
    try Data("fixture".utf8).write(to: child.appendingPathComponent("c.txt"))
    #expect(try BatchFiles.pdfs(in: root).count == 2)
    #expect(throws: BatchFileError.self) { try BatchFiles.pdfs(in: root, maximum: 1) }
    #expect(throws: BatchFileError.self) { try BatchFiles.readBounded(root.appendingPathComponent("a.PDF"), maximum: 2) }
}
