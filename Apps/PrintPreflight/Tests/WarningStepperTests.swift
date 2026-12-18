import XCTest
import FoundryDocuments
@testable import PrintPreflight

final class WarningStepperTests: XCTestCase {
    // On-screen order: warning, review, warning, info, warning.
    private let findings = [
        PreflightFinding(level: .warning, file: "a.pdf", page: 1, message: "w1"),
        PreflightFinding(level: .review, file: "a.pdf", page: 2, message: "r2"),
        PreflightFinding(level: .warning, file: "b.pdf", page: 1, message: "w3"),
        PreflightFinding(level: .info, file: "b.pdf", page: nil, message: "i4"),
        PreflightFinding(level: .warning, file: "b.pdf", page: 3, message: "w5")
    ]

    private var warnings: [UUID] {
        findings.filter { $0.level == .warning }.map(\.id)
    }

    func testForwardMovesToNextWarningSkippingReviewAndInfo() {
        XCTAssertEqual(WarningStepper.step(from: findings[0].id, in: findings, forward: true), findings[2].id)
        XCTAssertEqual(WarningStepper.step(from: findings[2].id, in: findings, forward: true), findings[4].id)
    }

    func testBackwardMovesToPreviousWarningSkippingReviewAndInfo() {
        XCTAssertEqual(WarningStepper.step(from: findings[4].id, in: findings, forward: false), findings[2].id)
        XCTAssertEqual(WarningStepper.step(from: findings[2].id, in: findings, forward: false), findings[0].id)
    }

    func testForwardWrapsFromLastWarningToFirst() {
        XCTAssertEqual(WarningStepper.step(from: findings[4].id, in: findings, forward: true), findings[0].id)
    }

    func testBackwardWrapsFromFirstWarningToLast() {
        XCTAssertEqual(WarningStepper.step(from: findings[0].id, in: findings, forward: false), findings[4].id)
    }

    func testNonWarningCurrentStartsFromThatPosition() {
        // The review row sits between warnings 0 and 2.
        XCTAssertEqual(WarningStepper.step(from: findings[1].id, in: findings, forward: true), findings[2].id)
        XCTAssertEqual(WarningStepper.step(from: findings[1].id, in: findings, forward: false), findings[0].id)
    }

    func testNilCurrentForwardReturnsFirstWarning() {
        XCTAssertEqual(WarningStepper.step(from: nil, in: findings, forward: true), warnings.first)
    }

    func testNilCurrentBackwardReturnsLastWarning() {
        XCTAssertEqual(WarningStepper.step(from: nil, in: findings, forward: false), warnings.last)
    }

    func testUnknownCurrentBehavesAsNil() {
        let unknown = UUID()
        XCTAssertEqual(WarningStepper.step(from: unknown, in: findings, forward: true), warnings.first)
        XCTAssertEqual(WarningStepper.step(from: unknown, in: findings, forward: false), warnings.last)
    }

    func testOnlyWarningIsCurrentInBothDirections() {
        let only = [
            PreflightFinding(level: .review, file: "a.pdf", page: 1, message: "r"),
            PreflightFinding(level: .warning, file: "a.pdf", page: 2, message: "w")
        ]
        XCTAssertEqual(WarningStepper.step(from: only[1].id, in: only, forward: true), only[1].id)
        XCTAssertEqual(WarningStepper.step(from: only[1].id, in: only, forward: false), only[1].id)
    }

    func testNoWarningsReturnsNil() {
        let quiet = [
            PreflightFinding(level: .review, file: "a.pdf", page: nil, message: "r"),
            PreflightFinding(level: .info, file: "a.pdf", page: nil, message: "i")
        ]
        XCTAssertNil(WarningStepper.step(from: nil, in: quiet, forward: true))
        XCTAssertNil(WarningStepper.step(from: quiet[0].id, in: quiet, forward: false))
        XCTAssertNil(WarningStepper.step(from: nil, in: [], forward: true))
    }

    func testStepAlwaysLandsOnAWarningEvenFromNonWarningStart() {
        for start in findings.map(\.id) {
            for forward in [true, false] {
                let landed = WarningStepper.step(from: start, in: findings, forward: forward)
                XCTAssertNotNil(landed)
                XCTAssertTrue(warnings.contains(landed ?? UUID()))
            }
        }
    }
}
