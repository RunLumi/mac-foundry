import Foundation
import XCTest
@testable import CueSheet

/// Pure list behaviour. No files or defaults are touched.
final class RecentProjectsValueTests: XCTestCase {
    private func url(_ name: String) -> URL {
        URL(fileURLWithPath: "/Synthetic/Projects/\(name).cuesheet")
    }

    func testNotingPutsNewestFirst() {
        let list = RecentProjects().noting(url("a")).noting(url("b"))
        XCTAssertEqual(list.urls, [url("b"), url("a")])
    }

    func testNotingTheSameFileMovesItToFrontWithoutDuplicating() {
        let list = RecentProjects().noting(url("a")).noting(url("b")).noting(url("a"))
        XCTAssertEqual(list.urls, [url("a"), url("b")])
    }

    func testDedupesByStandardizedPath() {
        let direct = url("a")
        let spelledWithDotDot = URL(fileURLWithPath: "/Synthetic/Projects/../Projects/a.cuesheet")
        let list = RecentProjects().noting(direct).noting(spelledWithDotDot)
        XCTAssertEqual(list.urls.count, 1)
        XCTAssertEqual(list.urls.first?.standardizedFileURL.path, direct.path)
    }

    func testCapsAtTenDroppingTheOldest() {
        var list = RecentProjects()
        for index in 1...12 {
            list = list.noting(url("p\(index)"))
        }
        XCTAssertEqual(list.urls.count, RecentProjects.limit)
        XCTAssertEqual(list.urls.first, url("p12"))
        XCTAssertEqual(list.urls.last, url("p3"))
    }

    func testInitFromArrayDedupesAndCaps() {
        let urls = (1...15).map { url("p\($0)") } + [url("p1")]
        let list = RecentProjects(urls: urls)
        XCTAssertEqual(list.urls.count, RecentProjects.limit)
        XCTAssertEqual(Set(list.urls.map(\.path)).count, RecentProjects.limit)
        XCTAssertEqual(list.urls.first, url("p1"))
    }

    func testNotingReturnsANewValueAndLeavesTheOriginalAlone() {
        let original = RecentProjects().noting(url("a"))
        let updated = original.noting(url("b"))
        XCTAssertEqual(original.urls, [url("a")])
        XCTAssertEqual(updated.urls, [url("b"), url("a")])
    }

    func testRemovingDropsOnlyThatFile() {
        let list = RecentProjects().noting(url("a")).noting(url("b")).noting(url("c"))
        let removed = list.removing(url("b"))
        XCTAssertEqual(removed.urls, [url("c"), url("a")])
        XCTAssertEqual(list.removing(url("missing")), list)
    }

    func testClearingEmptiesTheList() {
        let list = RecentProjects().noting(url("a")).noting(url("b"))
        XCTAssertTrue(list.clearing().urls.isEmpty)
        XCTAssertEqual(list.urls.count, 2)
    }
}

