import XCTest
@testable import Typecase
import FoundryCore
import FoundryFonts

@MainActor
final class LibraryModelPersistenceTests: ModelTestCase {
    func testFreshStoreStartsEmptyWithoutErrors() {
        let model = makeModel()
        XCTAssertTrue(model.faces.isEmpty)
        XCTAssertNil(model.error)
        XCTAssertNil(model.storeProblem)
        XCTAssertTrue(model.sourceWarnings.isEmpty)
        XCTAssertFalse(model.scanning)
    }

    func testSaveWritesFileUnderTypecaseFolderAndReloads() throws {
        let model = makeModel()
        let project = model.newProject(named: "Northwind")
        XCTAssertTrue(FileManager.default.fileExists(atPath: storeFile.path))
        let reloaded = makeModel()
        XCTAssertEqual(reloaded.project(project.id)?.name, "Northwind")
    }

    func testNewProjectUsesDefaultName() {
        let model = makeModel()
        XCTAssertEqual(model.newProject().name, "Untitled project")
        XCTAssertEqual(model.library.projects.count, 1)
    }

    func testCorruptStoreIsReportedAndNeverOverwritten() throws {
        try FileManager.default.createDirectory(at: storeFile.deletingLastPathComponent(), withIntermediateDirectories: true)
        let garbage = Data("{ not json".utf8)
        try garbage.write(to: storeFile)
        let model = makeModel()
        XCTAssertNotNil(model.storeProblem)
        XCTAssertTrue(model.error?.contains("Could not open the saved library") == true)
        XCTAssertTrue(model.error?.contains("will not save changes this session") == true)
        model.newProject(named: "Should not persist")
        model.save()
        XCTAssertEqual(try Data(contentsOf: storeFile), garbage, "the unreadable file must stay as it is")
    }

    func testNewerSchemaIsRefusedAndLeftUntouched() throws {
        try FileManager.default.createDirectory(at: storeFile.deletingLastPathComponent(), withIntermediateDirectories: true)
        var library = FontLibrary()
        library.schemaVersion = FontLibrary.currentSchema + 1
        try LibraryStore.save(library, to: storeFile)
        let before = try Data(contentsOf: storeFile)
        let model = makeModel()
        XCTAssertEqual(model.storeProblem, LibraryStoreError.newerSchema(library.schemaVersion).errorDescription)
        model.newProject()
        XCTAssertEqual(try Data(contentsOf: storeFile), before)
    }

    func testSaveFailureIsSurfacedToTheUser() throws {
        let model = makeModel()
        // Replace the store folder with a plain file so the directory cannot be created.
        try FileManager.default.removeItem(at: store)
        try Data().write(to: store)
        model.save()
        XCTAssertTrue(model.error?.hasPrefix("Could not save the library:") == true)
        try FileManager.default.removeItem(at: store)
        try FileManager.default.createDirectory(at: store, withIntermediateDirectories: true)
    }

    func testUnreachableSourceBookmarkBecomesAWarningAndKeepsTheSource() throws {
        try FileManager.default.createDirectory(at: storeFile.deletingLastPathComponent(), withIntermediateDirectories: true)
        let source = LibrarySource(path: "/Gone/Fonts", bookmark: Data("bogus".utf8))
        try LibraryStore.save(FontLibrary(sources: [source]), to: storeFile)
        let model = makeModel()
        XCTAssertEqual(model.library.sources, [source])
        XCTAssertEqual(model.sourceWarnings.count, 1)
        XCTAssertTrue(model.sourceWarnings[0].contains("/Gone/Fonts"))
        XCTAssertNil(model.error)
    }

    func testValidBookmarkRestoresSourceWithoutWarning() async throws {
        let (model, folder, _, _) = try await scannedModel()
        model.save()
        let reloaded = makeModel()
        XCTAssertEqual(reloaded.library.sources.map(\.path), [folder.path])
        XCTAssertTrue(reloaded.sourceWarnings.isEmpty)
        XCTAssertEqual(reloaded.faces.count, model.faces.count)
        XCTAssertEqual(reloaded.index.count, model.faces.count)
        reloaded.stopAccess()
    }

    func testFaceLookupById() async throws {
        let (model, _, _, _) = try await scannedModel()
        let first = try XCTUnwrap(model.faces.first)
        XCTAssertEqual(model.face(first.id), first)
        XCTAssertNil(model.face("/nope#0"))
    }

    func testStopAccessIsRepeatable() async throws {
        let (model, _, _, _) = try await scannedModel()
        model.stopAccess()
        model.stopAccess()
        XCTAssertFalse(model.faces.isEmpty)
    }
}

