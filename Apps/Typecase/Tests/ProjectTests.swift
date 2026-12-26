import XCTest
@testable import Typecase
import FoundryFonts

@MainActor
final class LibraryModelProjectTests: ModelTestCase {
    private func modelWithFaces() -> LibraryModel {
        let model = makeModel()
        model.library.faces = [Fixtures.face("Alpha"), Fixtures.face("Beta")]
        return model
    }

    func testAddFiltersUnknownFacesAndDeduplicates() throws {
        let model = modelWithFaces()
        let project = model.newProject(named: "Drawer")
        let alpha = model.faces[0].id
        model.add([alpha, "/missing#0", alpha], to: project.id)
        XCTAssertEqual(model.project(project.id)?.faceIDs, [alpha])
        XCTAssertEqual(model.status, "1 font added to Drawer.")
        model.add([alpha], to: project.id)
        XCTAssertEqual(model.status, "The font was already in Drawer.", "re-adding a present face adds nothing")
        model.add(model.faces.map(\.id), to: project.id)
        XCTAssertEqual(model.status, "1 font added to Drawer, 1 already there.")
        XCTAssertEqual(model.project(project.id)?.faceIDs.count, 2)
    }

    func testAddToUnknownProjectIsIgnored() {
        let model = modelWithFaces()
        model.add([model.faces[0].id], to: UUID())
        XCTAssertEqual(model.status, "")
    }

    func testUpdatePersistsAndIgnoresUnknownProjects() throws {
        let model = modelWithFaces()
        var project = model.newProject(named: "Old")
        project.name = "New"
        project.clientName = "Client"
        model.update(project)
        XCTAssertEqual(makeModel().project(project.id)?.clientName, "Client")
        let ghost = FontProject(name: "Ghost")
        model.update(ghost)
        XCTAssertNil(model.project(ghost.id))
        XCTAssertEqual(model.library.projects.count, 1)
    }

    func testDeleteProjectRemovesItAndItsActivationResults() {
        let model = modelWithFaces()
        let keep = model.newProject(named: "Keep")
        let drop = model.newProject(named: "Drop")
        model.activation[drop.id] = ProjectActivation(requested: true, results: [], keptForOtherProjects: [])
        model.deleteProject(drop.id)
        XCTAssertEqual(model.library.projects.map(\.id), [keep.id])
        XCTAssertNil(model.activation[drop.id])
        XCTAssertNil(model.error)
    }

    func testActiveProjectCannotBeDeleted() {
        let model = modelWithFaces()
        let project = model.newProject()
        model.activeProjects.insert(project.id)
        model.deleteProject(project.id)
        XCTAssertNotNil(model.project(project.id))
        XCTAssertEqual(model.error, "Deactivate this project before deleting it, so its fonts are not left registered.")
    }

    func testLicenceUpsertInsertsThenReplacesAndDeletes() {
        let model = makeModel()
        var licence = LicenceRecord(vendor: "Foundry", families: ["Alpha"])
        model.upsert(licence)
        XCTAssertEqual(model.library.licences.count, 1)
        licence.vendor = "Renamed"
        model.upsert(licence)
        XCTAssertEqual(model.library.licences.map(\.vendor), ["Renamed"])
        XCTAssertEqual(makeModel().library.licences.map(\.vendor), ["Renamed"])
        model.deleteLicence(licence.id)
        XCTAssertTrue(model.library.licences.isEmpty)
        XCTAssertTrue(makeModel().library.licences.isEmpty)
        model.deleteLicence(UUID())
    }

    func testCoverageReflectsLicencesForTheProject() {
        let model = modelWithFaces()
        var project = model.newProject(named: "P")
        project = project.adding(model.faces.map(\.id))
        model.update(project)
        model.upsert(LicenceRecord(vendor: "V", families: ["Alpha"], type: .desktop, licensee: .studio))
        let result = model.coverage(for: project)
        XCTAssertEqual(result.count(.covered), 1, "Alpha has a studio licence for in-house work")
        XCTAssertEqual(result.count(.unknown), 1, "Beta has no licence record")
        XCTAssertTrue(result.missingFaceIDs.isEmpty)
    }
}

