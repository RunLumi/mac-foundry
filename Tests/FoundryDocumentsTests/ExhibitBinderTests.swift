import Testing
import Foundation
import CoreGraphics
import CryptoKit
import PDFKit
@testable import FoundryDocuments

/// Synthetic exhibit set used by the Bates demo (strategy/validation/bates-exhibit-binder.md).
/// No real case material: every name and figure is invented.
enum SyntheticExhibits {
    struct Spec {
        let name: String
        let pages: [CGSize]
        var textless = false
    }

    static let letter = CGSize(width: 612, height: 792)
    static let landscape = CGSize(width: 792, height: 612)
    static let legal = CGSize(width: 612, height: 1008)
    static let a4 = CGSize(width: 595, height: 842)

    static let demo: [Spec] = [
        Spec(name: "01 Complaint", pages: [letter, letter, letter]),
        Spec(name: "02 Engagement letter", pages: [letter, letter]),
        Spec(name: "03 Invoice 2026-114", pages: [letter]),
        Spec(name: "04 Site photo (scanned)", pages: [letter], textless: true),
        Spec(name: "05 Delivery schedule", pages: [landscape, landscape]),
        Spec(name: "06 Email thread", pages: [letter, letter, letter, letter]),
        Spec(name: "07 Supplier contract", pages: [legal, legal, legal]),
        Spec(name: "08 Bank confirmation", pages: [a4]),
        Spec(name: "09 Meeting notes", pages: [letter, letter]),
        Spec(name: "10 Expert summary", pages: [letter, letter, letter]),
        Spec(name: "11 Change order", pages: [letter]),
        Spec(name: "12 Payment demand", pages: [letter, letter]),
    ]

    static func write(_ spec: Spec, to folder: URL) throws -> URL {
        let url = folder.appendingPathComponent(spec.name + ".pdf")
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: letter)
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { throw ReportError.cannotCreate }
        for (index, size) in spec.pages.enumerated() {
            var page = CGRect(origin: .zero, size: size)
            context.beginPDFPage([kCGPDFContextMediaBox: Data(bytes: &page, count: MemoryLayout<CGRect>.size)] as CFDictionary)
            context.setStrokeColor(gray: 0.6, alpha: 1)
            context.stroke(page.insetBy(dx: 20, dy: 20))
            if spec.textless {
                context.setFillColor(gray: 0.75, alpha: 1)
                context.fill(page.insetBy(dx: 80, dy: 120))
            } else {
                PDFDrawing.text("SYNTHETIC — \(spec.name)", at: CGPoint(x: 48, y: size.height - 70), size: 16, in: context)
                PDFDrawing.text("Page \(index + 1) of \(spec.pages.count). Fictitious matter Smith v. Example Supplies.",
                                at: CGPoint(x: 48, y: size.height - 100), size: 11, in: context)
            }
            context.endPDFPage()
        }
        context.closePDF()
        try (data as Data).write(to: url, options: .withoutOverwriting)
        return url
    }

    static func folder(_ specs: [Spec]) throws -> (URL, [URL]) {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("exhibits-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return (folder, try specs.map { try write($0, to: folder) })
    }
}

private func text(_ doc: PDFDocument, _ page: Int) -> String { doc.page(at: page)?.string ?? "" }
private func digest(_ url: URL) throws -> String { SHA256.hash(data: try Data(contentsOf: url)).description }

@Test func exhibitLabelsAreSpreadsheetStyle() {
    #expect([0, 1, 25, 26, 27, 51, 52, 701, 702].map(ExhibitLabel.letters) ==
            ["A", "B", "Z", "AA", "AB", "AZ", "BA", "ZZ", "AAA"])
}

@Test func rangesAreContinuousFromStart() {
    let ranges = ExhibitRange.plan(names: ["a", "b", "c"], pageCounts: [3, 1, 2], start: 7)
    #expect(ranges.map(\.firstNumber) == [7, 10, 11])
    #expect(ranges.map(\.lastNumber) == [9, 10, 12])
    #expect(ranges[1].batesRange(prefix: "SMITH") == "SMITH000010 – SMITH000010")
}

