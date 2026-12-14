import XCTest
@testable import Draw

@MainActor final class DocumentTests: XCTestCase {
    func testApplyIsOneUndoStepAndRedoWorks() {
        let document = DrawDocument(job: Fixture.job())
        let undo = UndoManager()
        undo.groupsByEvent = false
        let edited = Fixture.billed(document.job, app: 0, work: [Fixture.piping: 500])
        undo.beginUndoGrouping()
        document.apply(edited, "Edit This Period", undoManager: undo)
        undo.endUndoGrouping()
        XCTAssertEqual(document.job, edited)
        XCTAssertEqual(undo.undoActionName, "Edit This Period")
        undo.undo()
        XCTAssertEqual(document.job, Fixture.job())
        undo.redo()
        XCTAssertEqual(document.job, edited)
    }

    func testNoChangeRegistersNothing() {
        let document = DrawDocument(job: Fixture.job())
        let undo = UndoManager()
        document.apply(Fixture.job(), "Nothing", undoManager: undo)
        XCTAssertFalse(undo.canUndo)
        document.apply(Fixture.job(), "Nothing", undoManager: nil)
    }

    func testADragIsASingleUndoStep() {
        let document = DrawDocument(job: Fixture.job())
        let undo = UndoManager()
        undo.groupsByEvent = false
        for amount in [100, 200, 300] as [Cents] {
            document.drag(Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: amount]))
        }
        undo.beginUndoGrouping()
        document.endDrag("Set Progress", undoManager: undo)
        undo.endUndoGrouping()
        XCTAssertEqual(document.job.applications[0].entry(for: Fixture.piping).workCents, 300)
        undo.undo()
        XCTAssertEqual(document.job, Fixture.job(), "one undo returns to before the drag")
        document.endDrag("Set Progress", undoManager: undo)   // no drag in progress: nothing happens
        XCTAssertEqual(document.job, Fixture.job())
    }

    func testADragThatReturnsToWhereItStartedIsNotAnEdit() {
        let document = DrawDocument(job: Fixture.job())
        let undo = UndoManager()
        document.drag(Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 100]))
        document.drag(Fixture.job())
        document.endDrag("Set Progress", undoManager: undo)
        XCTAssertFalse(undo.canUndo)
    }

    func testSnapshotAndFileWrapperRoundTrip() throws {
        let document = DrawDocument(job: SampleJob.make())
        let snapshot = try document.snapshot(contentType: .drawJob)
        let data = try JobFile.encode(snapshot)
        XCTAssertEqual(try JobFile.decode(data), SampleJob.make())
        let export = ExportFile(data: Data([1, 2]))
        XCTAssertEqual(export.data, Data([1, 2]))
    }

    func testSampleJobShowsTheChecksAtWork() throws {
        let job = SampleJob.make()
        XCTAssertEqual(Job.currentVersion, job.version)
        XCTAssertEqual(Calculator.sheet(job, applicationIndex: 0).summary.originalContract, job.contractSumCents)
        XCTAssertEqual(Checks.run(job, applicationIndex: 0), [], "application 1 is clean")
        XCTAssertEqual(Checks.run(job, applicationIndex: 1), [], "application 2 is clean")
        let third = Checks.run(job, applicationIndex: 2)
        XCTAssertEqual(third.filter { $0.severity == .error }.count, 2)
        XCTAssertEqual(Set(third.map { $0.id.components(separatedBy: "-").first ?? "" }), ["over", "unapproved"])
        XCTAssertThrowsError(try PayApplicationPDF.make(job: job, applicationIndex: 2))
        XCTAssertNoThrow(try PayApplicationPDF.make(job: job, applicationIndex: 1))
    }

    func testFixingTheSampleMakesItExport() throws {
        var job = SampleJob.make()
        let ids = job.lines.map(\.id)
        job = try XCTUnwrap(job.settingWork(.amount(0), line: ids[0], applicationIndex: 2))
        job.lines[13].approved = true
        XCTAssertEqual(Checks.run(job, applicationIndex: 2), [])
        XCTAssertNoThrow(try PayApplicationPDF.make(job: job, applicationIndex: 2))
    }
}
