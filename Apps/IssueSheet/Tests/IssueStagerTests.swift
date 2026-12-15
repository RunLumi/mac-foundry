import XCTest
@testable import IssueSheet

/// Synthetic drawing sets: fingerprints are fixed strings, no real files are involved.
enum SyntheticSet {
    static let noon = Date(timeIntervalSince1970: 1_780_000_000) // 2026-05-28 (UTC), mid-day in most zones

    static func file(_ name: String, _ fingerprint: String, bytes: Int64 = 1_000) -> DraftInput {
        let parsed = SheetNameParser.parse(filename: name)
        // Tokens stand for file contents: equal tokens mean byte-identical files.
        return DraftInput(filename: name, fingerprint: FileFingerprint.sha256(of: Data(fingerprint.utf8)), byteCount: bytes,
                          number: parsed?.number, revision: parsed?.revision, title: parsed?.title ?? "",
                          revisionGuessed: parsed?.revisionGuessed ?? false)
    }

    static func firstIssue() throws -> Register {
        let draft = IssueStager.stage([
            file("A-101_A_Ground Floor Plan.pdf", "h101a"),
            file("A-102_A_First Floor Plan.pdf", "h102a"),
            file("A-201_A_Elevations.pdf", "h201a"),
        ], against: Register(project: "Harbour House"))
        return try Register(project: "Harbour House")
            .issuing(draft, date: noon, purpose: "For Planning", recipients: "Planning authority")
    }
}

final class IssueStagerTests: XCTestCase {
    func testFirstIssueMarksEverySheetNewAndCommitsAColumn() throws {
        let register = try SyntheticSet.firstIssue()
        XCTAssertEqual(register.sheets.map(\.number), ["A-101", "A-102", "A-201"])
        XCTAssertEqual(register.sheets.first?.title, "Ground Floor Plan")
        XCTAssertEqual(register.issues.count, 1)
        XCTAssertEqual(register.entry(sheet: "A-102", issue: register.issues[0].id)?.revision.text, "A")
    }

    func testSecondIssueClassifiesRevisedReissuedAndNotIncluded() throws {
        let register = try SyntheticSet.firstIssue()
        let draft = IssueStager.stage([
            SyntheticSet.file("A-101_B_Ground Floor Plan.pdf", "h101b"),
            SyntheticSet.file("A-102_A_First Floor Plan.pdf", "h102a"),
            SyntheticSet.file("A-301_A_Sections.pdf", "h301a"),
        ], against: register)
        XCTAssertEqual(draft.row(number: "A-101")?.finding, .revised(from: Revision.parse("A")!))
        XCTAssertEqual(draft.row(number: "A-102")?.finding, .reissued)
        XCTAssertEqual(draft.row(number: "A-301")?.finding, .new)
        XCTAssertEqual(draft.notIncluded, ["A-201"])
        XCTAssertTrue(draft.canIssue)
    }

    func testContentChangedWithoutRevisionNeedsExplicitAcknowledgement() throws {
        let register = try SyntheticSet.firstIssue()
        var draft = IssueStager.stage([SyntheticSet.file("A-101_A_Ground Floor Plan.pdf", "CHANGED")], against: register)
        let row = try XCTUnwrap(draft.row(number: "A-101"))
        XCTAssertEqual(row.finding, .changedWithoutRevision(Revision.parse("A")!))
        XCTAssertEqual(row.finding.severity, .review)
        XCTAssertFalse(draft.canIssue)
        XCTAssertThrowsError(try register.issuing(draft, date: SyntheticSet.noon, purpose: "x", recipients: "")) {
            XCTAssertEqual($0 as? IssueError, .unacknowledged(1))
        }
        draft = draft.acknowledging(row.id)
        XCTAssertTrue(draft.canIssue)
        let next = try register.issuing(draft, date: SyntheticSet.noon, purpose: "x", recipients: "")
        XCTAssertEqual(next.issues.last?.entries.first?.acknowledgedFinding, "Changed without a new revision (A)")
    }

    func testRevisedButByteIdenticalFileNeedsReview() throws {
        let register = try SyntheticSet.firstIssue()
        let draft = IssueStager.stage([SyntheticSet.file("A-101_B_Ground Floor Plan.pdf", "h101a")], against: register)
        XCTAssertEqual(draft.rows.first?.finding, .identicalButRevised(from: Revision.parse("A")!))
        XCTAssertEqual(draft.rows.first?.finding.severity, .review)
    }

    func testBackwardsRevisionDuplicateAndUnreadableNamesBlockTheIssue() throws {
        let register = try IssueStager.stage([SyntheticSet.file("A-101_C_Plan.pdf", "c")], against: Register(project: "P"))
            .committing(to: Register(project: "P"))
        let draft = IssueStager.stage([
            SyntheticSet.file("A-101_B_Plan.pdf", "b"),
            SyntheticSet.file("A-401_A_Stair.pdf", "s1"),
            SyntheticSet.file("A-401_A_Stair copy.pdf", "s2"),
            SyntheticSet.file("Meeting notes.pdf", "m"),
            SyntheticSet.file("A-501 Details.pdf", "d"),
        ], against: register)
        XCTAssertEqual(draft.row(number: "A-101")?.finding, .revisionBackwards(from: Revision.parse("C")!))
        XCTAssertEqual(draft.rows.filter { $0.finding == .duplicateInSet }.count, 2)
        XCTAssertEqual(draft.rows.first { $0.filename == "Meeting notes.pdf" }?.finding, .missingNumber)
        XCTAssertEqual(draft.row(number: "A-501")?.finding, .missingRevision)
        XCTAssertEqual(draft.blockingCount, 5)
        XCTAssertThrowsError(try register.issuing(draft, date: SyntheticSet.noon, purpose: "x", recipients: "")) {
            XCTAssertEqual($0 as? IssueError, .blocked(5))
        }
    }