@Test func demoBinderHasIndexStampsBatesAndBookmarks() async throws {
    let (folder, urls) = try SyntheticExhibits.folder(SyntheticExhibits.demo)
    defer { try? FileManager.default.removeItem(at: folder) }
    let before = try urls.map(digest)
    let data = try await ExhibitEngine().build(urls, prefix: "SMITH", start: 1)
    let doc = try #require(PDFDocument(data: data))
    let exhibitPages = SyntheticExhibits.demo.reduce(0) { $0 + $1.pages.count }
    #expect(exhibitPages == 25)
    #expect(doc.pageCount == exhibitPages + 1)

    let index = text(doc, 0)
    #expect(index.contains("Exhibit Index"))
    #expect(index.contains("Exhibit A") && index.contains("SMITH000001 – SMITH000003"))
    #expect(index.contains("Exhibit L") && index.contains("SMITH000024 – SMITH000025"))
    #expect(!index.contains("SMITH000026"))

    // Every exhibit page carries exactly its own Bates number; only first pages carry the stamp.
    let ranges = ExhibitRange.plan(names: SyntheticExhibits.demo.map(\.name),
                                   pageCounts: SyntheticExhibits.demo.map(\.pages.count), start: 1)
    var page = 1
    for range in ranges {
        for offset in 0..<range.pages {
            let body = text(doc, page)
            #expect(body.contains(BatesNumber.format(prefix: "SMITH", number: range.firstNumber + offset)), "page \(page)")
            #expect(body.contains("EXHIBIT \(range.label)") == (offset == 0), "page \(page)")
            page += 1
        }
    }
    // Landscape and legal sources keep their shape plus the margin; tiny pages are widened.
    let landscapeIndex = 8  // index + exhibits A–D (3 + 2 + 1 + 1 pages) → first page of E
    let landscapePage: PDFPage = try #require(doc.page(at: landscapeIndex))
    let landscape: CGRect = landscapePage.bounds(for: .mediaBox)
    #expect(landscape.width == 792)
    #expect(landscape.height == 646)

    let outline = try #require(doc.outlineRoot)
    #expect(outline.numberOfChildren == 13)
    #expect(outline.child(at: 0)?.label == "Exhibit Index")
    #expect(outline.child(at: 1)?.label == "Exhibit A — 01 Complaint")
    #expect(outline.child(at: 12)?.label == "Exhibit L — 12 Payment demand")
    #expect(outline.child(at: 4)?.destination?.page == doc.page(at: 7))

    #expect(try urls.map(digest) == before, "originals must be untouched")

    if let out = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_OUTPUT"] {
        let destination = URL(fileURLWithPath: out)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
        for url in urls { try? FileManager.default.copyItem(at: url, to: destination.appendingPathComponent(url.lastPathComponent)) }
        try data.write(to: destination.appendingPathComponent("SMITH Exhibit Binder (synthetic).pdf"))
    }
}

@Test func optionsCanDisableIndexAndStamps() async throws {
    let (folder, urls) = try SyntheticExhibits.folder(Array(SyntheticExhibits.demo.prefix(2)))
    defer { try? FileManager.default.removeItem(at: folder) }
    let data = try await ExhibitEngine().build(urls, prefix: "EX-", start: 41,
                                               options: BinderOptions(labelExhibits: false, includeIndex: false))
    let doc = try #require(PDFDocument(data: data))
    #expect(doc.pageCount == 5)
    #expect(text(doc, 0).contains("EX-000041") && !text(doc, 0).contains("EXHIBIT"))
    #expect(text(doc, 4).contains("EX-000045"))
    #expect(doc.outlineRoot?.child(at: 0)?.label == "01 Complaint")
}

@Test func numberedLabelsStampAndIndex() async throws {
    let (folder, urls) = try SyntheticExhibits.folder(Array(SyntheticExhibits.demo.prefix(3)))
    defer { try? FileManager.default.removeItem(at: folder) }
    let data = try await ExhibitEngine().build(urls, prefix: "DEF", start: 1, options: BinderOptions(labelStyle: .numbers))
    let doc = try #require(PDFDocument(data: data))
    #expect(text(doc, 0).contains("Exhibit 3") && !text(doc, 0).contains("Exhibit C"))
    #expect(text(doc, 1).contains("EXHIBIT 1") && text(doc, 4).contains("EXHIBIT 2"))
    #expect(doc.outlineRoot?.child(at: 3)?.label == "Exhibit 3 — 03 Invoice 2026-114")
    #expect(ExhibitLabelStyle.numbers.label(26) == "27" && ExhibitLabelStyle.letters.label(26) == "AA")
}

