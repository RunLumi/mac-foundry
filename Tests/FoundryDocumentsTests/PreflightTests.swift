import CoreGraphics
import Foundation
import PDFKit
import Testing
@testable import FoundryDocuments

private func writePreflightFixture(
    named name: String,
    media: CGRect? = nil,
    trim: CGRect? = nil,
    bleed: CGRect? = nil,
    in folder: URL
) throws -> URL {
    let url = folder.appendingPathComponent(name)
    let source = try ReportPDF.make(title: "Synthetic geometry fixture", lines: ["Generated test data"])
    guard let document = PDFDocument(data: source), let page = document.page(at: 0) else {
        throw ReportError.cannotCreate
    }
    if let media { page.setBounds(media, for: .mediaBox) }
    if let trim { page.setBounds(trim, for: .trimBox) }
    if let bleed { page.setBounds(bleed, for: .bleedBox) }
    guard let data = document.dataRepresentation() else { throw ReportError.cannotCreate }
    try data.write(to: url, options: .withoutOverwriting)
    return url
}

@Test func preflightComparesEffectiveGeometryToAnExplicitJobProfile() async throws {
    let folder = FileManager.default.temporaryDirectory
        .appendingPathComponent("PrintPreflight-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: folder) }

    let media = CGRect(x: 0, y: 0, width: 612, height: 792)
    let exactTrim = CGRect(x: 56, y: 46, width: 500, height: 700)
    let enoughBleed = CGRect(x: 46, y: 36, width: 520, height: 720)
    let profileWidth = 500 * 25.4 / 72
    let profileHeight = 700 * 25.4 / 72
    let correct = try writePreflightFixture(named: "Correct.pdf", media: media, trim: exactTrim,
                                             bleed: enoughBleed, in: folder)
    let tooLittleBleed = try writePreflightFixture(named: "Low-bleed.pdf", media: media, trim: exactTrim,
                                                    bleed: exactTrim, in: folder)
    let wrongTrim = try writePreflightFixture(named: "Wrong-trim.pdf", media: media,
                                               trim: CGRect(x: 61, y: 46, width: 490, height: 700),
                                               bleed: enoughBleed, in: folder)
    let missingBoxes = try writePreflightFixture(named: "Missing-boxes.pdf", in: folder)

    let urls = [correct, tooLittleBleed, wrongTrim, missingBoxes]
    let originalBytes = try urls.map { try Data(contentsOf: $0) }
    let findings = try await PreflightEngine().inspect(
        urls,
        minimumBleedMM: 3,
        targetWidthMM: profileWidth,
        targetHeightMM: profileHeight
    )
    func rows(for file: String) -> [PreflightFinding] { findings.filter { $0.file == file } }

    #expect(!rows(for: "Correct.pdf").contains { $0.level == .warning })
    #expect(!rows(for: "Correct.pdf").contains { $0.message.contains("not explicit") })
    #expect(rows(for: "Low-bleed.pdf").contains { $0.message.contains("does not extend by 3.0 mm") })
    #expect(rows(for: "Wrong-trim.pdf").contains { $0.message.contains("differs from target") })
    #expect(rows(for: "Missing-boxes.pdf").contains { $0.message.contains("TrimBox not explicit") })
    #expect(rows(for: "Missing-boxes.pdf").contains { $0.message.contains("BleedBox not explicit") })
    #expect(findings.contains { $0.message.contains("NOT CHECKED: actual artwork bleed") })

    await #expect(throws: ReportError.self) {
        try await PreflightEngine().inspect([correct], minimumBleedMM: -1)
    }
    let bytesAfterInspection = try urls.map { try Data(contentsOf: $0) }
    #expect(bytesAfterInspection == originalBytes)
}