/// Persistence through a throwaway UserDefaults suite and synthetic files in a temporary folder.
@MainActor
final class RecentProjectsStoreTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!
    private var folder: URL!

    override func setUp() async throws {
        suiteName = "CueSheetRecentTests-\(UUID().uuidString)"
        guard let suiteDefaults = UserDefaults(suiteName: suiteName) else {
            throw NSError(domain: "CueSheetTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not create the temporary UserDefaults suite."])
        }
        defaults = suiteDefaults
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("cuesheet-recent-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: folder)
    }

    /// A synthetic file. Its bytes are never read by the list.
    private func makeFile(_ name: String) throws -> URL {
        let url = folder.appendingPathComponent("\(name).cuesheet")
        try Data("synthetic".utf8).write(to: url)
        return url
    }

    /// A real project file written by the store, so a later open can succeed.
    private func makeProjectFile(_ name: String) throws -> URL {
        let url = folder.appendingPathComponent("\(name).cuesheet")
        let sheet = SheetStore(sheet: CueSheet(production: "Harbor Lights", episode: "104", rate: .fps24))
        try SheetProjectWriter.write(try sheet.projectData(), to: url)
        return url
    }

    private func relaunch() -> RecentProjectsStore {
        RecentProjectsStore(defaults: defaults)
    }

    private func names(_ store: RecentProjectsStore) -> [String] {
        store.projects.urls.map { $0.deletingPathExtension().lastPathComponent }
    }

    // MARK: - Recording and persistence

    func testNotedFilesComeBackNewestFirstAfterRelaunch() throws {
        let store = relaunch()
        store.note(try makeFile("first"))
        store.note(try makeFile("second"))
        XCTAssertEqual(names(relaunch()), ["second", "first"])
    }

    func testOnlyBookmarkDataIsWrittenToDefaults() throws {
        let store = relaunch()
        store.note(try makeFile("only"))
        let stored = try XCTUnwrap(defaults.array(forKey: RecentProjectsStore.defaultsKey))
        XCTAssertEqual(stored.count, 1)
        XCTAssertTrue(stored.allSatisfy { $0 is Data })
    }

    func testListingIsCappedAtTenAcrossRelaunch() throws {
        let store = relaunch()
        for index in 1...12 {
            store.note(try makeFile("p\(index)"))
        }
        let reloaded = relaunch()
        XCTAssertEqual(reloaded.projects.urls.count, RecentProjects.limit)
        XCTAssertEqual(names(reloaded).first, "p12")
    }

    func testRemoveAndClearPersist() throws {
        let store = relaunch()
        let first = try makeFile("first")
        store.note(first)
        store.note(try makeFile("second"))

        store.remove(first)
        XCTAssertEqual(names(relaunch()), ["second"])

        store.clear()
        XCTAssertTrue(relaunch().projects.urls.isEmpty)
    }

    // MARK: - Skipping entries

    func testMissingFileIsSkippedOnRelaunch() throws {
        let store = relaunch()
        store.note(try makeFile("kept"))
        let gone = try makeFile("gone")
        store.note(gone)
        try FileManager.default.removeItem(at: gone)

        XCTAssertEqual(names(relaunch()), ["kept"])
    }

    func testBookmarkThatDoesNotResolveIsSkipped() throws {
        let store = relaunch()
        store.note(try makeFile("valid"))
        let valid = try XCTUnwrap(defaults.array(forKey: RecentProjectsStore.defaultsKey)?.first as? Data)
        defaults.set([Data([0x00, 0x01, 0x02, 0x03]), valid], forKey: RecentProjectsStore.defaultsKey)

        XCTAssertEqual(names(relaunch()), ["valid"])
    }

    func testOpeningAMissingFileRemovesItFromRecents() async throws {
        let recents = relaunch()
        let file = try makeProjectFile("moved")
        recents.note(file)
        try FileManager.default.removeItem(at: file)

        let sheet = SheetStore(recentProjects: recents)
        await sheet.openProjectFile(at: file)

        XCTAssertNotNil(sheet.errorMessage)
        XCTAssertTrue(recents.projects.urls.isEmpty)
        XCTAssertTrue(relaunch().projects.urls.isEmpty)
    }

    func testFailedOpenOfAnExistingFileKeepsItListed() async throws {
        let recents = relaunch()
        let file = try makeFile("corrupt")
        recents.note(file)

        let sheet = SheetStore(recentProjects: recents)
        await sheet.openProjectFile(at: file)

        XCTAssertNotNil(sheet.errorMessage)
        XCTAssertEqual(recents.projects.urls.count, 1)
    }

    func testSuccessfulOpenRecordsTheFile() async throws {
        let recents = relaunch()
        let file = try makeProjectFile("opened")

        let sheet = SheetStore(recentProjects: recents)
        await sheet.openProjectFile(at: file)

        XCTAssertNil(sheet.errorMessage)
        XCTAssertEqual(names(relaunch()), ["opened"])
    }
}
