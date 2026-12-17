import Foundation
import XCTest
import FoundryCompare
@testable import Redline

/// Slip captions, the order warning, and Compare Again after a refused export. Synthetic files only.
final class SlipDetailsAndRecoveryTests: RedlineTestCase {
    private let fixedDate = Date(timeIntervalSince1970: 1_797_000_000)
    private let usLocale = Locale(identifier: "en_US")
    private let utc = TimeZone(identifier: "UTC")!

    private func setModified(_ url: URL, _ date: Date) throws {
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: url.path)
    }

    private func expectedDateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = usLocale
        formatter.timeZone = utc
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    // MARK: Caption

    func testCaptionJoinsFormatSizeAndModifiedDate() {
        let caption = SlipDetails.caption(format: "PDF", bytes: 421_000, modified: fixedDate,
                                          locale: usLocale, timeZone: utc)
        let size = ByteCountFormatter.string(fromByteCount: 421_000, countStyle: .file)
        XCTAssertEqual(caption, "PDF · \(size) · Modified \(expectedDateText(fixedDate))")
        XCTAssertTrue(caption.contains("Modified "))
        XCTAssertEqual(caption.components(separatedBy: " · ").count, 3)
    }

    func testCaptionWithoutBytesAndDateIsJustTheFormat() {
        XCTAssertEqual(SlipDetails.caption(format: "Word", bytes: nil, modified: nil), "Word")
    }

    func testCaptionOmitsOnlyTheMissingValue() {
        let size = ByteCountFormatter.string(fromByteCount: 2_048, countStyle: .file)
        XCTAssertEqual(SlipDetails.caption(format: "RTF", bytes: 2_048, modified: nil), "RTF · \(size)")
        let dated = SlipDetails.caption(format: "Text", bytes: nil, modified: fixedDate,
                                        locale: usLocale, timeZone: utc)
        XCTAssertEqual(dated, "Text · Modified \(expectedDateText(fixedDate))")
    }

    // MARK: Order check

    func testOriginalIsNewerNeedsBothDatesAndAStrictlyLaterOriginal() {
        let early = Date(timeIntervalSince1970: 1_000), late = Date(timeIntervalSince1970: 2_000)
        XCTAssertFalse(SlipDetails.originalIsNewer(original: nil, revised: nil))
        XCTAssertFalse(SlipDetails.originalIsNewer(original: late, revised: nil))
        XCTAssertFalse(SlipDetails.originalIsNewer(original: nil, revised: early))
        XCTAssertFalse(SlipDetails.originalIsNewer(original: late, revised: late), "equal dates are not newer")
        XCTAssertFalse(SlipDetails.originalIsNewer(original: early, revised: late))
        XCTAssertTrue(SlipDetails.originalIsNewer(original: late, revised: early))
    }

    func testPlacingAFileRecordsItsSizeAndModificationDate() throws {
        let url = try write("sized.txt", "Some synthetic text.")
        try setModified(url, Date(timeIntervalSince1970: 1_234_567))
        let model = CompareModel()
        XCTAssertNil(model.info(for: .original))
        model.place(url, in: .original)
        let info = try XCTUnwrap(model.info(for: .original))
        XCTAssertEqual(info.bytes, try Data(contentsOf: url).count)
        XCTAssertEqual(try XCTUnwrap(info.modified).timeIntervalSince1970, 1_234_567, accuracy: 1)
        XCTAssertNil(model.info(for: .revised))
    }

    func testOrderWarningAppearsWhenOriginalIsNewerAndSwapClearsIt() throws {
        let older = try write("older.txt", "older text")
        let newer = try write("newer.txt", "newer text, a little longer")
        try setModified(older, Date(timeIntervalSince1970: 1_000_000))
        try setModified(newer, Date(timeIntervalSince1970: 2_000_000))
        let model = CompareModel()
        model.place(newer, in: .original)
        model.place(older, in: .revised)
        XCTAssertTrue(model.showsOrderWarning)

        model.swap()
        XCTAssertFalse(model.showsOrderWarning)
        XCTAssertEqual(model.original, older)
        XCTAssertEqual(model.info(for: .original)?.bytes, try Data(contentsOf: older).count)
        XCTAssertEqual(model.info(for: .revised)?.bytes, try Data(contentsOf: newer).count)
        XCTAssertEqual(try XCTUnwrap(model.info(for: .revised)?.modified).timeIntervalSince1970, 2_000_000, accuracy: 1)
    }

    func testClearingTheOriginalRemovesItsInfoAndTheWarning() throws {
        let older = try write("older.txt", "older")
        let newer = try write("newer.txt", "newer")
        try setModified(older, Date(timeIntervalSince1970: 1_000_000))
        try setModified(newer, Date(timeIntervalSince1970: 2_000_000))
        let model = CompareModel()
        model.place(newer, in: .original)
        model.place(older, in: .revised)
        XCTAssertTrue(model.showsOrderWarning)

        model.clear(.original)
        XCTAssertNil(model.info(for: .original))
        XCTAssertNotNil(model.info(for: .revised))
        XCTAssertFalse(model.showsOrderWarning)
    }

    func testPlacePairStillPutsTheOlderFileInOriginalSoNoWarningShows() throws {
        let older = try write("older.txt", "older")
        let newer = try write("newer.txt", "newer")
        try setModified(older, Date(timeIntervalSince1970: 1_000_000))
        try setModified(newer, Date(timeIntervalSince1970: 2_000_000))
        let model = CompareModel()
        XCTAssertTrue(model.placePair([newer, older]))
        XCTAssertEqual(model.original, older)
        XCTAssertEqual(try XCTUnwrap(model.info(for: .original)?.modified).timeIntervalSince1970, 1_000_000, accuracy: 1)
        XCTAssertEqual(try XCTUnwrap(model.info(for: .revised)?.modified).timeIntervalSince1970, 2_000_000, accuracy: 1)
        XCTAssertFalse(model.showsOrderWarning)
    }

    // MARK: Compare Again after a refused export

    func testChangedSourceRefusalCanBeComparedAgainOnTheFilesAsTheyAreNow() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        let before = try XCTUnwrap(model.result?.original.sha256)
        let original = try XCTUnwrap(model.original)
        try "A different opening clause.".write(to: original, atomically: false, encoding: .utf8)

        model.export()
        await waitUntilIdle(model)
        XCTAssertEqual(model.exportJob.error, "“old.txt” changed after it was compared. Compare again before exporting.")
        XCTAssertTrue(model.canRecompareAfterError)

        model.recompareAfterError()
        XCTAssertTrue(model.isBusy)
        await waitUntilIdle(model)
        XCTAssertNil(model.errorMessage)
        XCTAssertNil(model.exportJob.error)
        let after = try XCTUnwrap(model.result?.original.sha256)
        XCTAssertNotEqual(after, before, "the new comparison read the edited file")
        XCTAssertEqual(try SourceFingerprint.sha256(of: original, limit: CompareLimits().maxFileBytes), after)
        XCTAssertFalse(model.canRecompareAfterError)
    }

    func testMissingSourceRefusalCanBeComparedAgain() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        try FileManager.default.removeItem(at: try XCTUnwrap(model.revised))

        model.export()
        await waitUntilIdle(model)
        XCTAssertEqual(model.exportJob.error, "“new.txt” can no longer be read. Compare again before exporting.")
        XCTAssertTrue(model.canRecompareAfterError)
    }

    func testOtherExportErrorsCannotBeComparedAgain() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        XCTAssertFalse(model.canRecompareAfterError, "no error yet")

        model.exportJob.error = try XCTUnwrap(ExportGuardError.unreadableOutput.errorDescription)
        XCTAssertFalse(model.canRecompareAfterError, "a render check failure is not a source refusal")

        model.exportJob.error = "Something else went wrong."
        XCTAssertFalse(model.canRecompareAfterError)
        model.recompareAfterError()
        XCTAssertEqual(model.exportJob.error, "Something else went wrong.", "the error is kept when nothing is offered")
        XCTAssertNotNil(model.result)
        XCTAssertFalse(model.isBusy)
    }
}
