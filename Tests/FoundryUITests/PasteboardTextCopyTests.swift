import XCTest
@testable import FoundryUI

@MainActor final class PasteboardTextCopyTests: XCTestCase {
    func testFailedWriteRestoresPreviousPlainTextWhenOwnershipIsUnchanged() {
        let pasteboard = MockPasteboardTextWriter()
        pasteboard.externalWrite("previous clipboard")
        pasteboard.failNextWriteWithoutChangingOwner()

        XCTAssertFalse(UtilityPicker.copy("new text", to: pasteboard))
        XCTAssertEqual(pasteboard.plainText, "previous clipboard")
    }

    func testFailedWriteDoesNotOverwriteConcurrentOwner() {
        let pasteboard = MockPasteboardTextWriter()
        pasteboard.externalWrite("previous clipboard")
        pasteboard.failNextWriteWithConcurrentOwner("new app clipboard")

        XCTAssertFalse(UtilityPicker.copy("new text", to: pasteboard))
        XCTAssertEqual(pasteboard.plainText, "new app clipboard")
    }

    func testSuccessfulWriteIsReadBack() {
        let pasteboard = MockPasteboardTextWriter()

        XCTAssertTrue(UtilityPicker.copy("copied text", to: pasteboard))
        XCTAssertEqual(pasteboard.plainText, "copied text")
    }
}

@MainActor private final class MockPasteboardTextWriter: PasteboardTextWriting {
    private(set) var changeCount = 0
    private(set) var plainText: String?
    private var shouldFailNextWrite = false
    private var concurrentOwnerText: String?

    func prepareForStringWrite() -> Int {
        plainText = nil
        changeCount += 1
        return changeCount
    }

    func setPlainText(_ text: String) -> Bool {
        if shouldFailNextWrite {
            shouldFailNextWrite = false
            return false
        }
        if let concurrentOwnerText {
            self.concurrentOwnerText = nil
            externalWrite(concurrentOwnerText)
            return false
        }
        plainText = text
        changeCount += 1
        return true
    }

    func externalWrite(_ text: String) {
        plainText = text
        changeCount += 1
    }

    func failNextWriteWithoutChangingOwner() {
        shouldFailNextWrite = true
    }

    func failNextWriteWithConcurrentOwner(_ text: String) {
        concurrentOwnerText = text
    }
}

@MainActor final class PasteboardTextCopyEdgeTests: XCTestCase {
    func testFailedWriteWithNoPreviousTextRestoresNothing() {
        let board = ScriptedBoard(writeResults: [false])
        XCTAssertFalse(PasteboardTextCopy.replaceText("new", on: board))
        XCTAssertEqual(board.writes, ["new"], "there is nothing to restore")
    }

    func testRestoreOnlyHappensOnceAndReturnsFalse() {
        let board = ScriptedBoard(writeResults: [false, true], previous: "old")
        XCTAssertFalse(PasteboardTextCopy.replaceText("new", on: board))
        XCTAssertEqual(board.writes, ["new", "old"])
    }

    func testReadBackMismatchReportsFailure() {
        let board = ScriptedBoard(writeResults: [true], readBackOverride: "something else")
        XCTAssertFalse(PasteboardTextCopy.replaceText("new", on: board))
    }
}

@MainActor private final class ScriptedBoard: PasteboardTextWriting {
    private(set) var changeCount = 0
    private(set) var plainText: String?
    private(set) var writes: [String] = []
    private var results: [Bool]
    private let readBackOverride: String?
    init(writeResults: [Bool], previous: String? = nil, readBackOverride: String? = nil) {
        results = writeResults; plainText = previous; self.readBackOverride = readBackOverride
    }
    func prepareForStringWrite() -> Int { changeCount += 1; return changeCount }
    func setPlainText(_ text: String) -> Bool {
        writes.append(text)
        let ok = results.isEmpty ? true : results.removeFirst()
        if ok { plainText = readBackOverride ?? text }
        return ok
    }
}
