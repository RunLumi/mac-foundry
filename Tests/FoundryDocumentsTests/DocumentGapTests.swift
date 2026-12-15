import Testing
import Foundation
import CoreGraphics
import PDFKit
import CryptoKit
import FoundryCore
@testable import FoundryDocuments

// MARK: Fixtures

private enum Docs {
    static func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("docgap-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
        return url
    }

    static func pdf(pages: Int = 1, size: CGSize = CGSize(width: 612, height: 792), text: String? = "Synthetic page",
                    password: String? = nil) throws -> Data {
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: size)
        var info: [CFString: Any] = [:]
        if let password { info[kCGPDFContextUserPassword] = password; info[kCGPDFContextOwnerPassword] = password }
        let consumer = try #require(CGDataConsumer(data: data as CFMutableData))
        let context = try #require(CGContext(consumer: consumer, mediaBox: &box, info as CFDictionary))
        for index in 0..<pages {
            context.beginPDFPage(nil)
            if let text { PDFDrawing.text("\(text) \(index + 1)", at: CGPoint(x: 24, y: size.height / 2), size: 24, in: context) }
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }

    static func rotated(_ degrees: Int) throws -> Data {
        let document = try #require(PDFDocument(data: try pdf()))
        document.page(at: 0)?.rotation = degrees
        return try #require(document.dataRepresentation())
    }

    static func write(_ data: Data, named name: String, in folder: URL) throws -> URL {
        let url = folder.appendingPathComponent(name)
        try data.write(to: url)
        return url
    }
}

// MARK: Messages

@Test func everyDocumentAndReportErrorHasAnActionableMessage() {
    #expect(DocumentError.invalidPDF.errorDescription == "The file could not be opened as a PDF.")
    #expect(DocumentError.lockedPDF.errorDescription == "The PDF is locked.")
    #expect(DocumentError.missingPage.errorDescription == "The requested page does not exist.")
    #expect(DocumentError.renderFailed.errorDescription == "The page could not be rendered.")
    #expect(ReportError.cannotCreate.errorDescription == "Could not create PDF.")
    #expect(ReportError.invalidInput.errorDescription == "Invalid or unsupported input.")
    #expect(ReportError.tooManyPages.errorDescription == "This preview supports at most 500 pages.")
    #expect(ReportError.sourceChanged.errorDescription == "A source PDF changed after review. Scan it again before building.")
}

// MARK: PDFInspection

@Test func summaryAndOCRRejectGarbageAndLockedPDFs() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let garbage = try Docs.write(Data("not a pdf".utf8), named: "garbage.pdf", in: folder)
    let locked = try Docs.write(try Docs.pdf(password: "pw"), named: "locked.pdf", in: folder)
    let engine = PDFInspection()
    await #expect(throws: DocumentError.self) { try await engine.summary(for: garbage) }
    await #expect(throws: DocumentError.self) { try await engine.recognizeFirstPage(at: garbage) }
    do { _ = try await engine.summary(for: locked); Issue.record("locked PDF accepted") }
    catch { #expect((error as? DocumentError)?.errorDescription == DocumentError.lockedPDF.errorDescription) }
    do { _ = try await engine.recognizeFirstPage(at: locked); Issue.record("locked PDF accepted") }
    catch { #expect((error as? DocumentError)?.errorDescription == DocumentError.lockedPDF.errorDescription) }
}

@Test func recognitionIsCancellableBeforeAnyWork() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = try Docs.write(try Docs.pdf(), named: "a.pdf", in: folder)
    let task = Task { () -> [String] in
        while !Task.isCancelled { await Task.yield() }
        return try await PDFInspection().recognizeFirstPage(at: url)
    }
    task.cancel()
    await #expect(throws: CancellationError.self) { _ = try await task.value }
}

@Test func recognitionReadsTheFirstPageOfASyntheticPDF() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = try Docs.write(try Docs.pdf(text: "INVOICE TOTAL"), named: "a.pdf", in: folder)
    let lines: [String]
    do { lines = try await PDFInspection().recognizeFirstPage(at: url) }
    catch {
        // Vision text recognition is not available on every machine (for example some virtual machines).
        Issue.record("Vision unavailable here: \(error)")
        return
    }
    #expect(lines.joined(separator: " ").uppercased().contains("INVOICE"))
}

