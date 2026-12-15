import AppKit
import SwiftUI
import XCTest
@testable import ArchiveFlow

@MainActor
final class ArchiveDeskModelTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("archivedesk-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    private func write(_ name: String, _ text: String) throws -> URL {
        let url = directory.appendingPathComponent(name)
        try Data(text.utf8).write(to: url)
        return url
    }

    private func finish(_ model: ArchiveDeskModel, file: StaticString = #filePath, line: UInt = #line) async {
        let deadline = Date().addingTimeInterval(20)
        while model.controlsDisabled && Date() < deadline { try? await Task.sleep(for: .milliseconds(5)) }
        XCTAssertFalse(model.controlsDisabled, "job did not finish", file: file, line: line)
    }

    private func createdModel() async throws -> ArchiveDeskModel {
        let model = ArchiveDeskModel()
        model.addFiles([try write("a.txt", "alpha"), try write("b.txt", "beta")])
        model.createZIP()
        await finish(model)
        return model
    }

    func testStartsEmptyAndIdle() {
        let model = ArchiveDeskModel()
        XCTAssertTrue(model.selected.isEmpty)
        XCTAssertNil(model.saved)
        XCTAssertNil(model.job.result)
        XCTAssertFalse(model.controlsDisabled)
    }

    func testAddFilesAppendsSkipsDuplicatesAndClearsPreviousOutcome() async throws {
        let model = try await createdModel()
        let first = model.selected
        XCTAssertNotNil(model.job.result)
        model.save(try XCTUnwrap(model.job.result?.data), to: directory.appendingPathComponent("Archive.zip"))
        XCTAssertNotNil(model.saved)
        let other = try write("c.txt", "gamma")
        model.addFiles([other])
        XCTAssertEqual(model.selected, first + [other], "new files are appended in order")
        model.addFiles([other, first[0]])
        XCTAssertEqual(model.selected, first + [other], "a URL already listed is not added again")
        XCTAssertNil(model.job.result, "a new selection makes the old manifest stale")
        XCTAssertNil(model.saved)
        XCTAssertEqual(model.job.status, "")
    }

    func testCancelledPickerKeepsSelectionAndResult() async throws {
        let model = try await createdModel()
        model.addFiles([])
        XCTAssertEqual(model.selected.count, 2)
        XCTAssertNotNil(model.job.result)
    }

    func testCreateZIPPublishesManifestAndStatus() async throws {
        let model = try await createdModel()
        let result = try XCTUnwrap(model.job.result)
        XCTAssertEqual(result.entries.map(\.name), ["a.txt", "b.txt"])
        XCTAssertNotNil(result.data)
        XCTAssertEqual(model.job.status, "Finished. Review the result.")
        XCTAssertNil(model.job.error)
    }

    func testCreateZIPBusyStateDisablesControls() throws {
        let model = ArchiveDeskModel()
        model.addFiles([try write("a.txt", "alpha")])
        model.createZIP()
        XCTAssertTrue(model.controlsDisabled)
        XCTAssertEqual(model.job.status, "Writing archive in memory…")
        model.cancelAll()
    }

    func testCreateZIPFailureIsReported() async throws {
        let model = ArchiveDeskModel()
        model.addFiles([directory.appendingPathComponent("gone.txt")])
        model.createZIP()
        await finish(model)
        XCTAssertNotNil(model.job.error)
        XCTAssertNil(model.job.result)
        XCTAssertEqual(model.job.status, "Could not complete this job.")
    }

    func testInspectZIPClearsSelectionAndOffersNoNewArchive() async throws {
        let source = try await createdModel()
        let zip = directory.appendingPathComponent("existing.zip")
        try XCTUnwrap(source.job.result?.data).write(to: zip)
        let model = ArchiveDeskModel()
        model.addFiles([try write("x.txt", "x")])
        model.inspectZIP(zip)
        XCTAssertTrue(model.selected.isEmpty)
        XCTAssertEqual(model.job.status, "Reading the central directory…")
        await finish(model)
        let result = try XCTUnwrap(model.job.result)
        XCTAssertNil(result.data)
        XCTAssertEqual(result.entries.count, 2)
    }

    func testInspectZIPFailureForNonArchive() async throws {
        let model = ArchiveDeskModel()
        model.inspectZIP(try write("fake.zip", String(repeating: "z", count: 40)))
        await finish(model)
        XCTAssertNotNil(model.job.error)
    }

    func testExtractWritesFlatFilesIntoNewFolder() async throws {
        let model = try await createdModel()
        let archive = try XCTUnwrap(model.job.result?.inputArchive)
        let parent = directory.appendingPathComponent("out")
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        model.extract(archive, into: parent)
        XCTAssertTrue(model.controlsDisabled)
        await finish(model)
        let folder = try XCTUnwrap(model.extraction.result)
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("a.txt"), encoding: .utf8), "alpha")
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("b.txt"), encoding: .utf8), "beta")
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: parent.path).count, 1, "no staging leftovers")
    }

    func testExtractFailureLeavesParentEmpty() async throws {
        let model = ArchiveDeskModel()
        let parent = directory.appendingPathComponent("out")
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        model.extract(Data("not a zip".utf8), into: parent)
        await finish(model)
        XCTAssertNotNil(model.extraction.error)
        XCTAssertNil(model.extraction.result)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: parent.path).isEmpty)
    }

    func testChangingSelectionResetsExtraction() async throws {
        let model = try await createdModel()
        let parent = directory.appendingPathComponent("out")
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        model.extract(try XCTUnwrap(model.job.result?.inputArchive), into: parent)
        await finish(model)
        XCTAssertNotNil(model.extraction.result)
        model.addFiles([try write("c.txt", "c")])
        XCTAssertNil(model.extraction.result)
    }

    func testSaveWritesNewFileAndRemembersIt() async throws {
        let model = try await createdModel()
        let data = try XCTUnwrap(model.job.result?.data)
        let destination = directory.appendingPathComponent("Archive.zip")
        model.save(data, to: destination)
        XCTAssertEqual(model.saved, destination)
        XCTAssertEqual(try Data(contentsOf: destination), data)
        XCTAssertNil(model.job.error)
    }

    func testSaveNeverOverwritesAndReportsError() async throws {
        let model = try await createdModel()
        let data = try XCTUnwrap(model.job.result?.data)
        let destination = try write("Archive.zip", "precious")
        model.save(data, to: destination)
        XCTAssertNil(model.saved)
        XCTAssertNotNil(model.job.error)
        XCTAssertEqual(try String(contentsOf: destination, encoding: .utf8), "precious")
    }

    func testCreateAfterSaveClearsSavedFlag() async throws {
        let model = try await createdModel()
        model.save(try XCTUnwrap(model.job.result?.data), to: directory.appendingPathComponent("Archive.zip"))
        XCTAssertNotNil(model.saved)
        model.createZIP()
        XCTAssertNil(model.saved)
        await finish(model)
    }

    func testCancelAllStopsRunningJobWithoutPublishing() throws {
        let model = ArchiveDeskModel()
        model.addFiles([try write("a.txt", "alpha")])
        model.createZIP()
        model.cancelAll()
        XCTAssertEqual(model.job.status, "Cancellation requested…")
    }

    /// A ZIP written to disk by a real Create, for inspection and drop tests.
    private func zipOnDisk(named name: String = "existing.zip") async throws -> URL {
        let source = try await createdModel()
        let zip = directory.appendingPathComponent(name)
        try XCTUnwrap(source.job.result?.data).write(to: zip)
        return zip
    }

    func testPlanFollowsListAndHiddenNameBlocksCreateUntilRemoved() throws {
        let model = ArchiveDeskModel()
        let kept = try write("a.txt", "alpha")
        let hidden = try write(".env", "SECRET=1")
        model.addFiles([kept, hidden])
        XCTAssertEqual(model.plan.rows.map(\.issue), [nil, .unsupportedName])
        XCTAssertFalse(model.canCreate)
        XCTAssertNotNil(model.plan.blockingReason)
        model.rowSelection = [hidden]
        XCTAssertTrue(model.canRemove)
        model.removeSelectedRows()
        XCTAssertEqual(model.selected, [kept])
        XCTAssertTrue(model.rowSelection.isEmpty)
        XCTAssertTrue(model.canCreate)
    }

    func testRemoveSelectedRowsAndClearListResetOutcomes() async throws {
        let model = try await createdModel()
        let (first, second) = (model.selected[0], model.selected[1])
        model.rowSelection = [first]
        model.removeSelectedRows()
        XCTAssertEqual(model.selected, [second])
        XCTAssertTrue(model.rowSelection.isEmpty)
        XCTAssertNil(model.job.result, "removing a row makes the manifest stale")
        model.clearList()
        XCTAssertTrue(model.selected.isEmpty)
        XCTAssertTrue(model.plan.rows.isEmpty)
        XCTAssertFalse(model.canClear)
    }

    func testRemoveAndClearAreNoOpsWhileBusy() throws {
        let model = ArchiveDeskModel()
        let a = try write("a.txt", "alpha")
        model.addFiles([a, try write("b.txt", "beta")])
        model.createZIP()
        model.rowSelection = [a]
        model.removeSelectedRows()
        model.clearList()
        XCTAssertEqual(model.selected.count, 2)
        model.cancelAll()
    }

    func testDropOfOneZIPInspectsItAndNamesAddFiles() async throws {
        let zip = try await zipOnDisk(named: "drop.zip")
        let model = ArchiveDeskModel()
        model.handleDrop([zip])
        XCTAssertTrue(model.selected.isEmpty)
        await finish(model)
        XCTAssertEqual(model.job.result?.entries.count, 2)
        XCTAssertNil(model.job.result?.data)
        XCTAssertEqual(model.notice, "Inspecting drop.zip. To put a ZIP inside a new archive, use Add files.")
    }

    func testDropOfFileAndFolderAddsFileAndNamesFolder() throws {
        let model = ArchiveDeskModel()
        let file = try write("a.txt", "alpha")
        let folder = directory.appendingPathComponent("Photos", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        model.handleDrop([file, folder])
        XCTAssertEqual(model.selected, [file])
        XCTAssertEqual(model.notice, "Not added: Photos. Folders and links can't go in a ZIP.")
    }

    func testDropIsIgnoredWhileBusy() throws {
        let model = ArchiveDeskModel()
        model.addFiles([try write("a.txt", "alpha")])
        model.createZIP()
        model.handleDrop([try write("b.txt", "beta")])
        XCTAssertEqual(model.selected.count, 1)
        XCTAssertNil(model.notice)
        model.cancelAll()
    }

    func testAvailabilityFollowsListAndOutcome() async throws {
        let model = ArchiveDeskModel()
        XCTAssertTrue(model.canAdd)
        XCTAssertTrue(model.canInspect)
        XCTAssertFalse(model.canCreate)
        XCTAssertFalse(model.canClear)
        XCTAssertFalse(model.canRemove)
        XCTAssertFalse(model.canSave)
        XCTAssertFalse(model.canExtract)

        model.addFiles([try write("a.txt", "alpha")])
        XCTAssertTrue(model.canCreate)
        XCTAssertTrue(model.canClear)
        model.rowSelection = Set(model.selected)
        XCTAssertTrue(model.canRemove)

        model.createZIP()
        XCTAssertFalse(model.canCreate, "busy disables Create")
        await finish(model)
        XCTAssertTrue(model.canSave)
        XCTAssertTrue(model.canExtract)

        let zip = try await zipOnDisk()
        model.inspectZIP(zip)
        await finish(model)
        XCTAssertFalse(model.canSave, "an inspected ZIP has no data to save")
        XCTAssertTrue(model.canExtract)
        XCTAssertFalse(model.canClear, "inspecting clears the list")
    }

    func testChooseFilesToAddUsesPickerSeam() throws {
        let model = ArchiveDeskModel()
        let picked = try write("a.txt", "alpha")
        model.pickFiles = { [picked] }
        model.chooseFilesToAdd()
        XCTAssertEqual(model.selected, [picked])
    }

    func testCancelledDestinationPickerSavesNothing() async throws {
        let model = try await createdModel()
        model.pickDestination = { nil }
        model.chooseDestinationAndSave()
        XCTAssertNil(model.saved)
        XCTAssertNil(model.job.error)
    }

    func testChosenDestinationSavesThroughSeam() async throws {
        let model = try await createdModel()
        let destination = directory.appendingPathComponent("Archive.zip")
        model.pickDestination = { destination }
        model.chooseDestinationAndSave()
        XCTAssertEqual(model.saved, destination)
        XCTAssertTrue(FileManager.default.fileExists(atPath: destination.path))
    }

    func testDeskRendersProblemRowAndNotice() throws {
        let model = ArchiveDeskModel()
        model.addFiles([try write("a.txt", "alpha"), try write(".env", "x")])
        model.handleDrop([try write("b.txt", "beta"), directory.appendingPathComponent("Missing", isDirectory: true)])
        XCTAssertGreaterThan(render(model).fittingSize.width, 0)
    }

    private func render(_ model: ArchiveDeskModel) -> NSHostingView<some View> {
        let host = NSHostingView(rootView: ArchiveDesk(model: model).frame(width: 900, height: 600))
        host.frame = NSRect(x: 0, y: 0, width: 900, height: 600)
        host.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        host.layoutSubtreeIfNeeded()
        return host
    }

    func testDeskRendersEmptyStateAndSceneBuilds() {
        XCTAssertGreaterThan(render(ArchiveDeskModel()).fittingSize.width, 0)
        _ = ArchiveFlowApp().body
    }

    func testDeskRendersSelectionList() throws {
        let model = ArchiveDeskModel()
        model.addFiles([try write("a.txt", "alpha")])
        XCTAssertGreaterThan(render(model).fittingSize.width, 0)
    }

    func testDeskRendersManifestWithSavedAndExtractedFolder() async throws {
        let model = try await createdModel()
        model.save(try XCTUnwrap(model.job.result?.data), to: directory.appendingPathComponent("Archive.zip"))
        let parent = directory.appendingPathComponent("out")
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        model.extract(try XCTUnwrap(model.job.result?.inputArchive), into: parent)
        await finish(model)
        XCTAssertNotNil(model.saved)
        XCTAssertNotNil(model.extraction.result)
        XCTAssertGreaterThan(render(model).fittingSize.width, 0)
    }

    func testDeskRendersInspectedManifestWithoutSaveRow() async throws {
        let source = try await createdModel()
        let zip = directory.appendingPathComponent("existing.zip")
        try XCTUnwrap(source.job.result?.data).write(to: zip)
        let model = ArchiveDeskModel()
        model.inspectZIP(zip)
        await finish(model)
        XCTAssertGreaterThan(render(model).fittingSize.width, 0)
    }

    func testDeskRendersErrorStatus() async throws {
        let model = ArchiveDeskModel()
        model.inspectZIP(directory.appendingPathComponent("missing.zip"))
        await finish(model)
        XCTAssertGreaterThan(render(model).fittingSize.width, 0)
    }
}
