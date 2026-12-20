import AppKit
import XCTest
@testable import CueSheet

@MainActor
final class QuitGuardTests: XCTestCase {
    private let markers = "Name,Start,End\nA,0:00,0:05\nB,0:10,0:20\n"

    private func tempURL(_ parts: String...) -> URL {
        var url = FileManager.default.temporaryDirectory.appendingPathComponent("cuesheet-quit-\(UUID().uuidString)")
        for part in parts { url.appendPathComponent(part) }
        return url
    }

    private func editedStore() -> SheetStore {
        let store = SheetStore()
        store.importText(markers)
        return store
    }

    private func neverAsked(_ store: SheetStore) -> QuitChoice {
        XCTFail("The prompt should not appear")
        return .cancel
    }

    private func noLocation(_ store: SheetStore) -> URL? { nil }

    // MARK: - Policy

    func testPolicyAsksOnlyWhenChangesCanBeSaved() {
        XCTAssertEqual(QuitPolicy.decision(hasUnsavedChanges: true, canSave: true), .askToSave)
        XCTAssertEqual(QuitPolicy.decision(hasUnsavedChanges: true, canSave: false), .quitNow)
        XCTAssertEqual(QuitPolicy.decision(hasUnsavedChanges: false, canSave: true), .quitNow)
        XCTAssertEqual(QuitPolicy.decision(hasUnsavedChanges: false, canSave: false), .quitNow)
    }

    func testDelegateQuitsWithoutStore() {
        let delegate = CueSheetAppDelegate()
        XCTAssertEqual(delegate.applicationShouldTerminate(NSApplication.shared), .terminateNow)
    }

    func testDelegateQuitsWhenSheetIsUntouched() {
        let delegate = CueSheetAppDelegate()
        let store = SheetStore()
        delegate.store = store
        XCTAssertEqual(delegate.applicationShouldTerminate(NSApplication.shared), .terminateNow)
    }

    // MARK: - Flow

    func testUntouchedSheetQuitsWithoutAsking() {
        XCTAssertEqual(QuitFlow.reply(for: SheetStore(), ask: neverAsked, chooseLocation: noLocation), .terminateNow)
        XCTAssertEqual(QuitFlow.reply(for: nil, ask: neverAsked, chooseLocation: noLocation), .terminateNow)
    }

    func testCancelKeepsTheAppOpenAndTheChanges() {
        let store = editedStore()
        XCTAssertEqual(QuitFlow.reply(for: store, ask: { _ in .cancel }, chooseLocation: noLocation), .terminateCancel)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testDontSaveQuitsWithoutWriting() {
        let store = editedStore()
        XCTAssertEqual(QuitFlow.reply(for: store, ask: { _ in .dontSave }, chooseLocation: noLocation), .terminateNow)
        XCTAssertNil(store.projectURL)
    }

    func testSaveWritesTheOpenProjectThenQuits() throws {
        let url = tempURL()
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let store = editedStore()
        store.markSaved(to: url)
        let cue = try XCTUnwrap(store.sheet.cues.first)
        store.setTitle("Opening", for: cue.id)

        XCTAssertEqual(QuitFlow.reply(for: store, ask: { _ in .save }, chooseLocation: noLocation), .terminateNow)
        let saved = try CueSheetProjectCoder.decode(Data(contentsOf: url))
        XCTAssertEqual(saved.sheet.cues.first?.title, "Opening")
    }

    func testSaveOfUntitledSheetWritesTheChosenFileThenQuits() throws {
        let url = tempURL()
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let store = editedStore()

        XCTAssertEqual(QuitFlow.reply(for: store, ask: { _ in .save }, chooseLocation: { _ in url }), .terminateNow)
        XCTAssertEqual(store.projectURL, url)
        XCTAssertFalse(store.hasUnsavedChanges)
        XCTAssertEqual(try CueSheetProjectCoder.decode(Data(contentsOf: url)).sheet, store.sheet)
    }

    func testCancelledLocationPanelKeepsTheAppOpenWithoutAnError() {
        let store = editedStore()
        XCTAssertEqual(QuitFlow.reply(for: store, ask: { _ in .save }, chooseLocation: noLocation), .terminateCancel)
        XCTAssertNil(store.errorMessage)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testUnwritableChosenLocationReportsAndKeepsTheAppOpen() {
        let store = editedStore()
        let missing = tempURL("missing", "x.cuesheet")
        XCTAssertEqual(QuitFlow.reply(for: store, ask: { _ in .save }, chooseLocation: { _ in missing }), .terminateCancel)
        XCTAssertNotNil(store.errorMessage)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testFailedSaveToOpenProjectKeepsTheAppOpen() {
        let store = editedStore()
        store.markSaved(to: tempURL("missing", "x.cuesheet"))
        store.setProduction("Harbor Lights")
        XCTAssertEqual(QuitFlow.reply(for: store, ask: { _ in .save }, chooseLocation: noLocation), .terminateCancel)
        XCTAssertNotNil(store.errorMessage)
    }
}