// MARK: ReportPDF

@Test func reportWrapsLongLinesKeepsBlankLinesAndPaginates() throws {
    let long = String(repeating: "w", count: 150)   // 68 + 68 + 14 characters -> three rows
    let rows = Array(repeating: "row", count: 43)
    let one = try #require(PDFDocument(data: try ReportPDF.make(title: "T", lines: rows)))
    #expect(one.pageCount == 1, "exactly 43 rows fit on a page")
    let two = try #require(PDFDocument(data: try ReportPDF.make(title: "T", lines: rows + ["x"])))
    #expect(two.pageCount == 2)
    let wrapped = try #require(PDFDocument(data: try ReportPDF.make(title: "T", lines: ["", long, ""])))
    #expect(wrapped.pageCount == 1)
    let text = wrapped.string ?? ""
    #expect(text.contains(String(repeating: "w", count: 68)) && text.contains("Page 1 / 1"))
    let empty = try #require(PDFDocument(data: try ReportPDF.make(title: "Only a title", lines: [])))
    #expect(empty.pageCount == 1)
}

// MARK: Preflight

@Test func preflightFindingLineShowsLevelFilePageAndMessage() {
    let withPage = PreflightFinding(level: .warning, file: "a.pdf", page: 3, message: "Bad")
    let without = PreflightFinding(level: .review, file: "b.pdf", page: nil, message: "Look")
    #expect(withPage.line == "WARNING | a.pdf p.3 | Bad")
    #expect(without.line == "REVIEW | b.pdf | Look")
    #expect(withPage.id != PreflightFinding(level: .info, file: "a", page: nil, message: "").id)
}

@Test func bleedCheckRejectsNonsenseInputs() {
    let trim = CGRect(x: 10, y: 10, width: 100, height: 100), bleed = CGRect(x: 0, y: 0, width: 120, height: 120)
    #expect(BleedCheck.meets(trim: trim, bleed: bleed, requiredPoints: 10))
    #expect(!BleedCheck.meets(trim: trim, bleed: bleed, requiredPoints: 10.1))
    #expect(!BleedCheck.meets(trim: trim, bleed: bleed, requiredPoints: -1))
    #expect(!BleedCheck.meets(trim: trim, bleed: bleed, requiredPoints: .nan))
    #expect(!BleedCheck.meets(trim: trim, bleed: bleed, requiredPoints: .infinity))
    #expect(!BleedCheck.meets(trim: .zero, bleed: bleed, requiredPoints: 0))
    #expect(!BleedCheck.meets(trim: trim, bleed: .zero, requiredPoints: 0))
}

@Test func preflightRejectsOutOfRangeJobProfiles() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = try Docs.write(try Docs.pdf(), named: "a.pdf", in: folder)
    let bad: [(Double, Double, Double)] = [(31, 0, 0), (.nan, 0, 0), (3, 100, 0), (3, 0, 100), (3, 2001, 100), (3, 100, 2001),
                                           (3, .infinity, 100), (3, 100, .nan), (3, -1, -1)]
    for (bleed, width, height) in bad {
        await #expect(throws: ReportError.invalidInput, "\(bleed) \(width) \(height)") {
            _ = try await PreflightEngine().inspect([url], minimumBleedMM: bleed, targetWidthMM: width, targetHeightMM: height)
        }
    }
}

@Test func preflightReportsEmptyFoldersUnreadableFilesAndSharedRoots() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let engine = PreflightEngine()

    let empty = folder.appendingPathComponent("Empty", isDirectory: true)
    try FileManager.default.createDirectory(at: empty, withIntermediateDirectories: false)
    let none = try await engine.inspect([empty], minimumBleedMM: 3)
    #expect(none.map(\.message) == ["No regular PDF files found."])
    #expect(none.first?.level == .review && none.first?.file == "Empty")

    // Use the real path (/private/var, not the /var link) so it matches the paths the enumerator reports.
    let real = try #require(realpath(folder.path, nil))
    defer { free(real) }
    let jobs = URL(fileURLWithPath: String(cString: real), isDirectory: true).appendingPathComponent("Jobs", isDirectory: true)
    let nested = jobs.appendingPathComponent("Spring", isDirectory: true)
    try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
    let broken = try Docs.write(Data("junk".utf8), named: "broken.pdf", in: nested)
    let good = try Docs.write(try Docs.pdf(), named: "good.pdf", in: jobs)

    let findings = try await engine.inspect([jobs, good, broken], minimumBleedMM: 3)
    let files = Set(findings.map(\.file))
    #expect(files == ["Jobs/Spring/broken.pdf", "Jobs/good.pdf"], "files inside a scanned folder are labelled by their path and not repeated")
    #expect(findings.contains { $0.file == "Jobs/Spring/broken.pdf" && $0.level == .warning && $0.message.contains("Unreadable") })
    #expect(findings.contains { $0.file == "Jobs/good.pdf" && $0.message.contains("1 pages") })
    #expect(findings.filter { $0.message.hasPrefix("NOT CHECKED") }.count == 1)
}

