import Testing
import Foundation
@testable import FoundryFonts

@Suite struct ProblemsTests {
    @Test func identicalCopiesAreDuplicatesNotConflicts() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        try Fixtures.copy(Fixtures.ttf, to: folder, as: "a/Andale Mono.ttf")
        try Fixtures.copy(Fixtures.ttf, to: folder, as: "b/Andale Mono copy.ttf")
        let report = await FontScanner().scan([folder])

        let groups = FontProblems.duplicates(in: report.faces)
        #expect(groups.count == 1)
        let group = try #require(groups.first)
        #expect(group.kind == .duplicate && group.postScriptName == "AndaleMono")
        #expect(group.faces.count == 2 && group.distinctFiles == 1)
    }

    @Test func samePostScriptNameWithDifferentBytesIsAConflict() {
        let faces = [
            Fixtures.face("Brand Sans", ps: "BrandSans-Regular", path: "/a/BrandSans.otf", sha: "111"),
            Fixtures.face("Brand Sans", ps: "BrandSans-Regular", path: "/b/BrandSans-v2.otf", sha: "222"),
            Fixtures.face("Brand Sans", ps: "BrandSans-Regular", path: "/c/BrandSans.otf", sha: "111"),
            Fixtures.face("Other", ps: "Other-Regular", path: "/a/Other.otf", sha: "333"),
            Fixtures.face("Other", ps: "Other-Regular", path: "/b/Other.otf", sha: "333"),
            Fixtures.face("Solo", path: "/a/Solo.otf", sha: "444")
        ]
        let groups = FontProblems.duplicates(in: faces)
        #expect(groups.map(\.postScriptName) == ["BrandSans-Regular", "Other-Regular"], "conflicts sort first")
        #expect(groups.map(\.kind) == [.conflict, .duplicate])
        #expect(groups.first?.distinctFiles == 2)
    }

    @Test func faceResolvingToItsOwnFileIsNotAClash() {
        let face = Fixtures.face("Mine", ps: "Mine-Regular", path: "/fonts/Mine.otf")
        let ownFile = InstalledFontLookup { _ in "/fonts/Mine.otf" }
        let elsewhere = InstalledFontLookup { _ in "/Library/Fonts/Mine.otf" }
        #expect(FontProblems.installedClashes(in: [face], lookup: ownFile).isEmpty)
        #expect(FontProblems.installedClashes(in: [face], lookup: elsewhere).first?.isSystemFont == false)
    }

    @Test func familyGapsAreHeuristicAndCheap() {
        let faces = [
            Fixtures.face("Complete", "Regular"), Fixtures.face("Complete", "Italic", italic: true),
            Fixtures.face("Complete", "Bold", weight: 0.4), Fixtures.face("Complete", "Bold Italic", weight: 0.4, italic: true),
            Fixtures.face("Partial", "Regular"), Fixtures.face("Partial", "Italic", italic: true),
            Fixtures.face("Partial", "Bold", weight: 0.4),
            Fixtures.face("Display", "Black", weight: 0.62)
        ]
        let gaps = FontProblems.familyGaps(in: faces)
        #expect(gaps == [
            FamilyGap(family: "Display", note: "No upright regular-weight style"),
            FamilyGap(family: "Partial", note: "No italic for: Bold")
        ])
    }
}

extension ProcessFontRegistryTests {
    /// Reads real installed-font resolution, so it must not overlap ActivationTests' process-scope registration
    /// of a copy of the same system font (that once made "Baghdad" resolve to a temporary Collection.ttc).
    @Suite struct InstalledClashTests {
        @Test func detectsClashWithInstalledSystemFont() async throws {
            let folder = try Fixtures.folder()
            defer { Fixtures.remove(folder) }
            try Fixtures.copy(Fixtures.ttc, to: folder)
            let report = await FontScanner().scan([folder])
            let clashes = FontProblems.installedClashes(in: report.faces)
            let baghdad = try #require(clashes.first { $0.face.postScriptName == "Baghdad" })
            #expect(baghdad.isSystemFont)
            #expect(baghdad.installedPath == Fixtures.ttc.path)
            #expect(!clashes.contains { $0.face.postScriptName.hasPrefix(".") }, "hidden companion face is not installed by name")
        }
    }
}
