import XCTest
@testable import Typecase
import FoundryFonts

/// Activation runs at process scope only (see `ModelTestCase.makeModel`), so nothing is registered
/// beyond the test process, and each test deactivates what it activated.
@MainActor
final class LibraryModelActivationTests: ModelTestCase {
    private func project(_ model: LibraryModel, faces: [FontFace], name: String = "P") -> FontProject {
        let project = model.newProject(named: name)
        model.add(faces.map(\.id), to: project.id)
        return model.project(project.id)!
    }

    func testProjectWithNoFilesReportsNothingToActivate() async {
        let model = makeModel()
        let project = model.newProject(named: "Empty")
        await model.setActive(project.id, true)
        XCTAssertEqual(model.status, "Empty has no fonts to activate.")
        XCTAssertTrue(model.activeProjects.isEmpty)
        XCTAssertNil(model.activation[project.id])
    }

    func testUnknownProjectIsIgnored() async {
        let model = makeModel()
        await model.setActive(UUID(), true)
        XCTAssertEqual(model.status, "")
    }

    func testActivateThenDeactivateRoundTrip() async throws {
        let (model, _, single, _) = try await scannedModel()
        let face = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let drawer = project(model, faces: [face])

        await model.setActive(drawer.id, true)
        XCTAssertTrue(model.activeProjects.contains(drawer.id))
        XCTAssertEqual(model.activation[drawer.id]?.requested, true)
        XCTAssertEqual(model.activation[drawer.id]?.results.map(\.outcome), [.done])
        XCTAssertEqual(model.status, "P: 1 of 1 file activated.")
        XCTAssertEqual(model.resolutions[face.id], .thisFile, "verify runs after activation")

        await model.setActive(drawer.id, false)
        XCTAssertFalse(model.activeProjects.contains(drawer.id))
        XCTAssertEqual(model.activation[drawer.id]?.requested, false)
        XCTAssertEqual(model.activation[drawer.id]?.keptForOtherProjects, [])
        XCTAssertEqual(model.status, "P: 1 of 1 file deactivated.")
        XCTAssertNotEqual(model.resolutions[face.id], .thisFile)
    }

    func testActivatingTwiceReportsNoChangeButStillSucceeds() async throws {
        let (model, _, single, _) = try await scannedModel()
        let face = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let drawer = project(model, faces: [face])
        await model.setActive(drawer.id, true)
        await model.setActive(drawer.id, true)
        guard case .alreadyInState = model.activation[drawer.id]?.results.first?.outcome else {
            return XCTFail("expected already-registered, got \(String(describing: model.activation[drawer.id]))")
        }
        XCTAssertTrue(model.activeProjects.contains(drawer.id))
        await model.setActive(drawer.id, false)
    }

    func testCollectionFileIsActivatedOncePerFile() async throws {
        let (model, _, _, collection) = try await scannedModel()
        let faces = model.faces.filter { $0.fileName == collection.lastPathComponent }
        XCTAssertGreaterThan(faces.count, 1)
        let drawer = project(model, faces: faces)
        await model.setActive(drawer.id, true)
        XCTAssertEqual(model.activation[drawer.id]?.results.count, 1)
        XCTAssertEqual(model.status, "P: 1 of 1 file activated.")
        XCTAssertTrue(faces.contains { model.resolutions[$0.id] == .thisFile }, "the visible faces of the collection resolve to it")
        await model.setActive(drawer.id, false)
    }

    func testFailedActivationLeavesProjectInactiveAndCountsFailures() async throws {
        let (model, _, single, _) = try await scannedModel()
        let face = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let drawer = project(model, faces: [face])
        try FileManager.default.removeItem(at: single)
        await model.setActive(drawer.id, true)
        XCTAssertFalse(model.activeProjects.contains(drawer.id))
        XCTAssertEqual(model.status, "P: 0 of 1 file activated, 1 failed.")
        guard case .failed(let code, _) = model.activation[drawer.id]?.results.first?.outcome else {
            return XCTFail("expected a failure")
        }
        XCTAssertEqual(code, 101)
    }

    func testPartialActivationStillMarksProjectActive() async throws {
        let (model, _, single, collection) = try await scannedModel()
        let faces = model.faces.filter { $0.fileName == single.lastPathComponent || $0.fileName == collection.lastPathComponent }
        let drawer = project(model, faces: faces)
        try FileManager.default.removeItem(at: single)
        await model.setActive(drawer.id, true)
        XCTAssertTrue(model.activeProjects.contains(drawer.id), "one file registered, so the project must be deactivated before deleting")
        XCTAssertEqual(model.status, "P: 1 of 2 files activated, 1 failed.")
        await model.setActive(drawer.id, false)
    }

