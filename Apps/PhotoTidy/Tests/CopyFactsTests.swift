import Foundation
import XCTest
@testable import PhotoTidy

final class CopyFactsTests: XCTestCase {
    private var scratch: URL?

    override func setUpWithError() throws {
        try super.setUpWithError()
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("CopyFactsTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        scratch = dir
    }

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? Date(timeIntervalSince1970: 0)
    }

    func testEffectiveUsesCreatedWhenPresent() {
        let created = date(2020, 1, 1)
        let modified = date(2024, 1, 1)
        XCTAssertEqual(CopyDates(created: created, modified: modified).effective, created)
    }

    func testEffectiveFallsBackToModifiedWhenCreatedMissing() {
        let modified = date(2024, 1, 1)
        XCTAssertEqual(CopyDates(created: nil, modified: modified).effective, modified)
    }

    func testEffectiveIsNilWhenBothMissing() {
        XCTAssertNil(CopyDates(created: nil, modified: nil).effective)
    }

    func testOldestPicksEarliestEffectiveDate() {
        let a = URL(fileURLWithPath: "/synthetic/a.jpg")
        let b = URL(fileURLWithPath: "/synthetic/b.jpg")
        let c = URL(fileURLWithPath: "/synthetic/c.jpg")
        let dates: [URL: CopyDates] = [
            a: CopyDates(created: date(2023, 5, 1), modified: nil),
            b: CopyDates(created: date(2021, 2, 1), modified: nil),
            c: CopyDates(created: date(2022, 7, 1), modified: nil),
        ]
        XCTAssertEqual(CopyFacts.oldest(dates), b)
    }

    func testOldestFallsBackToModifiedDateWhenCreatedIsNil() {
        let a = URL(fileURLWithPath: "/synthetic/a.jpg")
        let b = URL(fileURLWithPath: "/synthetic/b.jpg")
        // b's created is nil, so its modified date (2019) is its effective date and is earliest.
        let dates: [URL: CopyDates] = [
            a: CopyDates(created: date(2022, 1, 1), modified: date(2022, 1, 1)),
            b: CopyDates(created: nil, modified: date(2019, 1, 1)),
        ]
        XCTAssertEqual(CopyFacts.oldest(dates), b)
    }

    func testOldestIsNilOnTie() {
        let a = URL(fileURLWithPath: "/synthetic/a.jpg")
        let b = URL(fileURLWithPath: "/synthetic/b.jpg")
        let c = URL(fileURLWithPath: "/synthetic/c.jpg")
        let same = date(2021, 2, 1)
        let dates: [URL: CopyDates] = [
            a: CopyDates(created: same, modified: nil),
            b: CopyDates(created: same, modified: nil),
            c: CopyDates(created: date(2023, 1, 1), modified: nil),
        ]
        XCTAssertNil(CopyFacts.oldest(dates))
    }

    func testOldestIsNilForSingleDatedURL() {
        let a = URL(fileURLWithPath: "/synthetic/a.jpg")
        let b = URL(fileURLWithPath: "/synthetic/b.jpg")
        let dates: [URL: CopyDates] = [
            a: CopyDates(created: date(2021, 2, 1), modified: nil),
            b: CopyDates(created: nil, modified: nil),
        ]
        XCTAssertNil(CopyFacts.oldest(dates))
    }

    func testOldestIsNilForEmptyInput() {
        XCTAssertNil(CopyFacts.oldest([:]))
    }

    func testCaptionUsesCreatedWhenPresent() {
        let created = date(2024, 3, 12)
        let text = created.formatted(date: .abbreviated, time: .omitted)
        XCTAssertEqual(
            CopyFacts.caption(CopyDates(created: created, modified: date(2025, 1, 1))),
            "Created \(text)"
        )
    }

    func testCaptionUsesModifiedWhenCreatedMissing() {
        let modified = date(2024, 3, 12)
        let text = modified.formatted(date: .abbreviated, time: .omitted)
        XCTAssertEqual(
            CopyFacts.caption(CopyDates(created: nil, modified: modified)),
            "Modified \(text)"
        )
    }