@Test func preflightFlagsAPageBoxOutsideTheMediaBox() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    // Written with Core Graphics so the out-of-page TrimBox reaches the file on every macOS version
    // (PDFKit's setBounds/dataRepresentation clamps it on some versions).
    let data = NSMutableData()
    var media = CGRect(x: 0, y: 0, width: 612, height: 792)
    var trim = CGRect(x: 5000, y: 5000, width: 10, height: 10)
    let consumer = try #require(CGDataConsumer(data: data as CFMutableData))
    let context = try #require(CGContext(consumer: consumer, mediaBox: &media, nil))
    context.beginPDFPage([kCGPDFContextMediaBox: Data(bytes: &media, count: MemoryLayout<CGRect>.size),
                          kCGPDFContextTrimBox: Data(bytes: &trim, count: MemoryLayout<CGRect>.size)] as CFDictionary)
    context.endPDFPage()
    context.closePDF()
    let written = try #require(PDFDocument(data: data as Data)?.page(at: 0)?.pageRef)
    #expect(PreflightEngine.writtenBox("TrimBox", in: written) == trim, "fixture must carry the out-of-page TrimBox")
    let url = try Docs.write(data as Data, named: "off.pdf", in: folder)
    let findings = try await PreflightEngine().inspect([url], minimumBleedMM: 0)
    #expect(findings.contains { $0.message == "Invalid effective page-box geometry." && $0.page == 1 })
}

@Test func preflightStopsAfterAThousandFilesAcrossRoots() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    var roots: [URL] = []
    for name in ["A", "B"] {
        let root = folder.appendingPathComponent(name, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        for index in 0..<600 { FileManager.default.createFile(atPath: root.appendingPathComponent("\(index).pdf").path, contents: Data([1])) }
        roots.append(root)
    }
    await #expect(throws: BatchFileError.self) { _ = try await PreflightEngine().inspect(roots, minimumBleedMM: 3) }
}

@Test func preflightReportsAMissingSelection() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    await #expect(throws: Error.self) {
        _ = try await PreflightEngine().inspect([folder.appendingPathComponent("gone")], minimumBleedMM: 3)
    }
}

// MARK: Raster masking

@Test func maskRegionValidityRejectsEveryBadShape() {
    let bad = [MaskRegion(x: -0.1, y: 0, width: 0.5, height: 0.5), MaskRegion(x: 0, y: -0.1, width: 0.5, height: 0.5),
               MaskRegion(x: 0, y: 0, width: 0, height: 0.5), MaskRegion(x: 0, y: 0, width: 0.5, height: 0),
               MaskRegion(x: 0, y: 0.6, width: 0.5, height: 0.5), MaskRegion(x: 0, y: 0, width: .infinity, height: 1),
               MaskRegion(x: 0, y: .nan, width: 1, height: 1)]
    for region in bad { #expect(!region.valid, "\(region)") }
    #expect(MaskRegion(x: 0.5, y: 0.5, width: 0.5, height: 0.5).valid, "touching the edge is inside")
    #expect(MaskRegion(x: 0, y: 0, width: 1, height: 1).id != MaskRegion(x: 0, y: 0, width: 1, height: 1).id)
}

@Test func maskingRefusesInvalidRegionsWithoutDrawing() throws {
    let ctx = try #require(CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
    #expect(throws: ReportError.invalidInput) {
        try PageRaster.mask([MaskRegion(x: 0, y: 0, width: 0.5, height: 0.5), MaskRegion(x: 0.9, y: 0, width: 0.5, height: 1)], in: ctx)
    }
    let first = try #require(ctx.data).assumingMemoryBound(to: UInt8.self)
    #expect(first[0] == 0 && first[3] == 0, "an unfilled bitmap is untouched when any region is invalid")
}

