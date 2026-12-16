import XCTest
import FoundryCompare
@testable import Redline

/// Same-file guard: placing one file in both slots must block Compare with a clear message.
@MainActor
final class SameFileGuardTests: RedlineTestCase {
    func testSameURLInBothSlotsBlocksCompare() throws {
        let model = CompareModel()
        let url = try write("same.txt", "Identical body.")
        model.place(url, in: .original)
        model.place(url, in: .revised)

        XCTAssertTrue(model.sameFileInBothSlots)
        XCTAssertFalse(model.canCompare)
        XCTAssertEqual(model.slotMessage, CompareModel.sameFileMessage)

        model.compare()
        XCTAssertNil(model.result)
        XCTAssertFalse(model.isBusy)
    }

    func testSameFileThroughDotPathIsDetected() throws {
        let url = try write("dot.txt", "Body.")
        let dotted = URL(fileURLWithPath: "\(dir.path)/./dot.txt")
        let model = CompareModel()
        model.place(url, in: .original)
        model.place(dotted, in: .revised)

        XCTAssertTrue(model.sameFileInBothSlots)
        XCTAssertFalse(model.canCompare)
        XCTAssertEqual(model.slotMessage, CompareModel.sameFileMessage)
    }

    func testSameFileThroughSymlinkIsDetected() throws {
        let target = try write("target.txt", "Body.")
        let link = dir.appendingPathComponent("link.txt")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)

        let model = CompareModel()
        model.place(target, in: .original)
        model.place(link, in: .revised)

        XCTAssertTrue(model.sameFileInBothSlots)
        XCTAssertFalse(model.canCompare)
        XCTAssertEqual(model.slotMessage, CompareModel.sameFileMessage)
    }

    func testDifferentFilesWithIdenticalTextStillCompare() async throws {
        let model = CompareModel()
        model.place(try write("first.txt", "Same words."), in: .original)
        model.place(try write("second.txt", "Same words."), in: .revised)

        XCTAssertFalse(model.sameFileInBothSlots)
        XCTAssertTrue(model.canCompare)
        XCTAssertNil(model.slotMessage)

        model.compare()
        await waitUntilIdle(model)
        XCTAssertEqual(model.result?.isIdentical, true)
    }

    func testPlacingDifferentFileInRevisedClearsMessageAndEnablesCompare() throws {
        let model = CompareModel()
        let url = try write("a.txt", "Alpha.")
        model.place(url, in: .original)
        model.place(url, in: .revised)
        XCTAssertEqual(model.slotMessage, CompareModel.sameFileMessage)

        XCTAssertTrue(model.place(try write("b.txt", "Beta."), in: .revised))
        XCTAssertNil(model.slotMessage)
        XCTAssertFalse(model.sameFileInBothSlots)
        XCTAssertTrue(model.canCompare)
    }

    func testPlacePairOfSameFileIsRejectedAndPlacesNothing() throws {
        let model = CompareModel()
        let url = try write("pair.txt", "Pair.")

        XCTAssertFalse(model.placePair([url, url]))
        XCTAssertNil(model.url(for: .original))
        XCTAssertNil(model.url(for: .revised))
        XCTAssertEqual(model.slotMessage, CompareModel.sameFileMessage)
    }

    func testSwapWithSameFileInBothSlotsKeepsMessage() throws {
        let model = CompareModel()
        let url = try write("swap.txt", "Swap.")
        model.place(url, in: .original)
        model.place(url, in: .revised)

        model.swap()
        XCTAssertTrue(model.sameFileInBothSlots)
        XCTAssertEqual(model.slotMessage, CompareModel.sameFileMessage)
        XCTAssertFalse(model.canCompare)
    }

    func testClearingSlotDropsSameFileMessage() throws {
        let model = CompareModel()
        let url = try write("clear.txt", "Clear.")
        model.place(url, in: .original)
        model.place(url, in: .revised)

        model.clear(.revised)
        XCTAssertNil(model.slotMessage)
        XCTAssertFalse(model.sameFileInBothSlots)
    }
}
