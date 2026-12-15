import XCTest
@testable import FoundryUI

private struct JobFailure: LocalizedError {
    var errorDescription: String? { "disk full" }
}

/// A flag an operation can poll without observing task cancellation (a job that ignores cancel).
private final class Gate: @unchecked Sendable {
    private let lock = NSLock()
    private var open = false
    func release() { lock.lock(); open = true; lock.unlock() }
    var isOpen: Bool { lock.lock(); defer { lock.unlock() }; return open }
    /// Blocks until released, deliberately ignoring cancellation.
    func waitIgnoringCancellation() async {
        while !isOpen { try? await Task.sleep(for: .milliseconds(5)) }
    }
}

@MainActor final class UtilityJobTests: XCTestCase {
    private func waitUntilIdle(_ job: UtilityJob<Int>, file: StaticString = #filePath, line: UInt = #line) async {
        let deadline = ContinuousClock.now + .seconds(10)
        while job.busy, ContinuousClock.now < deadline { try? await Task.sleep(for: .milliseconds(5)) }
        XCTAssertFalse(job.busy, "job did not finish", file: file, line: line)
    }

    private func waitUntil(_ condition: () -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
        let deadline = ContinuousClock.now + .seconds(10)
        while !condition(), ContinuousClock.now < deadline { try? await Task.sleep(for: .milliseconds(5)) }
        XCTAssertTrue(condition(), "condition not reached", file: file, line: line)
    }

    func testStartsIdleAndEmpty() {
        let job = UtilityJob<Int>()
        XCTAssertNil(job.result)
        XCTAssertNil(job.error)
        XCTAssertFalse(job.busy)
        XCTAssertEqual(job.status, "")
    }

    /// `hasActivity` decides whether a status line is shown; a window with two jobs shows only the active one.
    func testHasActivityTracksBusyStatusAndErrorUntilReset() async {
        let job = UtilityJob<Int>()
        XCTAssertFalse(job.hasActivity)
        job.run("Working…") { 1 }
        XCTAssertTrue(job.hasActivity)
        await waitUntilIdle(job)
        XCTAssertTrue(job.hasActivity, "a finished status is still shown")
        job.reset()
        XCTAssertFalse(job.hasActivity)
        job.run("Working…") { throw JobFailure() }
        await waitUntilIdle(job)
        XCTAssertTrue(job.hasActivity, "an error is shown")
    }

    func testSuccessPublishesResultAndFinishedStatus() async {
        let job = UtilityJob<Int>()
        job.run("Working…") { 42 }
        XCTAssertTrue(job.busy)
        XCTAssertEqual(job.status, "Working…")
        await waitUntilIdle(job)
        XCTAssertEqual(job.result, 42)
        XCTAssertNil(job.error)
        XCTAssertEqual(job.status, "Finished. Review the result.")
    }

    func testFailureReportsLocalizedErrorAndNoResult() async {
        let job = UtilityJob<Int>()
        job.run("Working…") { throw JobFailure() }
        await waitUntilIdle(job)
        XCTAssertNil(job.result)
        XCTAssertEqual(job.error, "disk full")
        XCTAssertEqual(job.status, "Could not complete this job.")
    }

    func testSecondRunWhileBusyIsIgnored() async {
        let job = UtilityJob<Int>()
        let gate = Gate()
        job.run("first") { await gate.waitIgnoringCancellation(); return 1 }
        job.run("second") { 2 }
        XCTAssertEqual(job.status, "first", "a run while busy must not replace the running job")
        gate.release()
        await waitUntilIdle(job)
        XCTAssertEqual(job.result, 1)
    }

    func testNewRunClearsPreviousResultAndError() async {
        let job = UtilityJob<Int>()
        job.run("a") { throw JobFailure() }
        await waitUntilIdle(job)
        XCTAssertNotNil(job.error)
        let gate = Gate()
        job.run("b") { await gate.waitIgnoringCancellation(); return 7 }
        XCTAssertNil(job.error)
        XCTAssertNil(job.result)
        gate.release()
        await waitUntilIdle(job)
        XCTAssertEqual(job.result, 7)
        job.run("c") { 8 }
        XCTAssertNil(job.result, "the earlier result is cleared the moment a new run starts")
        await waitUntilIdle(job)
        XCTAssertEqual(job.result, 8)
    }