final class StatusPresentationTests: XCTestCase {
    func testCoverageStatusSymbolsAreDistinctAndShapeCoded() {
        XCTAssertEqual(CoverageStatus.covered.symbol, "checkmark.seal.fill")
        XCTAssertEqual(CoverageStatus.notCovered.symbol, "xmark.octagon.fill")
        XCTAssertEqual(CoverageStatus.unknown.symbol, "questionmark.diamond.fill")
        XCTAssertEqual(Set(CoverageStatus.allCases.map(\.symbol)).count, 3)
        XCTAssertEqual(Set(CoverageStatus.allCases.map { "\($0.tint)" }).count, 3, "colour is never the only cue")
        XCTAssertEqual(CoverageStatus.covered.tint, .green)
        XCTAssertEqual(CoverageStatus.notCovered.tint, .red)
        XCTAssertEqual(CoverageStatus.unknown.tint, .orange)
    }

    @MainActor func testStatusBadgeBuildsForEveryStatus() {
        for status in CoverageStatus.allCases { _ = StatusBadge(status: status).body }
    }

    func testBrandColoursResolveForLightAndDarkAppearances() {
        for name in [NSAppearance.Name.aqua, .darkAqua] {
            NSAppearance(named: name)!.performAsCurrentDrawingAppearance {
                for color in [CaseStyle.ink, CaseStyle.wood] {
                    XCTAssertNotNil(NSColor(color).usingColorSpace(.sRGB))
                }
            }
        }
        let light = NSAppearance(named: .aqua)!, dark = NSAppearance(named: .darkAqua)!
        var lightInk = NSColor.clear, darkInk = NSColor.clear
        light.performAsCurrentDrawingAppearance { lightInk = NSColor(CaseStyle.ink).usingColorSpace(.sRGB)! }
        dark.performAsCurrentDrawingAppearance { darkInk = NSColor(CaseStyle.ink).usingColorSpace(.sRGB)! }
        XCTAssertGreaterThan(darkInk.brightnessComponent, lightInk.brightnessComponent, "ink lightens on dark for contrast")
    }

    func testActivationOutcomeTextAndSymbol() {
        let cases: [(ActivationOutcome, String, String)] = [
            (.done, "Done", "checkmark.circle"),
            (.alreadyInState("already registered"), "No change: already registered", "equal.circle"),
            (.failed(code: 101, message: "File not found"), "Failed (101): File not found", "xmark.octagon"),
            (.unattributed("odd"), "Unconfirmed: odd", "questionmark.circle"),
        ]
        for (outcome, text, symbol) in cases {
            XCTAssertEqual(outcome.text, text)
            XCTAssertEqual(outcome.symbol, symbol)
        }
    }

    func testFaceResolutionTextAndSymbol() {
        XCTAssertEqual(FaceResolution.thisFile.text, "Active: apps get this file")
        XCTAssertEqual(FaceResolution.thisFile.symbol, "checkmark.circle.fill")
        XCTAssertEqual(FaceResolution.otherFile("/x/y.ttf").text, "Another copy answers to this name: /x/y.ttf")
        XCTAssertEqual(FaceResolution.otherFile("/x").symbol, "exclamationmark.triangle")
        XCTAssertEqual(FaceResolution.unavailable.text, "Not active")
        XCTAssertEqual(FaceResolution.unavailable.symbol, "circle.dashed")
    }

    func testProblemSnapshotFindsDuplicatesAndGaps() {
        let one = Fixtures.face("Dup", "Regular", path: "/a/Dup.otf", sha: "11")
        let two = Fixtures.face("Dup", "Regular", path: "/b/Dup.otf", sha: "11")
        let snapshot = ProblemSnapshot.compute([one, two])
        XCTAssertEqual(snapshot.groups.count, 1)
        XCTAssertEqual(snapshot.groups.first?.kind, .duplicate)
        XCTAssertEqual(snapshot.groups.first?.faces.count, 2)
        XCTAssertNotNil(snapshot.clashes)
        XCTAssertNotNil(snapshot.gaps)
        let empty = ProblemSnapshot.compute([])
        XCTAssertTrue(empty.groups.isEmpty && empty.clashes.isEmpty && empty.gaps.isEmpty)
    }
}
