import Foundation
import XCTest
@testable import ArchiveFlow

/// Pure name rules for the Save panel. No disk access: the paths only need to exist as text.
final class ArchiveNamingTests: XCTestCase {
    private func file(_ path: String) -> URL { URL(fileURLWithPath: path) }

    func testEmptyListUsesFallback() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: []), "Archive.zip")
    }

    func testSingleFileKeepsItsStemAndReplacesOnlyTheLastExtension() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/Work/report.pdf")]), "report.zip")
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/Work/backup.tar.gz")]), "backup.tar.zip")
    }

    func testSingleFileWithoutExtensionKeepsItsWholeName() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/Work/README")]), "README.zip")
    }

    func testSingleHiddenFileFallsBack() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/Work/.env")]), "Archive.zip")
    }

    func testStemIsTrimmedOfSurroundingWhitespace() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/Work/  notes  .txt")]), "notes.zip")
    }

    func testBlankStemFallsBack() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/Work/   .txt")]), "Archive.zip")
    }

    func testStemWithColonFallsBack() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/Work/a:b.txt")]), "Archive.zip")
    }

    func testFilesInOneFolderUseTheFolderName() {
        let names = ArchiveNaming.suggestedName(for: [file("/Volumes/Trips/Lisbon/a.jpg"), file("/Volumes/Trips/Lisbon/b.jpg")])
        XCTAssertEqual(names, "Lisbon.zip")
    }

    func testFolderPathsAreStandardizedBeforeComparing() {
        let names = ArchiveNaming.suggestedName(for: [
            file("/Volumes/Trips/Lisbon/../Lisbon/a.jpg"),
            file("/Volumes/Trips/Lisbon/b.jpg"),
        ])
        XCTAssertEqual(names, "Lisbon.zip")
    }

    func testFilesInDifferentFoldersUseFallback() {
        let names = ArchiveNaming.suggestedName(for: [file("/Volumes/Trips/Lisbon/a.jpg"), file("/Volumes/Trips/Porto/b.jpg")])
        XCTAssertEqual(names, "Archive.zip")
    }

    func testFilesInRootFolderUseFallback() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/a.txt"), file("/b.txt")]), "Archive.zip")
    }

    func testSingleFileInRootFolderKeepsItsStem() {
        XCTAssertEqual(ArchiveNaming.suggestedName(for: [file("/a.txt")]), "a.zip")
    }

    func testHiddenFolderFallsBack() {
        let names = ArchiveNaming.suggestedName(for: [file("/Volumes/.cache/a.txt"), file("/Volumes/.cache/b.txt")])
        XCTAssertEqual(names, "Archive.zip")
    }

    func testFolderWithColonFallsBack() {
        let names = ArchiveNaming.suggestedName(for: [file("/Volumes/a:b/x.txt"), file("/Volumes/a:b/y.txt")])
        XCTAssertEqual(names, "Archive.zip")
    }

    func testFolderWithWhitespaceOnlyNameFallsBack() {
        let names = ArchiveNaming.suggestedName(for: [file("/Volumes/ /x.txt"), file("/Volumes/ /y.txt")])
        XCTAssertEqual(names, "Archive.zip")
    }

    func testFolderNameIsTrimmed() {
        let names = ArchiveNaming.suggestedName(for: [file("/Volumes/ Lisbon /x.txt"), file("/Volumes/ Lisbon /y.txt")])
        XCTAssertEqual(names, "Lisbon.zip")
    }
}
