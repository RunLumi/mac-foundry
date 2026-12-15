import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import FoundryCore

final class CoreParserGapTests: XCTestCase {
    // MARK: CSVTable limits

    func testCSVRejectsMoreThanMaximumColumns() {
        let header = (0...CSVTable.maxColumns).map { "c\($0)" }.joined(separator: ",")
        XCTAssertThrowsError(try CSVTable.parse(header + "\n")) { XCTAssertEqual($0 as? CSVError, .tooManyColumns) }
        let ok = (0..<CSVTable.maxColumns).map { "c\($0)" }.joined(separator: ",")
        XCTAssertEqual(try CSVTable.parse(ok + "\n").headers.count, CSVTable.maxColumns)
    }

    func testCSVRejectsMoreThanMaximumRows() {
        let rows = String(repeating: "x\n", count: CSVTable.maxRows + 1)
        XCTAssertThrowsError(try CSVTable.parse("h\n" + rows)) { XCTAssertEqual($0 as? CSVError, .tooManyRows) }
        let atLimit = String(repeating: "x\n", count: CSVTable.maxRows)
        XCTAssertEqual(try CSVTable.parse("h\n" + atLimit).rows.count, CSVTable.maxRows)
    }

    func testCSVQuotedFieldClosedByEndOfInputAndEmptyHeader() throws {
        XCTAssertEqual(try CSVTable.parse("a\n\"x\"").rows, [["x"]])
        XCTAssertThrowsError(try CSVTable.parse(" , \n1,2\n")) { XCTAssertEqual($0 as? CSVError, .empty) }
        XCTAssertThrowsError(try CSVTable.parse("")) { XCTAssertEqual($0 as? CSVError, .empty) }
        XCTAssertThrowsError(try CSVTable.parse("a\n\"x\"y\n")) { XCTAssertEqual($0 as? CSVError, .malformedQuote(line: 2)) }
        XCTAssertThrowsError(try CSVTable.parse("a\n\"open")) { XCTAssertEqual($0 as? CSVError, .malformedQuote(line: 2)) }
        XCTAssertThrowsError(try CSVTable.parse("a\n1,2\n")) { XCTAssertEqual($0 as? CSVError, .extraFields(row: 2)) }
    }

    // MARK: Run of show CSV

    func testShowCSVRejectsStrayQuotesBadHeadersAndBadRows() throws {
        let header = "title,speaker,seconds\n"
        XCTAssertThrowsError(try ShowCSV.parse(header + "a\"b,Ann,10\n")) {
            XCTAssertEqual(($0 as? ShowCSVError)?.errorDescription, ShowCSVError.invalidRow(2).errorDescription)
        }
        XCTAssertThrowsError(try ShowCSV.parse(header + "\"a\"b,Ann,10\n"))
        XCTAssertThrowsError(try ShowCSV.parse("name,who,secs\na,b,1\n")) {
            XCTAssertEqual(($0 as? ShowCSVError)?.errorDescription, ShowCSVError.invalidHeader.errorDescription)
        }
        XCTAssertThrowsError(try ShowCSV.parse("")) 
        XCTAssertThrowsError(try ShowCSV.parse(header + "\"open,Ann,10\n")) {
            XCTAssertEqual(($0 as? ShowCSVError)?.errorDescription, ShowCSVError.unterminatedQuote.errorDescription)
        }
        for bad in ["a,Ann,0", "a,Ann,86401", "a,Ann,x", "  ,Ann,5", "a,Ann", "a,Ann,5,extra"] {
            XCTAssertThrowsError(try ShowCSV.parse(header + bad + "\n"), bad)
        }
    }

    func testShowCSVSkipsBlankRowsAndAcceptsBoundsAndBOM() throws {
        let cues = try ShowCSV.parse("\u{FEFF}Title,Speaker,Seconds\r\n\r\n\"A, B\",\"say \"\"hi\"\"\",1\r\nC,D,86400")
        XCTAssertEqual(cues.map(\.title), ["A, B", "C"])
        XCTAssertEqual(cues.map(\.speaker), ["say \"hi\"", "D"])
        XCTAssertEqual(cues.map(\.seconds), [1, 86400])
    }

    // MARK: Transcript timing

    func testSRTRejectsEmptyAndOversizedInput() {
        XCTAssertThrowsError(try TranscriptTiming.srt([]))
        let word = TimedWord(text: "x", start: 0, duration: 0)
        XCTAssertThrowsError(try TranscriptTiming.srt(Array(repeating: word, count: 50_001)))
    }

    func testSRTRejectsInvalidTimestampsAndText() {
        let bad: [[TimedWord]] = [
            [TimedWord(text: "", start: 0, duration: 1)],
            [TimedWord(text: String(repeating: "x", count: 4097), start: 0, duration: 1)],
            [TimedWord(text: "a", start: .nan, duration: 1)],
            [TimedWord(text: "a", start: 0, duration: .infinity)],
            [TimedWord(text: "a", start: -1, duration: 1)],
            [TimedWord(text: "a", start: 0, duration: -1)],
            [TimedWord(text: "a", start: 86_400, duration: 1)],
            [TimedWord(text: "a", start: 5, duration: 1), TimedWord(text: "b", start: 4, duration: 1)]
        ]
        for words in bad { XCTAssertThrowsError(try TranscriptTiming.srt(words), "\(words)") }
    }

