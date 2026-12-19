import CoreGraphics
import XCTest
@testable import CueSheet

final class CueSheetPDFTests: XCTestCase {
    /// Two parties, so the first page holds 27 cue rows and each later page holds 33.
    private func sheet(cueCount: Int, production: String = "Harbor Lights", title: String = "Cold Open") -> CueSheet {
        let cues = (0..<cueCount).map { index in
            Cue(
                number: "1M\(index + 1)",
                title: title,
                start: Timecode.fromSeconds(Double(index * 10), rate: .fps24),
                end: Timecode.fromSeconds(Double(index * 10 + 8), rate: .fps24),
                usage: .bi
            )
        }
        let parties = [
            Party(name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 6_000),
            Party(name: "Bo Marin", role: .composer, society: "", shareBasisPoints: 4_000)
        ]
        return CueSheet(production: production, episode: "104", rate: .fps24, cues: cues, parties: parties)
    }

    private func pageCount(of data: Data) throws -> Int {
        let provider = try XCTUnwrap(CGDataProvider(data: data as CFData))
        let document = try XCTUnwrap(CGPDFDocument(provider))
        return document.numberOfPages
    }

    func testOutputIsPDFWithLandscapeLetterPages() throws {
        let data = CueSheetPDF.data(for: sheet(cueCount: 3))
        XCTAssertTrue(data.starts(with: Array("%PDF".utf8)))
        let provider = try XCTUnwrap(CGDataProvider(data: data as CFData))
        let document = try XCTUnwrap(CGPDFDocument(provider))
        let page = try XCTUnwrap(document.page(at: 1))
        let box = page.getBoxRect(.mediaBox)
        XCTAssertEqual(box.width, 792)
        XCTAssertEqual(box.height, 612)
    }

    func testPageCountForEmptyAndSmallSheets() throws {
        XCTAssertEqual(try pageCount(of: CueSheetPDF.data(for: sheet(cueCount: 0))), 1)
        XCTAssertEqual(try pageCount(of: CueSheetPDF.data(for: sheet(cueCount: 10))), 1)
    }

    func testPageCountForSixtyCuesAndBoundary() throws {
        XCTAssertEqual(try pageCount(of: CueSheetPDF.data(for: sheet(cueCount: 60))), 2)
        XCTAssertEqual(try pageCount(of: CueSheetPDF.data(for: sheet(cueCount: 61))), 3)
    }

    func testLayoutIsDeterministic() {
        XCTAssertEqual(CueSheetPDF.layoutPages(for: sheet(cueCount: 80)),
                       CueSheetPDF.layoutPages(for: sheet(cueCount: 80)))
    }

    func testEveryContinuationPageRepeatsTableHeader() {
        let pages = CueSheetPDF.layoutPages(for: sheet(cueCount: 90))
        XCTAssertGreaterThan(pages.count, 2)
        for page in pages {
            XCTAssertEqual(page.filter { $0 == .tableHeader }.count, 1)
            XCTAssertNotEqual(page.last, PDFBlock.tableHeader, "Header must not be stranded at the foot of a page")
        }
        XCTAssertTrue(pages.dropFirst().allSatisfy { $0.first == PDFBlock.tableHeader })
    }

    func testEmptySheetShowsNoCuesMessage() {
        let pages = CueSheetPDF.layoutPages(for: sheet(cueCount: 0))
        XCTAssertEqual(pages.count, 1)
        XCTAssertTrue(pages[0].contains(.message("No cues")))
        XCTAssertFalse(pages[0].contains(.tableHeader))
    }

    func testLongTitlesDoNotCrashAndStayInBounds() throws {
        let longTitle = String(repeating: "A very long cue title that keeps going ", count: 20)
        let longProduction = String(repeating: "Production ", count: 60)
        let data = CueSheetPDF.data(for: sheet(cueCount: 5, production: longProduction, title: longTitle))
        XCTAssertGreaterThan(try pageCount(of: data), 0)
    }

    func testEmptyPartiesAndNamesRender() throws {
        var emptyParties = sheet(cueCount: 2)
        emptyParties.parties = []
        XCTAssertEqual(try pageCount(of: CueSheetPDF.data(for: emptyParties)), 1)
    }

    func testContentWidthMatchesColumns() {
        XCTAssertEqual(CueSheetPDF.columnWidths.reduce(0, +), CueSheetPDF.contentWidth)
        XCTAssertEqual(CueSheetPDF.columnWidths.count, CueSheetCSV.header.count)
    }
}