@MainActor
final class LibraryModelScanTests: ModelTestCase {
    func testAddSourceScansAndRecordsFacesAndStatus() async throws {
        let (model, folder, single, collection) = try await scannedModel()
        XCTAssertEqual(model.library.sources.map(\.path), [folder.path])
        let paths = Set(model.faces.map(\.filePath))
        XCTAssertTrue(paths.contains(single.resolvingSymlinksInPath().path) || paths.contains(single.path))
        XCTAssertGreaterThanOrEqual(model.faces.count, 3, "one single face plus a multi-face collection")
        XCTAssertTrue(model.faces.contains { $0.fileName == collection.lastPathComponent })
        XCTAssertTrue(model.status.contains("2 of 2 font files scanned"), model.status)
        XCTAssertFalse(model.scanning)
        XCTAssertEqual(model.index.count, model.faces.count)
        // Persisted
        XCTAssertEqual(try LibraryStore.load(from: storeFile).faces.count, model.faces.count)
    }

    func testAddingSameSourceTwiceKeepsOneSource() async throws {
        let (model, folder, _, _) = try await scannedModel()
        model.addSources([folder])
        try await waitForScan(model)
        XCTAssertEqual(model.library.sources.count, 1)
    }

    func testUnreadableFileIsRecordedAsIssue() async throws {
        let folder = work.appendingPathComponent("bad", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data(repeating: 7, count: 512).write(to: folder.appendingPathComponent("Broken.otf"))
        let model = makeModel()
        model.addSources([folder])
        try await waitForScan(model)
        XCTAssertTrue(model.faces.isEmpty)
        XCTAssertEqual(model.library.issues.map(\.fileName), ["Broken.otf"])
        XCTAssertTrue(model.status.contains("1 unreadable"), model.status)
    }

    func testMissingSourceStillScansAndKeepsAWarningWhenBookmarkFails() async throws {
        let missing = work.appendingPathComponent("does-not-exist")
        let model = makeModel()
        model.addSources([missing])
        XCTAssertEqual(model.sourceWarnings.count, 1)
        XCTAssertTrue(model.sourceWarnings[0].contains("does-not-exist"))
        XCTAssertTrue(model.library.sources.isEmpty, "no source is kept without a bookmark")
        try await waitForScan(model)
        XCTAssertTrue(model.faces.isEmpty)
    }

    func testScanIgnoresEmptyRootsAndConcurrentRequests() async throws {
        let model = makeModel()
        model.scan([])
        XCTAssertFalse(model.scanning)
        XCTAssertEqual(model.status, "")

        let folder = work.appendingPathComponent("one", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Fixtures.copy(Fixtures.ttf, to: folder, as: "A.ttf")
        model.scan([folder])
        XCTAssertTrue(model.scanning)
        XCTAssertEqual(model.status, "Scanning locally…")
        XCTAssertEqual(model.scanProgress, JobProgress(completed: 0, total: 0))
        // A second request while one is running is ignored.
        model.scan([work])
        try await waitForScan(model)
        XCTAssertEqual(model.faces.map(\.fileName), ["A.ttf"])
    }

    func testCancelWhileScanningReportsCancellingThenFinalSummary() async throws {
        let folder = work.appendingPathComponent("c", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for index in 0..<6 { try Fixtures.copy(Fixtures.ttf, to: folder, as: "F\(index).ttf") }
        let model = makeModel()
        model.scan([folder])
        model.cancelScan()
        XCTAssertEqual(model.status, "Cancelling… files already scanned will be kept.")
        try await waitForScan(model)
        XCTAssertFalse(model.scanning)
        XCTAssertNotEqual(model.status, "Cancelling… files already scanned will be kept.")
    }

    func testCancelWhenIdleChangesNothing() {
        let model = makeModel()
        model.cancelScan()
        XCTAssertEqual(model.status, "")
    }

    func testRescanAllDropsFacesOfDeletedFilesAndPicksUpNewOnes() async throws {
        let (model, folder, single, _) = try await scannedModel()
        let before = model.faces.count
        try FileManager.default.removeItem(at: single)
        try Fixtures.copy(Fixtures.ttf, to: folder, as: "Replacement.ttf")
        model.rescanAll()
        try await waitForScan(model)
        XCTAssertEqual(model.faces.count, before)
        XCTAssertFalse(model.faces.contains { $0.fileName == "Project Andale.ttf" })
        XCTAssertTrue(model.faces.contains { $0.fileName == "Replacement.ttf" })
    }

    func testRescanAllWithoutSourcesDoesNothing() {
        let model = makeModel()
        model.rescanAll()
        XCTAssertFalse(model.scanning)
    }

    func testRemoveSourceDropsItsFacesAndIssuesButNotFilesOrOtherSources() async throws {
        let (model, folder, single, _) = try await scannedModel()
        let other = work.appendingPathComponent("other", isDirectory: true)
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        try Fixtures.copy(Fixtures.ttf, to: other, as: "Keep.ttf")
        try Data(repeating: 1, count: 300).write(to: folder.appendingPathComponent("Bad.otf"))
        model.addSources([other])
        try await waitForScan(model)
        model.rescanAll()
        try await waitForScan(model)
        XCTAssertFalse(model.library.issues.isEmpty)

        let source = try XCTUnwrap(model.library.sources.first { $0.path == folder.path })
        model.removeSource(source)

        XCTAssertEqual(model.faces.map(\.fileName), ["Keep.ttf"])
        XCTAssertTrue(model.library.issues.isEmpty)
        XCTAssertEqual(model.library.sources.map(\.path), [other.path])
        XCTAssertEqual(model.status, "Removed \(folder.path) from the library. The font files were not touched.")
        XCTAssertTrue(FileManager.default.fileExists(atPath: single.path))
        XCTAssertEqual(model.index.count, model.faces.count)
    }

    func testRemoveSourceHandlesTrailingSlashPaths() {
        let model = makeModel()
        let source = LibrarySource(path: "/fonts/a/", bookmark: Data())
        model.library.sources = [source]
        model.library.faces = [Fixtures.face("In", path: "/fonts/a/x.otf"), Fixtures.face("Out", path: "/fonts/ab/y.otf")]
        model.removeSource(source)
        XCTAssertEqual(model.faces.map(\.familyName), ["Out"], "a sibling folder sharing a name prefix is untouched")
    }

    func testRemoveSourceMatchesFileSourceExactly() {
        let model = makeModel()
        let source = LibrarySource(path: "/fonts/one.otf", bookmark: Data())
        model.library.sources = [source]
        model.library.faces = [Fixtures.face("One", path: "/fonts/one.otf"), Fixtures.face("Two", path: "/fonts/one.otf.bak")]
        model.removeSource(source)
        XCTAssertEqual(model.faces.map(\.familyName), ["Two"])
    }
}

@MainActor
final class LibraryModelAddToProjectTests: ModelTestCase {
    private func seeded() -> (LibraryModel, FontFace, FontFace, FontFace) {
        let model = makeModel()
        let a = Fixtures.face("Alpha", path: "/fonts/a.otf")
        let b = Fixtures.face("Beta", path: "/fonts/b.otf")
        let c = Fixtures.face("Gamma", path: "/fonts/c.otf")
        model.library.faces = [a, b, c]
        return (model, a, b, c)
    }

    func testSelectedFaceIDsStartsEmpty() {
        let model = makeModel()
        XCTAssertTrue(model.selectedFaceIDs.isEmpty)
    }

    func testAddingNewFontsReportsTheCount() {
        let (model, a, b, _) = seeded()
        let project = model.newProject(named: "Northwind")
        model.add([a.id, b.id], to: project.id)
        XCTAssertEqual(model.project(project.id)?.faceIDs, [a.id, b.id])
        XCTAssertEqual(model.status, "2 fonts added to Northwind.")
    }

    func testSomeAlreadyInProjectIsReportedSeparately() {
        let (model, a, b, _) = seeded()
        let project = model.newProject(named: "Northwind")
        model.add([a.id], to: project.id)
        model.add([a.id, b.id], to: project.id)
        XCTAssertEqual(model.project(project.id)?.faceIDs, [a.id, b.id], "no duplicates are stored")
        XCTAssertEqual(model.status, "1 font added to Northwind, 1 already there.")
    }

    func testAllAlreadyInProjectSaysSo() {
        let (model, a, b, c) = seeded()
        let project = model.newProject(named: "Northwind")
        model.add([a.id, b.id, c.id], to: project.id)
        model.add([a.id, b.id, c.id], to: project.id)
        XCTAssertEqual(model.status, "All 3 fonts were already in Northwind.")
    }

    func testSingleFontAlreadyInProjectUsesSingularSentence() {
        let (model, a, _, _) = seeded()
        let project = model.newProject(named: "Northwind")
        model.add([a.id], to: project.id)
        model.add([a.id], to: project.id)
        XCTAssertEqual(model.status, "The font was already in Northwind.")
    }

    func testUnknownIDsAreIgnoredAndNotCounted() {
        let (model, a, _, _) = seeded()
        let project = model.newProject(named: "Northwind")
        model.add([a.id, "/nope#0"], to: project.id)
        XCTAssertEqual(model.project(project.id)?.faceIDs, [a.id])
        XCTAssertEqual(model.status, "1 font added to Northwind.")
        model.add(["/nope#0"], to: project.id)
        XCTAssertEqual(model.status, "0 fonts added to Northwind.")
    }

    func testDuplicateIDsInOneRequestCountOnce() {
        let (model, a, _, _) = seeded()
        let project = model.newProject(named: "Northwind")
        model.add([a.id, a.id], to: project.id)
        XCTAssertEqual(model.status, "1 font added to Northwind.")
        XCTAssertEqual(model.project(project.id)?.faceIDs, [a.id])
    }

    func testUnknownProjectChangesNothing() {
        let (model, a, _, _) = seeded()
        model.status = "before"
        model.add([a.id], to: UUID())
        XCTAssertEqual(model.status, "before")
    }
}