    func testSRTBreaksCuesOnLengthDurationAndPauseAndFlattensNewlines() throws {
        let eight = (0..<9).map { TimedWord(text: "w\($0)", start: Double($0) * 0.1, duration: 0.05) }
        XCTAssertEqual(try TranscriptTiming.srt(eight).components(separatedBy: "\n\n").count, 2, "more than eight words split")
        let long = [TimedWord(text: "a", start: 0, duration: 1), TimedWord(text: "b", start: 1.1, duration: 5)]
        XCTAssertEqual(try TranscriptTiming.srt(long).components(separatedBy: "\n\n").count, 2, "cue longer than five seconds splits")
        let pause = [TimedWord(text: "a", start: 0, duration: 1), TimedWord(text: "b", start: 3, duration: 0.5)]
        XCTAssertEqual(try TranscriptTiming.srt(pause).components(separatedBy: "\n\n").count, 2, "a pause over 1.2 s splits")
        let multiline = try TranscriptTiming.srt([TimedWord(text: "a\nb\rc", start: 3_661.5, duration: 0)])
        XCTAssertEqual(multiline, "1\n01:01:01,500 --> 01:01:01,501\na b c\n")
    }

    // MARK: Photo similarity

    private func folder() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        addTeardownBlock { try? FileManager.default.removeItem(at: root) }
        return root
    }

    func testSimilarityRejectsUnsupportedThresholds() throws {
        let root = try folder()
        for threshold in [-1, 13] {
            XCTAssertThrowsError(try PhotoSimilarity.scan(root, threshold: threshold)) {
                XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "Unsupported similarity threshold.")
            }
        }
        XCTAssertEqual(try PhotoSimilarity.scan(root, threshold: 0).examined, 0)
        XCTAssertEqual(try PhotoSimilarity.scan(root, threshold: 12).examined, 0)
    }

    func testSimilarityRefusesMoreThanAThousandFiles() throws {
        let root = try folder()
        for index in 0...1000 { FileManager.default.createFile(atPath: root.appendingPathComponent("f\(index).dat").path, contents: Data()) }
        XCTAssertThrowsError(try PhotoSimilarity.scan(root)) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "Visual search supports up to 1,000 images. Choose a smaller folder.")
        }
    }

    // MARK: BatchFiles enumeration failures

    func testBatchPDFsReportsUnreadableSubfoldersAndSkipsNestedSymlinks() throws {
        let root = try folder()
        let pdf = root.appendingPathComponent("a.pdf")
        try Data([1]).write(to: pdf)
        let link = root.appendingPathComponent("link.pdf")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: pdf)
        XCTAssertEqual(try BatchFiles.pdfs(in: root).map(\.lastPathComponent), ["a.pdf"], "a nested symlink is neither followed nor listed")

        let locked = root.appendingPathComponent("locked", isDirectory: true)
        try FileManager.default.createDirectory(at: locked, withIntermediateDirectories: false)
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: locked.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: locked.path) }
        guard (try? FileManager.default.contentsOfDirectory(atPath: locked.path)) == nil else {
            throw XCTSkip("running with permissions that ignore directory modes")
        }
        XCTAssertThrowsError(try BatchFiles.pdfs(in: root)) {
            XCTAssertEqual(($0 as? BatchFileError)?.errorDescription, BatchFileError.unreadableFolder.errorDescription)
        }
    }

    func testBatchPDFsEnforcesMaximumAndReadBoundedHandlesEmptyFiles() throws {
        let root = try folder()
        for name in ["1.pdf", "2.pdf", "3.pdf"] { try Data([1]).write(to: root.appendingPathComponent(name)) }
        XCTAssertEqual(try BatchFiles.pdfs(in: root, maximum: 3).count, 3)
        XCTAssertThrowsError(try BatchFiles.pdfs(in: root, maximum: 2)) {
            XCTAssertEqual(($0 as? BatchFileError)?.errorDescription, BatchFileError.tooMany.errorDescription)
        }
        let empty = root.appendingPathComponent("empty.bin")
        try Data().write(to: empty)
        XCTAssertEqual(try BatchFiles.readBounded(empty, maximum: 5), Data())
    }

    func testScanReportsUnreadableSubfolders() throws {
        let root = try folder()
        let locked = root.appendingPathComponent("locked", isDirectory: true)
        try FileManager.default.createDirectory(at: locked, withIntermediateDirectories: false)
        try Data([1]).write(to: root.appendingPathComponent("ok.txt"))
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: locked.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: locked.path) }
        guard (try? FileManager.default.contentsOfDirectory(atPath: locked.path)) == nil else {
            throw XCTSkip("running with permissions that ignore directory modes")
        }
        XCTAssertThrowsError(try UtilityFiles.scan(root)) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "Folder access was incomplete. Choose a readable folder.")
        }
    }

    func testEmptyDuplicateGroupHasNoDuplicateBytes() {
        XCTAssertEqual(DuplicateGroup(id: "x", files: []).duplicateBytes, 0)
    }
}