    func testCaptionIsNilWhenNeitherDateExists() {
        XCTAssertNil(CopyFacts.caption(CopyDates(created: nil, modified: nil)))
    }

    func testDatesOfFileReadsSetAttributes() throws {
        let dir = try XCTUnwrap(scratch)
        let url = dir.appendingPathComponent("dated.txt")
        try Data("synthetic".utf8).write(to: url)
        let created = date(2021, 6, 15)
        let modified = date(2022, 8, 20)
        try FileManager.default.setAttributes(
            [.creationDate: created, .modificationDate: modified],
            ofItemAtPath: url.path
        )

        let facts = CopyFacts.dates(of: url)
        let readCreated = try XCTUnwrap(facts.created)
        let readModified = try XCTUnwrap(facts.modified)
        XCTAssertEqual(readCreated.timeIntervalSince(created), 0, accuracy: 1)
        XCTAssertEqual(readModified.timeIntervalSince(modified), 0, accuracy: 1)
    }

    func testDatesOfMissingFileAreNil() throws {
        let dir = try XCTUnwrap(scratch)
        let facts = CopyFacts.dates(of: dir.appendingPathComponent("missing.txt"))
        XCTAssertNil(facts.created)
        XCTAssertNil(facts.modified)
    }

    /// Two dated files and one missing file, read as a batch. Returns the URLs and the dates set on the two files.
    private func makeDatedPair() throws -> (first: URL, second: URL, missing: URL, firstCreated: Date, secondCreated: Date) {
        let dir = try XCTUnwrap(scratch)
        let first = dir.appendingPathComponent("first.txt")
        let second = dir.appendingPathComponent("second.txt")
        try Data("one".utf8).write(to: first)
        try Data("two".utf8).write(to: second)
        let firstCreated = date(2021, 6, 15)
        let secondCreated = date(2019, 4, 2)
        try FileManager.default.setAttributes([.creationDate: firstCreated], ofItemAtPath: first.path)
        try FileManager.default.setAttributes([.creationDate: secondCreated], ofItemAtPath: second.path)
        return (first, second, dir.appendingPathComponent("missing.txt"), firstCreated, secondCreated)
    }

    func testBatchDatesReadEachURLWithoutAccessRoot() throws {
        let files = try makeDatedPair()
        let facts = CopyFacts.dates(of: [files.first, files.second, files.missing], accessRoot: nil)

        XCTAssertEqual(facts.count, 3, "every requested URL gets an entry, even a missing file")
        let firstCreated = try XCTUnwrap(facts[files.first]?.created)
        let secondCreated = try XCTUnwrap(facts[files.second]?.created)
        XCTAssertEqual(firstCreated.timeIntervalSince(files.firstCreated), 0, accuracy: 1)
        XCTAssertEqual(secondCreated.timeIntervalSince(files.secondCreated), 0, accuracy: 1)
        XCTAssertEqual(facts[files.missing], CopyDates(created: nil, modified: nil))
    }

    func testBatchDatesReadEachURLInsideAccessRoot() throws {
        let files = try makeDatedPair()
        let root = try XCTUnwrap(scratch)
        let facts = CopyFacts.dates(of: [files.first, files.second], accessRoot: root)

        XCTAssertEqual(facts.count, 2)
        let firstCreated = try XCTUnwrap(facts[files.first]?.created)
        let secondCreated = try XCTUnwrap(facts[files.second]?.created)
        XCTAssertEqual(firstCreated.timeIntervalSince(files.firstCreated), 0, accuracy: 1)
        XCTAssertEqual(secondCreated.timeIntervalSince(files.secondCreated), 0, accuracy: 1)
    }

    func testBatchDatesOfNoURLsIsEmpty() throws {
        let root = try XCTUnwrap(scratch)
        XCTAssertTrue(CopyFacts.dates(of: [], accessRoot: nil).isEmpty)
        XCTAssertTrue(CopyFacts.dates(of: [], accessRoot: root).isEmpty)
    }
}