    func testDeactivationKeepsFilesStillUsedByOtherActiveProjects() async throws {
        let (model, _, single, collection) = try await scannedModel()
        let shared = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let own = try XCTUnwrap(model.faces.first { $0.fileName == collection.lastPathComponent })
        let first = project(model, faces: [shared, own], name: "First")
        let second = project(model, faces: [shared], name: "Second")
        await model.setActive(first.id, true)
        await model.setActive(second.id, true)

        await model.setActive(first.id, false)
        XCTAssertEqual(model.activation[first.id]?.keptForOtherProjects, [single.lastPathComponent])
        XCTAssertEqual(model.activation[first.id]?.results.count, 1, "only the unshared file is released")
        XCTAssertEqual(model.status, "First: 1 of 1 file deactivated. 1 file stays active for other projects.")
        XCTAssertEqual(model.resolutions[shared.id], .thisFile)
        XCTAssertFalse(model.activeProjects.contains(first.id))
        XCTAssertTrue(model.activeProjects.contains(second.id))

        await model.setActive(second.id, false)
        XCTAssertEqual(model.activation[second.id]?.keptForOtherProjects, [])
    }

    func testSeveralKeptFilesArePluralised() async throws {
        let (model, _, single, collection) = try await scannedModel()
        let faces = model.faces.filter { $0.fileName == single.lastPathComponent || $0.fileName == collection.lastPathComponent }
        let first = project(model, faces: faces, name: "First")
        let second = project(model, faces: faces, name: "Second")
        await model.setActive(first.id, true)
        await model.setActive(second.id, true)
        await model.setActive(first.id, false)
        XCTAssertEqual(model.activation[first.id]?.keptForOtherProjects.count, 2)
        XCTAssertTrue(model.status.hasSuffix(" 2 files stay active for other projects."), model.status)
        XCTAssertEqual(model.activation[first.id]?.results.count, 0)
        await model.setActive(second.id, false)
    }

    func testDeactivatingAnUnregisteredProjectIsANoChangeAndClearsItsActiveMark() async throws {
        let (model, _, single, _) = try await scannedModel()
        let face = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let drawer = project(model, faces: [face])
        model.activeProjects.insert(drawer.id)
        await model.setActive(drawer.id, false)
        guard case .alreadyInState = model.activation[drawer.id]?.results.first?.outcome else {
            return XCTFail("expected not-registered")
        }
        XCTAssertFalse(model.activeProjects.contains(drawer.id))
        XCTAssertEqual(model.status, "P: 1 of 1 file deactivated.")
        model.deleteProject(drawer.id)
        XCTAssertNil(model.project(drawer.id))
    }

    func testVerifyFaceAndProjectRecordResolutions() async throws {
        let (model, _, single, _) = try await scannedModel()
        let face = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let drawer = project(model, faces: [face])
        model.verify(face)
        XCTAssertEqual(model.resolutions[face.id], .otherFile(Fixtures.ttf.path))
        model.resolutions[face.id] = nil
        model.verify(drawer)
        XCTAssertEqual(model.resolutions[face.id], .otherFile(Fixtures.ttf.path))
        let unknown = Fixtures.face("Nonexistent Family", "Zzz")
        model.verify(unknown)
        XCTAssertEqual(model.resolutions[unknown.id], .unavailable)
    }

    func testRelaunchDetectsProjectsWhoseFontsAreStillRegistered() async throws {
        let (model, _, single, _) = try await scannedModel()
        let face = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let drawer = project(model, faces: [face])
        let idle = project(model, faces: [], name: "Idle")
        await model.setActive(drawer.id, true)
        model.save()

        let relaunched = makeModel()
        XCTAssertEqual(relaunched.activeProjects, [drawer.id])
        XCTAssertFalse(relaunched.activeProjects.contains(idle.id))

        await model.setActive(drawer.id, false)
        XCTAssertTrue(makeModel().activeProjects.isEmpty)
    }

    func testSpecimenFontsAreRenderedFromFileWithoutActivationAndCached() async throws {
        let (model, _, single, _) = try await scannedModel()
        let face = try XCTUnwrap(model.faces.first { $0.fileName == single.lastPathComponent })
        let fonts = SpecimenFonts.shared
        XCTAssertNotNil(fonts.font(for: face, size: 24))
        XCTAssertNotNil(fonts.font(for: face, size: 24), "second call is served from the cache")
        XCTAssertNotEqual(model.resolutions[face.id], .thisFile, "previewing never activates")
        let ghost = Fixtures.face("Ghost", path: "/no/such/Ghost.otf")
        XCTAssertNil(fonts.font(for: ghost, size: 12))
        XCTAssertNil(fonts.font(for: ghost, size: 12), "a missing face is remembered")
    }
}
