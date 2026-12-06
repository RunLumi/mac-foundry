import Testing
import Foundation
import CoreGraphics
@testable import FoundryDocuments

@Test func bleedGeometry() {
    let trim = CGRect(x: 10, y: 10, width: 100, height: 100)
    #expect(BleedCheck.meets(trim: trim, bleed: trim.insetBy(dx: -9, dy: -9), requiredPoints: 8))
    #expect(!BleedCheck.meets(trim: trim, bleed: trim, requiredPoints: 8))
}
@Test func batesNumbers() {
    #expect(BatesNumber.format(prefix: "CASE-", number: 42) == "CASE-000042")
}
@Test func reportProducesPDF() throws {
    let data = try ReportPDF.make(title: "Synthetic report", lines: ["Test finding"])
    #expect(data.starts(with: Data("%PDF".utf8)))
}