@Test func maskPreviewAndExportFollowRotationAndEnforceTheirPreconditions() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let engine = RasterMaskEngine()

    // Nothing is open yet.
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.preview(page: 0) }
    await #expect(throws: ReportError.invalidInput) {
        _ = try await engine.export(masks: [0: [MaskRegion(x: 0, y: 0, width: 1, height: 1)]])
    }

    let rotated = try Docs.write(try Docs.rotated(90), named: "rot.pdf", in: folder)
    #expect(try await engine.open(rotated) == 1)
    let png = try await engine.preview(page: 0)
    let image = try #require(NSBitmapImageRepFromPNG(png))
    #expect(image.pixelsWide > image.pixelsHigh, "a page rotated 90° previews as landscape")
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.preview(page: 1) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.preview(page: -1) }

    let full = [MaskRegion(x: 0, y: 0, width: 1, height: 1)]
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.export(masks: [:]) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.export(masks: [0: []]) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.export(masks: [3: full]) }
    await #expect(throws: ReportError.invalidInput) {
        _ = try await engine.export(masks: [0: [MaskRegion(x: 0.9, y: 0, width: 0.5, height: 1)]])
    }
    let output = try #require(PDFDocument(data: try await engine.export(masks: [0: full])))
    let size = try #require(output.page(at: 0)).bounds(for: .mediaBox).size
    #expect(size.width > size.height, "the exported page keeps the rotated orientation")
}

@Test func maskExportUnmaskedPagesStayInTheOutput() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = try Docs.write(try Docs.pdf(pages: 3), named: "three.pdf", in: folder)
    let engine = RasterMaskEngine()
    #expect(try await engine.open(url) == 3)
    let output = try #require(PDFDocument(data: try await engine.export(masks: [1: [MaskRegion(x: 0, y: 0, width: 0.5, height: 0.5)]])))
    #expect(output.pageCount == 3)
}

@Test func maskOpenRejectsBadInputsAndForgetsThePreviousDocument() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let engine = RasterMaskEngine()
    let good = try Docs.write(try Docs.pdf(), named: "good.pdf", in: folder)
    #expect(try await engine.open(good) == 1)
    let garbage = try Docs.write(Data("nope".utf8), named: "garbage.pdf", in: folder)
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.open(garbage) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.preview(page: 0) }   // the failed open cleared the source

    let locked = try Docs.write(try Docs.pdf(password: "pw"), named: "locked.pdf", in: folder)
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.open(locked) }
    let many = try Docs.write(try Docs.pdf(pages: 101, text: nil), named: "many.pdf", in: folder)
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.open(many) }
    let hundred = try Docs.write(try Docs.pdf(pages: 100, text: nil), named: "hundred.pdf", in: folder)
    #expect(try await engine.open(hundred) == 100)
    await #expect(throws: Error.self) { _ = try await engine.open(folder.appendingPathComponent("missing.pdf")) }
}

private func NSBitmapImageRepFromPNG(_ data: Data) -> (pixelsWide: Int, pixelsHigh: Int)? {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
    return (image.width, image.height)
}

// MARK: Exhibit binder

@Test func exhibitStylesIdentifyThemselvesAndNumberFromOne() {
    #expect(ExhibitLabelStyle.letters.id == "letters" && ExhibitLabelStyle.numbers.id == "numbers")
    #expect(ExhibitLabelStyle.numbers.label(0) == "1" && ExhibitLabelStyle.numbers.label(11) == "12")
    #expect(ExhibitLabelStyle.allCases.count == 2)
}

