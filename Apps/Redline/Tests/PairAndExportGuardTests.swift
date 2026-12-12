import Foundation
import XCTest
import FoundryCompare
@testable import Redline

/// Two-file drops and the export guard that re-checks sources before rendering.
final class PairAndExportGuardTests: RedlineTestCase {
    private func setModified(_ url: URL, _ date: Date) throws {
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: url.path)
    }

    // MARK: Two-file placement

    func testPairPutsTheOlderFileInOriginalWhateverTheOrder() throws {
        let old = try write("old.txt", "one"), new = try write("new.txt", "two")
        try setModified(old, Date(timeIntervalSince1970: 1_000_000))
        try setModified(new, Date(timeIntervalSince1970: 2_000_000))
        let model = CompareModel()
        XCTAssertTrue(model.placePair([new, old]))
        XCTAssertEqual(model.original, old)
        XCTAssertEqual(model.revised, new)
        XCTAssertEqual(model.slotMessage, "Ordered by modification date. Swap if that’s wrong.")
        XCTAssertTrue(model.placePair([old, new]))
        XCTAssertEqual(model.original, old, "given order reversed still yields the older file as original")
        XCTAssertEqual(model.revised, new)
    }

    func testPairTiesKeepTheGivenOrder() throws {
        let a = try write("a.txt", "a"), b = try write("b.txt", "b")
        let same = Date(timeIntervalSince1970: 1_500_000)
        try setModified(a, same)
        try setModified(b, same)
        let model = CompareModel()
        XCTAssertTrue(model.placePair([b, a]))
        XCTAssertEqual(model.original, b)
        XCTAssertEqual(model.revised, a)
    }

    func testPairTreatsAMissingDateAsOldest() throws {
        let present = try write("present.txt", "p")
        try setModified(present, Date(timeIntervalSince1970: 1_700_000_000))
        let missing = dir.appendingPathComponent("gone.txt")
        let model = CompareModel()
        XCTAssertTrue(model.placePair([present, missing]))
        XCTAssertEqual(model.original, missing)
        XCTAssertEqual(model.revised, present)
    }

    func testPairWithUnsupportedMemberPlacesNothing() throws {
        let good = try write("good.txt", "g")
        let photo = URL(fileURLWithPath: "/nowhere/photo.png")
        let model = CompareModel()
        XCTAssertFalse(model.placePair([good, photo]))
        XCTAssertNil(model.original)
        XCTAssertNil(model.revised)
        XCTAssertEqual(model.slotMessage, "“photo.png” is not a PDF, Word, RTF or text file.")
        XCTAssertFalse(model.placePair([photo, good]))
        XCTAssertEqual(model.slotMessage, "“photo.png” is not a PDF, Word, RTF or text file.")
        XCTAssertNil(model.original)
        XCTAssertNil(model.revised)
    }

    func testPairRequiresExactlyTwoFiles() throws {
        let a = try write("a.txt", "a"), b = try write("b.txt", "b"), c = try write("c.txt", "c")
        let wording = "Drop one file on a slip, or two files to fill both."
        let model = CompareModel()
        XCTAssertFalse(model.placePair([]))
        XCTAssertEqual(model.slotMessage, wording)
        XCTAssertFalse(model.placePair([a]))
        XCTAssertEqual(model.slotMessage, wording)
        XCTAssertFalse(model.placePair([a, b, c]))
        XCTAssertEqual(model.slotMessage, wording)
        XCTAssertNil(model.original)
        XCTAssertNil(model.revised)
    }

    func testPairDiscardsExistingResult() async throws {
        let model = try await comparedModel("One two.", "One three.")
        XCTAssertNotNil(model.result)
        let x = try write("x.txt", "x"), y = try write("y.txt", "y")
        XCTAssertTrue(model.placePair([x, y]))
        XCTAssertNil(model.result)
        XCTAssertNil(model.selected)
    }

    func testPlaceInFirstEmptySlotFillsOriginalThenRevised() throws {
        let a = try write("a.txt", "a"), b = try write("b.txt", "b"), c = try write("c.txt", "c")
        let model = CompareModel()
        XCTAssertTrue(model.placeInFirstEmptySlot(a))
        XCTAssertEqual(model.original, a)
        XCTAssertNil(model.revised)
        XCTAssertTrue(model.placeInFirstEmptySlot(b))
        XCTAssertEqual(model.revised, b)
        XCTAssertTrue(model.placeInFirstEmptySlot(c), "with both slots full the revised file is replaced")
        XCTAssertEqual(model.original, a)
        XCTAssertEqual(model.revised, c)
    }

    func testPlaceInFirstEmptySlotRefusesUnsupportedFile() {
        let model = CompareModel()
        XCTAssertFalse(model.placeInFirstEmptySlot(URL(fileURLWithPath: "/nowhere/photo.png")))
        XCTAssertNil(model.original)
        XCTAssertEqual(model.slotMessage, "“photo.png” is not a PDF, Word, RTF or text file.")
    }

    // MARK: Export guard

    func testExportSucceedsWhenSourcesAreUnchanged() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        model.export()
        await waitUntilIdle(model)
        XCTAssertNil(model.exportJob.error)
        let data = try XCTUnwrap(model.exportJob.result)
        XCTAssertEqual(String(decoding: data.prefix(5), as: UTF8.self), "%PDF-")
    }

    func testExportRefusesWhenRevisedFileChangedAfterCompare() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        let revised = try XCTUnwrap(model.revised)
        try "Entirely different text.".write(to: revised, atomically: false, encoding: .utf8)
        model.export()
        await waitUntilIdle(model)
        XCTAssertEqual(model.exportJob.error, "“new.txt” changed after it was compared. Compare again before exporting.")
        XCTAssertNil(model.exportJob.result)
        XCTAssertNil(model.exportDocument)
        XCTAssertNotNil(model.result, "a refused export keeps the comparison")
    }

    func testExportRefusesWhenOriginalWasDeletedAfterCompare() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        let original = try XCTUnwrap(model.original)
        try FileManager.default.removeItem(at: original)
        model.export()
        await waitUntilIdle(model)
        XCTAssertEqual(model.exportJob.error, "“old.txt” can no longer be read. Compare again before exporting.")
        XCTAssertNil(model.exportJob.result)
    }

    func testExportLeavesSourceBytesUnchanged() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        let original = try XCTUnwrap(model.original), revised = try XCTUnwrap(model.revised)
        let before = (try Data(contentsOf: original), try Data(contentsOf: revised))
        model.export()
        await waitUntilIdle(model)
        XCTAssertNotNil(model.exportJob.result)
        XCTAssertEqual(try Data(contentsOf: original), before.0)
        XCTAssertEqual(try Data(contentsOf: revised), before.1)
    }

    func testFingerprintMatchesKnownDigest() throws {
        let url = try write("abc.txt", "abc")
        XCTAssertEqual(try SourceFingerprint.sha256(of: url, limit: 1024),
                       "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }

    func testFingerprintAgreesWithTheComparedDigest() async throws {
        let model = try await comparedModel("alpha beta", "alpha gamma")
        let result = try XCTUnwrap(model.result)
        let original = try XCTUnwrap(model.original), revised = try XCTUnwrap(model.revised)
        XCTAssertEqual(try SourceFingerprint.sha256(of: original, limit: CompareLimits().maxFileBytes),
                       result.original.sha256)
        XCTAssertEqual(try SourceFingerprint.sha256(of: revised, limit: CompareLimits().maxFileBytes),
                       result.revised.sha256)
    }

    func testVerifyRefusesMissingAndOversizedSources() async throws {
        let model = try await comparedModel("alpha beta", "alpha gamma")
        let info = try XCTUnwrap(model.result?.original)
        XCTAssertThrowsError(try SourceFingerprint.verify(nil, matches: info, limit: 1024)) { error in
            XCTAssertEqual(error as? ExportGuardError, .missing(name: "old.txt"))
        }
        let original = try XCTUnwrap(model.original)
        XCTAssertThrowsError(try SourceFingerprint.verify(original, matches: info, limit: 4)) { error in
            XCTAssertEqual(error as? ExportGuardError, .changed(name: "old.txt"),
                           "a file now over the limit counts as changed")
        }
        XCTAssertNoThrow(try SourceFingerprint.verify(original, matches: info, limit: 1024))
    }

    func testExportGuardMessages() {
        XCTAssertEqual(ExportGuardError.unreadableOutput.errorDescription,
                       "The redline PDF could not be checked after rendering. Nothing was saved.")
        XCTAssertEqual(ExportGuardError.changed(name: "MSA v2.docx").errorDescription,
                       "“MSA v2.docx” changed after it was compared. Compare again before exporting.")
        XCTAssertEqual(ExportGuardError.missing(name: "MSA v2.docx").errorDescription,
                       "“MSA v2.docx” can no longer be read. Compare again before exporting.")
    }
}
