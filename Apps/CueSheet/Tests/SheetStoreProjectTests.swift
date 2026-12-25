import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class SheetStoreProjectTests: XCTestCase {
    private let markers = "Name,Start,End\nA,0:00,0:05\nB,0:10,0:20\nC,0:30,0:40\n"

    /// A unique temporary file name. Each test removes its own file.
    private func tempProjectURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("cuesheet-test-\(UUID().uuidString).cuesheet")
    }

    private func storeWithMarkers() -> SheetStore {
        let store = SheetStore(sheet: CueSheet(production: "Harbor Lights", episode: "104", rate: .fps24))
        store.importText(markers)
        XCTAssertNil(store.errorMessage)
        return store
    }

    /// Writes a project file with `formatVersion` replaced, so the store sees a file from another version.
    private func writeProject(at url: URL, formatVersion: Int) throws {
        let data = try store(withVersion: formatVersion)
        try SheetProjectWriter.write(data, to: url)
    }

    private func store(withVersion version: Int) throws -> Data {
        let data = try storeWithMarkers().projectData()
        var object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        object["formatVersion"] = version
        return try JSONSerialization.data(withJSONObject: object)
    }

    // MARK: - Unsaved changes and title

    func testNewStoreHasNoChangesNoProjectAndCannotSave() {
        let store = SheetStore()
        XCTAssertFalse(store.hasUnsavedChanges)
        XCTAssertNil(store.projectURL)
        XCTAssertEqual(store.documentTitle, "Untitled Cue Sheet")
        XCTAssertFalse(store.canSave)
    }

    func testChangesAreTrackedUntilMarkedSaved() throws {
        let store = SheetStore()
        store.importText(markers)
        XCTAssertTrue(store.hasUnsavedChanges)

        store.markSaved(to: URL(fileURLWithPath: "/tmp/x/Harbor 104.cuesheet"))
        XCTAssertFalse(store.hasUnsavedChanges)
        XCTAssertEqual(store.documentTitle, "Harbor 104")

        let cue = try XCTUnwrap(store.sheet.cues.first)
        store.setTitle("Opening", for: cue.id)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testCanSaveWhenSheetHasCuesOrParties() {
        let store = SheetStore()
        store.importText(markers)
        XCTAssertTrue(store.canSave)

        let empty = SheetStore()
        empty.replaceParties([Party(name: "Ada", role: .composer, shareBasisPoints: 10_000)])
        XCTAssertTrue(empty.canSave)
    }

    // MARK: - Saving and opening

    func testProjectDataRestoresIntoFreshStoreAndStillRereadsSource() throws {
        let original = storeWithMarkers()
        let ids = original.sheet.cues.map(\.id)
        let data = try original.projectData()
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        try SheetProjectWriter.write(data, to: url)

        let project = try CueSheetProjectCoder.decode(Data(contentsOf: url))
        let fresh = SheetStore()
        fresh.openProject(project, from: url)
        XCTAssertEqual(fresh.sheet, original.sheet)
        XCTAssertEqual(fresh.projectURL, url)
        XCTAssertFalse(fresh.hasUnsavedChanges)

        fresh.setRate(.fps25)
        XCTAssertEqual(fresh.sheet.rate, .fps25)
        XCTAssertEqual(fresh.sheet.cues.count, 3)
        XCTAssertEqual(fresh.sheet.cues.map(\.id), ids)
        XCTAssertEqual(fresh.sheet.cues[1].start.rate, .fps25)
        XCTAssertTrue(fresh.hasUnsavedChanges)
    }

    func testOpenProjectFileReplacesSheetAndClearsChanges() async throws {
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        try SheetProjectWriter.write(try storeWithMarkers().projectData(), to: url)

        let store = SheetStore()
        store.importText("Name,Start\nZ,0:00\n")
        await store.openProjectFile(at: url)

        XCTAssertNil(store.errorMessage)
        XCTAssertEqual(store.sheet.cues.map(\.title), ["A", "B", "C"])
        XCTAssertEqual(store.sheet.production, "Harbor Lights")
        XCTAssertEqual(store.projectURL, url)
        XCTAssertEqual(store.documentTitle, url.deletingPathExtension().lastPathComponent)
        XCTAssertFalse(store.hasUnsavedChanges)
    }

    func testOpenProjectFileInvalidKeepsCurrentSheet() async throws {
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        try SheetProjectWriter.write(Data("not a project".utf8), to: url)

        let store = storeWithMarkers()
        let before = store.sheet
        await store.openProjectFile(at: url)

        XCTAssertEqual(store.sheet, before)
        XCTAssertNil(store.projectURL)
        XCTAssertEqual(store.errorMessage, "This file is not a CueSheet project, or it is damaged.")
    }

    func testOpenProjectFileNewerVersionShowsUpdateMessage() async throws {
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        try writeProject(at: url, formatVersion: CueSheetProject.currentVersion + 1)

        let store = storeWithMarkers()
        let before = store.sheet
        await store.openProjectFile(at: url)

        XCTAssertEqual(store.sheet, before)
        XCTAssertEqual(
            store.errorMessage,
            "This project was saved by a newer version of CueSheet. Update CueSheet to open it."
        )
    }

    func testOpenProjectFileMissingReportsFailure() async {
        let store = storeWithMarkers()
        let before = store.sheet
        await store.openProjectFile(at: URL(fileURLWithPath: "/nonexistent-cuesheet-folder/harbor.cuesheet"))
        XCTAssertEqual(store.sheet, before)
        XCTAssertEqual(store.errorMessage, "CueSheet could not open this project.")
    }

    func testSaveAgainOverwritesSameFileAndReopens() async throws {
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        let store = storeWithMarkers()
        try SheetProjectWriter.write(try store.projectData(), to: url)
        store.markSaved(to: url)

        let cue = try XCTUnwrap(store.sheet.cues.first)
        store.setTitle("Overwritten", for: cue.id)
        XCTAssertTrue(store.hasUnsavedChanges)
        try SheetProjectWriter.write(try store.projectData(), to: url)
        store.markSaved(to: url)
        XCTAssertFalse(store.hasUnsavedChanges)

        let reopened = SheetStore()
        await reopened.openProjectFile(at: url)
        XCTAssertEqual(reopened.sheet.cues.first?.title, "Overwritten")
    }

    func testReportSaveFailureLeavesSheetAndProjectUnchanged() {
        let store = storeWithMarkers()
        let before = store.sheet
        store.reportSaveFailure()
        XCTAssertEqual(store.sheet, before)
        XCTAssertNil(store.projectURL)
        XCTAssertEqual(store.errorMessage, "CueSheet could not save the project. Choose another location and try again.")
    }

    // MARK: - Replacing edited cues on import

    func testImportWouldDiscardEditsFollowsUnsavedCues() throws {
        let store = SheetStore()
        XCTAssertFalse(store.importWouldDiscardEdits)

        store.importText(markers)
        XCTAssertTrue(store.importWouldDiscardEdits)

        store.markSaved(to: tempProjectURL())
        XCTAssertFalse(store.importWouldDiscardEdits)

        let cue = try XCTUnwrap(store.sheet.cues.first)
        store.setTitle("Opening", for: cue.id)
        XCTAssertTrue(store.importWouldDiscardEdits)
    }

    func testCreditsOrHeaderEditsAloneDoNotAskBeforeImport() {
        let store = storeWithMarkers()
        store.markSaved(to: tempProjectURL())
        store.setProduction("Harbor Lights II")
        store.replaceParties([Party(name: "A. Composer", role: .composer, shareBasisPoints: Party.fullShare)])
        XCTAssertTrue(store.hasUnsavedChanges)
        XCTAssertFalse(store.importWouldDiscardEdits)
    }

    func testImportWouldDiscardEditsIsFalseAfterOpeningProject() async throws {
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        try SheetProjectWriter.write(try storeWithMarkers().projectData(), to: url)

        let store = storeWithMarkers()
        XCTAssertTrue(store.importWouldDiscardEdits)
        await store.openProjectFile(at: url)
        XCTAssertFalse(store.importWouldDiscardEdits)
    }

    // MARK: - Save before quitting

    func testSaveToExistingProjectWithoutLocationAsksForOne() {
        let store = storeWithMarkers()
        XCTAssertEqual(store.saveToExistingProject(), .needsLocation)
        XCTAssertTrue(store.hasUnsavedChanges)
        XCTAssertNil(store.projectURL)
    }

    func testSaveToExistingProjectWritesChangesAndClearsThem() throws {
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        let store = storeWithMarkers()
        try SheetProjectWriter.write(try store.projectData(), to: url)
        store.markSaved(to: url)

        let cue = try XCTUnwrap(store.sheet.cues.first)
        store.setTitle("Opening", for: cue.id)
        XCTAssertEqual(store.saveToExistingProject(), .saved)
        XCTAssertFalse(store.hasUnsavedChanges)
        XCTAssertEqual(store.projectURL, url)

        let project = try CueSheetProjectCoder.decode(Data(contentsOf: url))
        XCTAssertEqual(project.sheet, store.sheet)
        XCTAssertEqual(project.sheet.cues.first?.title, "Opening")
    }

    func testSaveToExistingProjectReportsFailureAndKeepsChanges() throws {
        let missing = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("missing")
            .appendingPathComponent("x.cuesheet")
        let store = storeWithMarkers()
        store.markSaved(to: missing)
        let cue = try XCTUnwrap(store.sheet.cues.first)
        store.setTitle("Opening", for: cue.id)

        XCTAssertEqual(store.saveToExistingProject(), .failed)
        XCTAssertEqual(store.errorMessage, "CueSheet could not save the project. Choose another location and try again.")
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testSaveToExistingProjectWithoutChangesDoesNotWrite() {
        let url = tempProjectURL()
        defer { try? FileManager.default.removeItem(at: url) }
        let store = storeWithMarkers()
        store.markSaved(to: url)

        XCTAssertEqual(store.saveToExistingProject(), .saved)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }
}