    func testCancelStopsCooperativeOperationAndPublishesNothing() async {
        let job = UtilityJob<Int>()
        job.run("Working…") { try await Task.sleep(for: .seconds(60)); return 1 }
        job.cancel()
        XCTAssertEqual(job.status, "Cancellation requested…")
        XCTAssertTrue(job.busy)
        await waitUntilIdle(job)
        XCTAssertNil(job.result)
        XCTAssertNil(job.error, "cancellation is not an error")
        XCTAssertEqual(job.status, "Cancelled. No result published.")
    }

    func testStaleResultIsSuppressedWhenOperationIgnoresCancellation() async {
        let job = UtilityJob<Int>()
        let gate = Gate()
        job.run("Working…") { await gate.waitIgnoringCancellation(); return 99 }
        job.cancel()
        gate.release()   // the operation completes with a value after cancel
        await waitUntilIdle(job)
        XCTAssertNil(job.result, "a cancelled job must not publish a stale result")
        XCTAssertEqual(job.status, "Cancelled. No result published.")
    }

    func testOtherErrorAfterCancelIsReportedAsCancellation() async {
        let job = UtilityJob<Int>()
        let gate = Gate()
        job.run("Working…") { await gate.waitIgnoringCancellation(); throw JobFailure() }
        job.cancel()
        gate.release()
        await waitUntilIdle(job)
        XCTAssertNil(job.error)
        XCTAssertEqual(job.status, "Cancelled. No result published.")
    }

    func testCancelledJobThatPublishesExternalChangesPointsAtDestination() async {
        let job = UtilityJob<Int>()
        job.run("Writing…", publishesExternalChanges: true) { try await Task.sleep(for: .seconds(60)); return 1 }
        job.cancel()
        await waitUntilIdle(job)
        XCTAssertNil(job.result)
        XCTAssertEqual(job.status, "Cancelled. Check the destination or affected windows for completed changes.")
    }

    func testExternalChangesJobKeepsItsResultWhenCancelledTooLate() async {
        let job = UtilityJob<Int>()
        let gate = Gate()
        job.run("Writing…", publishesExternalChanges: true) { await gate.waitIgnoringCancellation(); return 5 }
        job.cancel()
        gate.release()
        await waitUntilIdle(job)
        XCTAssertEqual(job.result, 5, "completed external changes must still be reported")
        XCTAssertEqual(job.status, "Cancellation requested; some or all changes completed. Review the result.")
    }

    func testCancelWhenIdleChangesNothing() async {
        let job = UtilityJob<Int>()
        job.cancel()
        XCTAssertEqual(job.status, "")
        job.run("x") { 1 }
        await waitUntilIdle(job)
        job.cancel()
        XCTAssertEqual(job.status, "Finished. Review the result.")
        XCTAssertEqual(job.result, 1)
    }

    func testResetClearsFinishedJobButNotARunningOne() async {
        let job = UtilityJob<Int>()
        job.run("x") { 1 }
        await waitUntilIdle(job)
        job.reset()
        XCTAssertNil(job.result)
        XCTAssertEqual(job.status, "")

        let gate = Gate()
        job.run("running") { await gate.waitIgnoringCancellation(); return 2 }
        job.reset()
        XCTAssertEqual(job.status, "running", "reset must not touch a running job")
        XCTAssertTrue(job.busy)
        gate.release()
        await waitUntilIdle(job)
        XCTAssertEqual(job.result, 2)
        job.error = "stale"
        job.reset()
        XCTAssertNil(job.error)
    }

    func testOperationRunsOffTheMainThread() async {
        let job = UtilityJob<Bool>()
        job.run("x") { pthread_main_np() != 0 }
        await waitUntil({ !job.busy })
        XCTAssertEqual(job.result, false)
    }
}
