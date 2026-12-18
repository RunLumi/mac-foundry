import XCTest
@testable import PrintPreflight

final class FindingLocatorTests: XCTestCase {
    private func file(_ path: String) -> URL { URL(fileURLWithPath: path) }

    func testMatchesSinglePDFByLabel() {
        let pdf = file("/Jobs/spec.pdf")
        XCTAssertEqual(FindingLocator.url(for: "spec.pdf", in: [pdf]), pdf)
    }

    func testMatchesUppercasePDFExtensionCaseInsensitively() {
        let pdf = file("/Jobs/SPEC.PDF")
        XCTAssertEqual(FindingLocator.url(for: "SPEC.PDF", in: [pdf]), pdf)
    }

    func testMapsFolderLabelToFileInsideRoot() {
        let url = FindingLocator.url(for: "Job/sub/a.pdf", in: [file("/Jobs/Job")])
        XCTAssertEqual(url?.path, "/Jobs/Job/sub/a.pdf")
    }

    func testRefusesTraversalAndDotComponents() {
        let roots = [file("/Jobs/Job")]
        XCTAssertNil(FindingLocator.url(for: "Job/../etc/passwd", in: roots))
        XCTAssertNil(FindingLocator.url(for: "Job/sub/../../secret.pdf", in: roots))
        XCTAssertNil(FindingLocator.url(for: "Job/./a.pdf", in: roots))
    }

    func testRefusesEmptyRemainderAndTrailingSlash() {
        let roots = [file("/Jobs/Job")]
        XCTAssertNil(FindingLocator.url(for: "Job/", in: roots))
        XCTAssertNil(FindingLocator.url(for: "Job/sub/", in: roots))
        XCTAssertNil(FindingLocator.url(for: "Job/sub//a.pdf", in: roots))
    }

    func testRefusesAbsoluteRemainder() {
        XCTAssertNil(FindingLocator.url(for: "Job//etc/passwd", in: [file("/Jobs/Job")]))
    }

    func testUnknownLabelReturnsNil() {
        XCTAssertNil(FindingLocator.url(for: "missing.pdf", in: [file("/Jobs/spec.pdf")]))
        XCTAssertNil(FindingLocator.url(for: "Jobby/a.pdf", in: [file("/Jobs/Job")]))
        XCTAssertNil(FindingLocator.url(for: "anything.pdf", in: []))
    }

    func testNonPDFRootMatchingLabelExactlyReturnsNil() {
        XCTAssertNil(FindingLocator.url(for: "notes.txt", in: [file("/Jobs/notes.txt")]))
    }

    func testFirstMatchWins() {
        let first = file("/A/Job")
        let second = file("/B/Job")
        let url = FindingLocator.url(for: "Job/x.pdf", in: [first, second])
        XCTAssertEqual(url?.path, "/A/Job/x.pdf")
    }
}