@Test func scanFlagsSensitiveLookingNumbersAndRefusesLinksAndFolders() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let ssn = try Docs.write(try Docs.pdf(pages: 2, text: "Synthetic SSN 123-45-6789 ref"), named: "ssn.pdf", in: folder)
    let plain = try Docs.write(try Docs.pdf(text: "Nothing numeric here"), named: "plain.pdf", in: folder)
    let engine = ExhibitEngine()
    let scans = try await engine.scan([ssn, plain])
    #expect(scans.map(\.possibleSensitivePages) == [[1, 2], []])
    #expect(scans[0].id != scans[1].id)
    #expect(scans[0].sourceSHA256 == SHA256.hash(data: try Data(contentsOf: ssn)).map { String(format: "%02x", $0) }.joined())

    let link = folder.appendingPathComponent("link.pdf")
    try FileManager.default.createSymbolicLink(at: link, withDestinationURL: plain)
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.scan([link]) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.scan([folder]) }
    let locked = try Docs.write(try Docs.pdf(password: "pw"), named: "locked.pdf", in: folder)
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.scan([locked]) }
}

@Test func buildRejectsMismatchedOrOversizedScansAndHugePages() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let engine = ExhibitEngine()
    let one = try Docs.write(try Docs.pdf(), named: "one.pdf", in: folder)
    let scans = try await engine.scan([one])

    await #expect(throws: ReportError.invalidInput) { _ = try await engine.build([one, one], prefix: "P", start: 1, reviewedScans: scans) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.build([], prefix: "P", start: 1) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.build([one], prefix: "P", start: 1_000_000) }
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.build([one], prefix: String(repeating: "A", count: 25), start: 1) }

    let big = try Docs.write(try Docs.pdf(pages: 501, size: CGSize(width: 100, height: 100), text: nil), named: "big.pdf", in: folder)
    await #expect(throws: ReportError.tooManyPages) { _ = try await engine.build([big], prefix: "P", start: 1) }

    // A reviewed scan that disagrees with the file's real page count is refused while drawing.
    let liar = ExhibitScan(name: "one.pdf", pages: 5, possibleSensitivePages: [], noTextPages: [], sourceSHA256: scans[0].sourceSHA256)
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.build([one], prefix: "P", start: 1, reviewedScans: [liar]) }
    // A scan for different bytes is a changed source.
    let stale = ExhibitScan(name: "one.pdf", pages: 1, possibleSensitivePages: [], noTextPages: [], sourceSHA256: "00")
    await #expect(throws: ReportError.sourceChanged) { _ = try await engine.build([one], prefix: "P", start: 1, reviewedScans: [stale]) }

    let wide = try Docs.write(try Docs.pdf(size: CGSize(width: 6000, height: 100), text: nil), named: "wide.pdf", in: folder)
    await #expect(throws: ReportError.invalidInput) { _ = try await engine.build([wide], prefix: "P", start: 1) }
}

@Test func buildKeepsTheOrientationOfRotatedPagesAndPlainIndexNames() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let rotated = try Docs.write(try Docs.rotated(270), named: "Rotated.pdf", in: folder)
    let normal = try Docs.write(try Docs.pdf(), named: "Normal.pdf", in: folder)
    let options = BinderOptions(labelExhibits: false, includeIndex: true, labelStyle: .numbers)
    let data = try await ExhibitEngine().build([rotated, normal], prefix: "R", start: 10, options: options)
    let doc = try #require(PDFDocument(data: data))
    #expect(doc.pageCount == 3)
    let index = doc.page(at: 0)?.string ?? ""
    #expect(index.contains("Rotated") && !index.contains("Exhibit A —") && !index.contains("Exhibit 1 —"),
            "an unlabelled binder lists plain file names")
    let landscape = try #require(doc.page(at: 1)).bounds(for: .mediaBox).size
    #expect(landscape.width > landscape.height - 34, "the 270° page is drawn rotated, plus the bottom margin")
    let outline = try #require(doc.outlineRoot)
    #expect(outline.child(at: 1)?.label == "Rotated")
}

@Test func indexMovesTheBatesRangeToItsOwnLineWhenItDoesNotFit() async throws {
    let folder = try Docs.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let name = try Docs.write(try Docs.pdf(pages: 400, size: CGSize(width: 100, height: 100), text: nil), named: "Long.pdf", in: folder)
    let prefix = String(repeating: "W", count: 24)
    let data = try await ExhibitEngine().build([name], prefix: prefix, start: 999_000)
    let doc = try #require(PDFDocument(data: data))
    #expect(doc.pageCount == 401)
    let index = (doc.page(at: 0)?.string ?? "")
    #expect(index.contains(BatesNumber.format(prefix: prefix, number: 999_000) + " –"))
    #expect(index.contains("400 pages"))
}
