import Testing
import Foundation
@testable import FoundryFonts

@Suite struct StoreTests {
    @Test func saveLoadRoundTrip() throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        let file = folder.appendingPathComponent("Application Support/Typecase/library.json")
        let faces = [Fixtures.face("Open Serif"), Fixtures.face("Open Serif", "Italic", italic: true)]
        let licence = LicenceRecord(vendor: "Example", families: ["Open Serif"], type: .web, seats: 3,
                                    licensee: .client("Acme Co"), coveredClients: ["Beta"], purchaseDate: Fixtures.fixedDate,
                                    orderReference: "INV-9", documentPath: "/x/EULA.pdf", documentBookmark: Data([1, 2, 3]), notes: "n")
        let library = FontLibrary(
            sources: [LibrarySource(path: folder.path, bookmark: try PlainBookmarks().makeBookmark(for: folder))],
            faces: faces, issues: [ScanIssue(filePath: "/bad.otf", reason: "damaged")],
            projects: [FontProject(name: "P", clientName: "Acme Co", requiredUse: .web, faceIDs: faces.map(\.id))],
            licences: [licence])

        try LibraryStore.save(library, to: file)
        #expect(try LibraryStore.load(from: file) == library)
        try LibraryStore.save(library, to: file)
        #expect(try LibraryStore.load(from: file) == library, "atomic overwrite of an existing library")
        #expect(try LibraryStore.load(from: folder.appendingPathComponent("none.json")) == FontLibrary())
    }

    @Test func refusesNewerSchemaWithoutTouchingIt() throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        let file = folder.appendingPathComponent("library.json")
        var future = FontLibrary()
        future.schemaVersion = 99
        try LibraryStore.save(future, to: file)
        let before = try Data(contentsOf: file)
        #expect(throws: LibraryStoreError.newerSchema(99)) { try LibraryStore.load(from: file) }
        #expect(try Data(contentsOf: file) == before)
    }

    @Test func bookmarksResolveAndFollowAMovedFolder() throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        let fonts = folder.appendingPathComponent("Fonts", isDirectory: true)
        try FileManager.default.createDirectory(at: fonts, withIntermediateDirectories: true)
        let coder = PlainBookmarks()
        let source = LibrarySource(path: fonts.path, bookmark: try coder.makeBookmark(for: fonts))
        let gone = LibrarySource(path: "/nowhere", bookmark: Data("junk".utf8))

        let first = SourceAccess.resolve([source, gone], using: coder)
        #expect(first[0].state == .available && first[0].url?.lastPathComponent == "Fonts")
        guard case .unavailable(let message) = first[1].state else { Issue.record("junk bookmark should fail"); return }
        #expect(message.contains("/nowhere"))

        let moved = folder.appendingPathComponent("Renamed Fonts", isDirectory: true)
        try FileManager.default.moveItem(at: fonts, to: moved)
        let after = try #require(SourceAccess.resolve([source], using: coder).first)
        #expect(after.url?.lastPathComponent == "Renamed Fonts")
        if after.state == .refreshed { #expect(after.source.path.hasSuffix("Renamed Fonts")) }
    }

    @Test func mergeReplacesRescannedRootAndKeepsUnreachedFilesOnCancel() {
        let old = [Fixtures.face("A", path: "/lib/A.otf"), Fixtures.face("B", path: "/lib/B.otf"), Fixtures.face("C", path: "/other/C.otf")]
        let library = FontLibrary(faces: old)
        let fresh = Fixtures.face("A", "Bold", path: "/lib/A.otf")
        let complete = ScanReport(faces: [fresh], issues: [], filesFound: 1, filesScanned: 1, cancelled: false)
        let root = URL(fileURLWithPath: "/lib")
        #expect(library.merging(complete, roots: [root]).faces.map(\.filePath).sorted() == ["/lib/A.otf", "/other/C.otf"])
        let partial = ScanReport(faces: [fresh], issues: [], filesFound: 2, filesScanned: 1, cancelled: true)
        #expect(library.merging(partial, roots: [root]).faces.map(\.filePath).sorted() == ["/lib/A.otf", "/lib/B.otf", "/other/C.otf"])
    }
}

@Suite struct SearchTests {
    static func synthetic(_ count: Int) -> [FontFace] {
        let styles = ["Regular", "Italic", "Bold", "Bold Italic", "Light", "Medium", "Black", "Condensed", "Thin", "Heavy"]
        return (0..<count).map { index in
            let style = styles[index % styles.count]
            return Fixtures.face("Family \(index / styles.count)", style, path: "/lib/f\(index).otf",
                                 sha: String(index), italic: style.contains("Italic"))
        }
    }

    @Test func filtersByQueryFamilyStyleProjectAndStatus() {
        let faces = Self.synthetic(100) + [Fixtures.face("Société Grotesk", "Bold")]
        let index = FontSearchIndex(faces: faces)
        #expect(index.search(FontFilter(query: "societe")).count == 1, "diacritic-insensitive")
        #expect(index.search(FontFilter(query: "family3-bold")).count == 2)
        #expect(index.search(FontFilter(query: "bold italic family")).count == 10, "every token must match")
        #expect(index.search(FontFilter(family: "Family 3")).count == 10)
        #expect(index.search(FontFilter(style: "bold italic")).count == 10)
        let project = FontProject(name: "P", faceIDs: [faces[0].id, faces[1].id])
        #expect(index.search(FontFilter(projectID: project.id), projects: [project]).map(\.id) == project.faceIDs)
        #expect(index.search(FontFilter(projectID: UUID()), projects: [project]).isEmpty)
        let statuses = [faces[0].id: CoverageStatus.covered]
        #expect(index.search(FontFilter(status: .covered), statuses: statuses).count == 1)
        #expect(index.search(FontFilter(status: .unknown), statuses: statuses).count == faces.count - 1)
        #expect(index.families.count == 11 && index.styles.count == 10)
    }

    @Test func searchOverTenThousandFacesStaysFast() {
        let faces = Self.synthetic(10_000)
        let clock = ContinuousClock()
        var index: FontSearchIndex?
        let build = clock.measure { index = FontSearchIndex(faces: faces) }
        guard let index else { Issue.record("index not built"); return }
        let licences = [LicenceRecord(vendor: "V", families: (0..<300).map { "Family \($0)" })]
        var hits: [Int] = []
        let queries = clock.measure {
            let statuses = CoverageCheck.statusMap(faces: faces, client: nil, use: nil, licences: licences)
            hits.append(index.search(FontFilter(query: "family99-")).count)
            hits.append(index.search(FontFilter(query: "bold ital")).count)
            hits.append(index.search(FontFilter(style: "Black", status: .covered), statuses: statuses).count)
            hits.append(index.search(FontFilter(query: "zzz-no-match")).count)
        }
        #expect(hits == [10, 1000, 300, 0])
        // Debug-build bounds with a wide margin; record measured values in RELEASE-EVIDENCE.md.
        #expect(build < .seconds(2), "index build took \(build)")
        #expect(queries < .seconds(1), "status map + four searches took \(queries)")
        print("10k search: build \(build), status map + 4 queries \(queries)")
    }
}
