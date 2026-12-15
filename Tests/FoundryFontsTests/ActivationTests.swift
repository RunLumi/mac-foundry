import Testing
import Foundation
@testable import FoundryFonts

extension ProcessFontRegistryTests {
    /// Uses `.process` scope only, so nothing leaks beyond the test process. Serialized with every other
    /// CoreText-registry test through `ProcessFontRegistryTests`, because registration is process-global.
    @Suite struct ActivationTests {
        @Test func processActivationMakesTheCopyResolveAndDeactivationReversesIt() async throws {
            let folder = try Fixtures.folder()
            defer { Fixtures.remove(folder) }
            let copy = try Fixtures.copy(Fixtures.ttf, to: folder, as: "Project Andale.ttf")
            let face = try #require(await FontScanner().scan([copy]).faces.first)
            let project = FontProject(name: "Test", faceIDs: [face.id])
            let activator = FontActivator(scope: .process)

            // The system already has AndaleMono, so before activation the name resolves elsewhere.
            #expect(FontResolution.check(face) == .otherFile(Fixtures.ttf.path))

            let on = await activator.activate(project.fileURLs(in: [face]))
            #expect(on.map(\.outcome) == [.done])
            // Observed: a process-scope registration takes precedence over the installed system copy.
            #expect(FontResolution.check(face) == .thisFile)

            let off = await activator.deactivate(project.fileURLs(in: [face]))
            #expect(off.map(\.outcome) == [.done])
            #expect(FontResolution.check(face) == .otherFile(Fixtures.ttf.path))
        }

        @Test func reportsPerFileErrorsFromCoreText() async throws {
            let folder = try Fixtures.folder()
            defer { Fixtures.remove(folder) }
            let good = try Fixtures.copy(Fixtures.ttc, to: folder, as: "Collection.ttc")
            let missing = folder.appendingPathComponent("Missing.otf")
            let corrupt = folder.appendingPathComponent("Corrupt.otf")
            try Fixtures.randomBytes(2048).write(to: corrupt)
            let activator = FontActivator(scope: .process)

            let first = await activator.activate([good, missing, corrupt])
            #expect(first.count == 3)
            #expect(first[0].outcome == .done)
            guard case .failed(let missingCode, _) = first[1].outcome else {
                Issue.record("missing file should fail, got \(first[1].outcome)"); return
            }
            #expect(missingCode == 101, "kCTFontManagerErrorFileNotFound")
            #expect(!first[2].outcome.succeeded, "random bytes cannot be registered")

            let again = await activator.activate([good])
            guard case .alreadyInState(let message) = again.first?.outcome else {
                Issue.record("expected already-registered, got \(String(describing: again.first?.outcome))"); return
            }
            #expect(message.localizedCaseInsensitiveContains("already"))

            #expect(await activator.deactivate([good]).first?.outcome == .done)
            let twice = await activator.deactivate([good])
            guard case .alreadyInState = twice.first?.outcome else {
                Issue.record("expected not-registered, got \(String(describing: twice.first?.outcome))"); return
            }
        }

        @Test func projectFilesAreDistinctPerFile() {
            let a = FontFace(filePath: "/f/Family.ttc", faceIndex: 0, familyName: "F", styleName: "R", fullName: "F R", postScriptName: "F-R")
            let b = FontFace(filePath: "/f/Family.ttc", faceIndex: 1, familyName: "F", styleName: "B", fullName: "F B", postScriptName: "F-B")
            let c = Fixtures.face("Other")
            let project = FontProject(name: "P").adding([a.id, b.id, c.id, a.id])
            #expect(project.faceIDs == [a.id, b.id, c.id])
            #expect(project.fileURLs(in: [a, b, c]).map(\.path) == ["/f/Family.ttc", c.filePath])
            #expect(project.removing([a.id]).faceIDs == [b.id, c.id])
        }
    }
}
