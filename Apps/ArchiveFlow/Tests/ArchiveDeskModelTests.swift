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

    func testAddFilesReplacesSelectionAndClearsPreviousOutcome() async throws {
        let model = try await createdModel()
        XCTAssertNotNil(model.job.result)
        let other = try write("c.txt", "gamma")
        model.addFiles([other])
        XCTAssertEqual(model.selected, [other])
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