    func testEditingARowReclassifiesItAndClearsStaleAcknowledgement() throws {
        let register = try SyntheticSet.firstIssue()
        var draft = IssueStager.stage([
            SyntheticSet.file("A-101_A_Ground Floor Plan.pdf", "CHANGED"),
            SyntheticSet.file("Sketch.pdf", "k"),
        ], against: register)
        let changed = try XCTUnwrap(draft.row(number: "A-101"))
        draft = draft.acknowledging(changed.id)
        draft = draft.editing(changed.id, number: "A-101", revision: Revision.parse("B"), against: register)
        XCTAssertEqual(draft.row(number: "A-101")?.finding, .revised(from: Revision.parse("A")!))
        XCTAssertEqual(draft.row(number: "A-101")?.acknowledged, false)

        let sketch = try XCTUnwrap(draft.rows.first { $0.filename == "Sketch.pdf" })
        draft = draft.editing(sketch.id, number: " sk-001 ", revision: Revision.parse("-"), against: register)
        XCTAssertEqual(draft.row(number: "SK-001")?.finding, .new)
        XCTAssertTrue(draft.canIssue)
    }

    func testRemovingARowResolvesDuplicates() throws {
        var draft = IssueStager.stage([
            SyntheticSet.file("A-401_A_Stair.pdf", "s1"),
            SyntheticSet.file("A-401_A_Stair copy.pdf", "s2"),
        ], against: Register(project: "P"))
        XCTAssertEqual(draft.blockingCount, 2)
        draft = draft.removing(draft.rows[1].id, against: Register(project: "P"))
        XCTAssertEqual(draft.rows.count, 1)
        XCTAssertEqual(draft.rows.first?.finding, .new)
    }

    func testEmptyDraftCannotBeIssued() {
        let draft = IssueStager.stage([], against: Register(project: "P"))
        XCTAssertFalse(draft.canIssue)
        XCTAssertThrowsError(try Register(project: "P").issuing(draft, date: SyntheticSet.noon, purpose: "", recipients: "")) {
            XCTAssertEqual($0 as? IssueError, .empty)
        }
    }

    func testIssuingNeverMutatesTheOriginalRegister() throws {
        let register = try SyntheticSet.firstIssue()
        let draft = IssueStager.stage([SyntheticSet.file("A-101_B_Ground Floor Plan.pdf", "h101b")], against: register)
        let next = try register.issuing(draft, date: SyntheticSet.noon, purpose: "Tender", recipients: "")
        XCTAssertEqual(register.issues.count, 1)
        XCTAssertEqual(next.issues.count, 2)
        XCTAssertEqual(next.latestRevision(of: "A-101")?.text, "B")
        XCTAssertEqual(next.latestRevision(of: "A-201")?.text, "A")
    }

    func testSheetsSortInNaturalOrder() throws {
        let draft = IssueStager.stage([
            SyntheticSet.file("A-110_A_X.pdf", "1"), SyntheticSet.file("A-102_A_X.pdf", "2"),
            SyntheticSet.file("A-1001_A_X.pdf", "3"), SyntheticSet.file("S-001_A_X.pdf", "4"),
        ], against: Register(project: "P"))
        let register = try draft.committing(to: Register(project: "P"))
        XCTAssertEqual(register.sheets.map(\.number), ["A-102", "A-110", "A-1001", "S-001"])
    }

    func testRegisterRoundTripsThroughDocumentJSON() throws {
        let register = try SyntheticSet.firstIssue()
        let data = try RegisterCoding.encode(register)
        XCTAssertEqual(try RegisterCoding.decode(data), register)
    }

    func testMalformedOrFutureDocumentsAreRejectedWithAClearError() {
        XCTAssertThrowsError(try RegisterCoding.decode(Data("not json".utf8))) {
            XCTAssertEqual($0 as? RegisterCoding.Failure, .unreadable)
        }
        let future = Data(#"{"formatVersion":99,"project":"P","sheets":[],"issues":[]}"#.utf8)
        XCTAssertThrowsError(try RegisterCoding.decode(future)) {
            XCTAssertEqual($0 as? RegisterCoding.Failure, .newerFormat(99))
        }
    }

    func testFreeAllowanceIsStatedPerRegister() throws {
        let register = try SyntheticSet.firstIssue()
        XCTAssertEqual(IssueAllowance.remainingFreeIssues(in: register), IssueAllowance.freeIssuesPerRegister - 1)
        XCTAssertTrue(IssueAllowance.allowsAnotherIssue(in: register, isPro: false))
        XCTAssertTrue(IssueAllowance.allowsAnotherIssue(in: register, isPro: true))
    }
}

extension IssueDraft {
    func row(number: String) -> DraftRow? { rows.first { $0.number == number } }

    func committing(to register: Register) throws -> Register {
        try register.issuing(self, date: SyntheticSet.noon, purpose: "Test", recipients: "")
    }
}

final class SampleRegisterTests: XCTestCase {
    func testSampleRegisterHasThreeIssuesOfEightSheets() {
        let sample = SampleRegister.make(today: SyntheticSet.noon)
        XCTAssertEqual(sample.sheets.count, 8)
        XCTAssertEqual(sample.issues.map(\.purpose), ["For Comment", "For Planning", "For Tender"])
        XCTAssertEqual(sample.latestRevision(of: "A-101")?.text, "C")
        XCTAssertEqual(sample.latestRevision(of: "A-001")?.text, "A")
    }
}
