import Foundation
import CoreGraphics
import Testing
@testable import FoundryDocuments

@Test func readsSyntheticPDF() async throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
    defer { try? FileManager.default.removeItem(at: file) }
    var box = CGRect(x: 0, y: 0, width: 100, height: 100)
    let context = try #require(CGContext(file as CFURL, mediaBox: &box, nil))
    context.beginPDFPage(nil)
    context.endPDFPage()
    context.closePDF()
    let summary = try await PDFInspection().summary(for: file)
    #expect(summary.pageCount == 1)
}
@Test func rejectsMissingPDF() async {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
    await #expect(throws: DocumentError.self) { try await PDFInspection().summary(for: file) }
}