@Test func indexPaginatesLongExhibitLists() async throws {
    let specs = (1...40).map { SyntheticExhibits.Spec(name: String(format: "%02d Exhibit", $0), pages: [SyntheticExhibits.letter]) }
    let (folder, urls) = try SyntheticExhibits.folder(specs)
    defer { try? FileManager.default.removeItem(at: folder) }
    let doc = try #require(PDFDocument(data: try await ExhibitEngine().build(urls, prefix: "P", start: 1)))
    #expect(doc.pageCount == 43)
    #expect(text(doc, 2).contains("Exhibit AN") && text(doc, 2).contains("P000040"))
    #expect(text(doc, 3).contains("P000001"))
}

@Test func longIndexLabelsFitAndReviewRejectsChangedSource() async throws {
    let longName = "Wide " + String(repeating: "W", count: 120)
    let (folder, urls) = try SyntheticExhibits.folder([
        SyntheticExhibits.Spec(name: longName, pages: [SyntheticExhibits.letter])
    ])
    defer { try? FileManager.default.removeItem(at: folder) }
    let engine = ExhibitEngine()
    let reviewed = try await engine.scan(urls)
    let prefix = String(repeating: "W", count: 24)
    let data = try await engine.build(urls, prefix: prefix, start: 999_499, reviewedScans: reviewed)
    if let output = ProcessInfo.processInfo.environment["FOUNDRY_LONG_INDEX_OUTPUT"] {
        try data.write(to: URL(fileURLWithPath: output), options: .atomic)
    }
    let doc = try #require(PDFDocument(data: data))
    #expect(doc.pageCount == 2)
    let index = text(doc, 0)
    #expect(index.contains("Exhibit A"))
    #expect(index.contains("…"))
    #expect(index.contains(BatesNumber.format(prefix: prefix, number: 999_499)))
    #expect(index.contains("1 page"))

    let (replacementFolder, replacementURLs) = try SyntheticExhibits.folder([
        SyntheticExhibits.Spec(name: longName, pages: [SyntheticExhibits.letter, SyntheticExhibits.letter])
    ])
    defer { try? FileManager.default.removeItem(at: replacementFolder) }
    try Data(contentsOf: replacementURLs[0]).write(to: urls[0], options: .atomic)
    await #expect(throws: ReportError.sourceChanged) {
        _ = try await engine.build(urls, prefix: prefix, start: 999_499, reviewedScans: reviewed)
    }
}

@Test func rejectsInvalidPrefixAndStart() async throws {
    let (folder, urls) = try SyntheticExhibits.folder(Array(SyntheticExhibits.demo.prefix(1)))
    defer { try? FileManager.default.removeItem(at: folder) }
    for (prefix, start) in [("bad prefix", 1), ("OK", 0), ("", 1)] {
        await #expect(throws: ReportError.self) { _ = try await ExhibitEngine().build(urls, prefix: prefix, start: start) }
    }
}

@Test func scanReportsTextlessPagesAndRejectsMalformedPDF() async throws {
    let specs = [
        SyntheticExhibits.Spec(name: "01 Alpha", pages: [SyntheticExhibits.letter]),
        SyntheticExhibits.Spec(name: "02 Scanned", pages: [SyntheticExhibits.letter], textless: true),
        SyntheticExhibits.Spec(name: "03 Beta", pages: [SyntheticExhibits.letter])
    ]
    let (folder, urls) = try SyntheticExhibits.folder(specs)
    defer { try? FileManager.default.removeItem(at: folder) }
    let engine = ExhibitEngine()

    let scans = try await engine.scan(urls)
    #expect(scans.map(\.pages) == [1, 1, 1])
    #expect(scans.map(\.noTextPages) == [[], [1], []])
    #expect(scans.map(\.possibleSensitivePages) == [[], [], []])

    let malformed = folder.appendingPathComponent("04 Malformed.pdf")
    let malformedBytes = Data("synthetic malformed PDF".utf8)
    try malformedBytes.write(to: malformed, options: .withoutOverwriting)
    await #expect(throws: ReportError.self) { try await engine.scan([malformed]) }
    #expect(try Data(contentsOf: malformed) == malformedBytes)
}
