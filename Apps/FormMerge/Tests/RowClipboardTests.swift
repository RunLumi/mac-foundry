import XCTest
@testable import FormMerge
import FoundryMerge

/// Plain-text row copy for the Merge menu's Copy Row Values command.
final class RowClipboardTests: XCTestCase {
    func testNormalRowListsEachHeaderWithItsValue() {
        let text = RowClipboard.text(row: 3, headers: ["Name", "City"], values: ["Ada", "London"], issues: [])
        XCTAssertEqual(text, "Row 3\nName: Ada\nCity: London")
    }

    func testShortRowReadsMissingValuesAsEmpty() {
        let text = RowClipboard.text(row: 1, headers: ["Name", "City"], values: ["Ada"], issues: [])
        XCTAssertEqual(text, "Row 1\nName: Ada\nCity: ")
    }

    func testExtraValuesBeyondHeadersAreIgnored() {
        let text = RowClipboard.text(row: 1, headers: ["A"], values: ["1", "2", "3"], issues: [])
        XCTAssertEqual(text, "Row 1\nA: 1")
    }

    func testEmptyValuesKeepTheirHeaderLines() {
        let text = RowClipboard.text(row: 2, headers: ["Name", "City"], values: ["", ""], issues: [])
        XCTAssertEqual(text, "Row 2\nName: \nCity: ")
    }

    func testDuplicateHeadersEachGetTheirOwnLineInOrder() {
        let text = RowClipboard.text(row: 1, headers: ["Tag", "Tag"], values: ["x", "y"], issues: [])
        XCTAssertEqual(text, "Row 1\nTag: x\nTag: y")
    }

    func testIssueWithFieldNamesTheField() {
        let issue = MergeIssue(.error, row: 1, field: "City", message: "Missing")
        let text = RowClipboard.text(row: 1, headers: ["Name", "City"], values: ["Ada", ""], issues: [issue])
        XCTAssertEqual(text, "Row 1\nName: Ada\nCity: \n\nProblems:\n- City: Missing")
    }

    func testIssueWithoutFieldOrWithEmptyFieldHasNoPrefix() {
        let settings = MergeIssue(.warning, message: "Settings look odd")
        let blankField = MergeIssue(.error, row: 1, field: "", message: "Bad row")
        let text = RowClipboard.text(row: 1, headers: ["A"], values: ["1"], issues: [settings, blankField])
        XCTAssertEqual(text, "Row 1\nA: 1\n\nProblems:\n- Settings look odd\n- Bad row")
    }

    func testNoIssuesOmitsTheProblemsSection() {
        let text = RowClipboard.text(row: 1, headers: ["A"], values: ["1"], issues: [])
        XCTAssertFalse(text.contains("Problems:"))
    }

    func testTextHasNoTrailingNewlineWithOrWithoutIssues() {
        let plain = RowClipboard.text(row: 1, headers: ["A"], values: ["1"], issues: [])
        let withIssue = RowClipboard.text(row: 1, headers: ["A"], values: ["1"], issues: [MergeIssue(.error, message: "x")])
        XCTAssertFalse(plain.hasSuffix("\n"))
        XCTAssertFalse(withIssue.hasSuffix("\n"))
    }

    @MainActor
    func testFreshModelHasNoRowToCopy() {
        let model = WorkspaceModel()
        XCTAssertFalse(model.canCopyRow)
        XCTAssertNil(model.copyRowText())
    }
}
