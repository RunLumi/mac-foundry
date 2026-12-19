import Foundation
import XCTest
@testable import FormMerge

final class InputFingerprintTests: XCTestCase {
    func testAFileReadBackUnchangedIsUnchanged() throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try Fixtures.csvFile(in: directory)
        let recorded = try XCTUnwrap(InputFingerprint.capture(url))
        XCTAssertEqual(recorded.size, Fixtures.csv.utf8.count)
        XCTAssertEqual(InputFingerprint.compare(recorded, with: url), .unchanged)
    }

    func testAChangedSizeIsChanged() throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try Fixtures.csvFile(in: directory)
        let recorded = try XCTUnwrap(InputFingerprint.capture(url))
        try Data((Fixtures.csv + "Barbara,5,no\n").utf8).write(to: url)
        XCTAssertEqual(InputFingerprint.compare(recorded, with: url), .changed)
    }

    func testAnUnchangedSizeWithANewModificationDateIsChanged() throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try Fixtures.csvFile(in: directory)
        let recorded = try XCTUnwrap(InputFingerprint.capture(url))
        let later = recorded.modified.addingTimeInterval(3600)
        try FileManager.default.setAttributes([.modificationDate: later], ofItemAtPath: url.path)
        XCTAssertEqual(InputFingerprint.compare(recorded, with: url), .changed)
    }

    func testADeletedFileIsMissing() throws {
        let directory = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try Fixtures.csvFile(in: directory)
        let recorded = try XCTUnwrap(InputFingerprint.capture(url))
        try FileManager.default.removeItem(at: url)
        XCTAssertEqual(InputFingerprint.compare(recorded, with: url), .missing)
        XCTAssertNil(InputFingerprint.capture(url))
    }
}
