import Foundation
import XCTest
@testable import QuietWeb

/// A Safari stand-in that records each request and answers only when the test says so.
private final class FakeSafari: SafariClient, @unchecked Sendable {
    private let lock = NSLock()
    private var stateCalls: [(String, @Sendable (Bool?, Error?) -> Void)] = []
    private var reloadCalls: [(String, @Sendable (Error?) -> Void)] = []
    private var settingsCalls: [(String, @Sendable (Error?) -> Void)] = []

    func state(of identifier: String, completion: @escaping @Sendable (Bool?, Error?) -> Void) {
        lock.withLock { stateCalls.append((identifier, completion)) }
    }

    func reload(_ identifier: String, completion: @escaping @Sendable (Error?) -> Void) {
        lock.withLock { reloadCalls.append((identifier, completion)) }
    }

    func openSettings(for identifier: String, completion: @escaping @Sendable (Error?) -> Void) {
        lock.withLock { settingsCalls.append((identifier, completion)) }
    }

    var stateIdentifiers: [String] { lock.withLock { stateCalls.map(\.0) } }
    var reloadIdentifiers: [String] { lock.withLock { reloadCalls.map(\.0) } }
    var settingsIdentifiers: [String] { lock.withLock { settingsCalls.map(\.0) } }

    /// Answers a state request from a background queue, as Safari does.
    func answerState(_ index: Int, enabled: Bool?, error: Error? = nil) {
        let completion = lock.withLock { stateCalls[index].1 }
        DispatchQueue.global().async { completion(enabled, error) }
    }

    func answerReload(_ index: Int, error: Error? = nil) {
        let completion = lock.withLock { reloadCalls[index].1 }
        DispatchQueue.global().async { completion(error) }
    }

    func answerSettings(_ index: Int, error: Error? = nil) {
        let completion = lock.withLock { settingsCalls[index].1 }
        DispatchQueue.global().async { completion(error) }
    }
}

private final class Clock: @unchecked Sendable {
    private let lock = NSLock()
    private var current = Date(timeIntervalSince1970: 1_000_000)
    var now: Date { lock.withLock { current } }
    func advance(_ seconds: TimeInterval) { lock.withLock { current = current.addingTimeInterval(seconds) } }
}

@MainActor
final class QuietDeskModelTests: XCTestCase {
    private var safari: FakeSafari!
    private var clock: Clock!

    override func setUp() async throws {
        safari = FakeSafari()
        clock = Clock()
    }

    private func makeModel(timeout: Duration = .seconds(60)) -> QuietDeskModel {
        let clock = clock!
        return QuietDeskModel(safari: safari, timeout: timeout, now: { clock.now })
    }

    /// Waits until the main-actor hop from a Safari answer has run.
    private func settle(until condition: @MainActor () -> Bool) async {
        for _ in 0..<200 where !condition() {
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    private let notRegistered = NSError(domain: "SFErrorDomain", code: 1)

    func testStartsUnknownIdleOnYouTube() {
        let model = makeModel()
        XCTAssertNil(model.enabled)
        XCTAssertFalse(model.busy)
        XCTAssertEqual(model.pack, .youtube)
        XCTAssertEqual(model.report, .unknown)
        XCTAssertFalse(model.status.isEmpty)
    }

    func testRefreshAllChecksTheSelectedPackAndPeeksTheOther() async {
        let model = makeModel()
        model.refreshAll()
        XCTAssertTrue(model.busy)
        XCTAssertEqual(safari.stateIdentifiers, [RulePack.youtube.identifier, RulePack.social.identifier])

        safari.answerState(1, enabled: false)
        await settle { model.board.report(for: .social) == .notEnabled }
        XCTAssertEqual(model.board.report(for: .social), .notEnabled)
        XCTAssertTrue(model.busy, "a peek must not finish the selected pack's request")

        safari.answerState(0, enabled: true)
        await settle { !model.busy }
        XCTAssertEqual(model.enabled, true)
        XCTAssertEqual(model.report, .enabled)
        XCTAssertEqual(model.board.report(for: .youtube), .enabled)
        XCTAssertEqual(model.board.lastChecked(.youtube), clock.now)
    }

    func testCheckErrorShowsPlainMessageAndUnknownState() async {
        let model = makeModel()
        model.check()
        safari.answerState(0, enabled: nil, error: notRegistered)
        await settle { !model.busy }
        XCTAssertNil(model.enabled)
        XCTAssertEqual(model.status, SafariStatusMessage.text(notRegistered))
        XCTAssertEqual(model.board.report(for: .youtube), .unknown)
    }

    func testRequestsAreIgnoredWhileBusy() {
        let model = makeModel()
        model.check()
        model.check()
        model.reload()
        model.openSettings()
        model.select(.social)
        XCTAssertEqual(safari.stateIdentifiers.count, 1)
        XCTAssertTrue(safari.reloadIdentifiers.isEmpty)
        XCTAssertTrue(safari.settingsIdentifiers.isEmpty)
        XCTAssertEqual(model.pack, .youtube)
    }

    func testSelectSwitchesPackClearsStateAndChecksIt() async {
        let model = makeModel()
        model.check()
        safari.answerState(0, enabled: true)
        await settle { !model.busy }

        model.select(.social)
        XCTAssertEqual(model.pack, .social)
        XCTAssertNil(model.enabled)
        XCTAssertEqual(safari.stateIdentifiers.last, RulePack.social.identifier)

        safari.answerState(1, enabled: false)
        await settle { !model.busy }
        XCTAssertEqual(model.enabled, false)
        XCTAssertEqual(model.board.report(for: .youtube), .enabled, "the other pack keeps its last answer")
    }

    func testSelectingTheSamePackDoesNothing() {
        let model = makeModel()
        model.select(.youtube)
        XCTAssertTrue(safari.stateIdentifiers.isEmpty)
    }

    func testReloadSuccessKeepsStateAndErrorClearsIt() async {
        let model = makeModel()
        model.check()
        safari.answerState(0, enabled: true)
        await settle { !model.busy }

        model.reload()
        XCTAssertEqual(safari.reloadIdentifiers, [RulePack.youtube.identifier])
        safari.answerReload(0)
        await settle { !model.busy }
        XCTAssertEqual(model.enabled, true)

        model.reload()
        safari.answerReload(1, error: NSError(domain: "SFErrorDomain", code: 3))
        await settle { !model.busy }
        XCTAssertNil(model.enabled)
        XCTAssertEqual(model.status, SafariStatusMessage.text(NSError(domain: "SFErrorDomain", code: 3)))
    }

    func testOpenSettingsReportsSuccessAndFailureByExtensionName() async {
        let model = makeModel()
        model.openSettings()
        XCTAssertEqual(safari.settingsIdentifiers, [RulePack.youtube.identifier])
        safari.answerSettings(0)
        await settle { !model.busy }
        XCTAssertEqual(model.status, SafariSettingsOpener.message(for: nil, extensionName: "QuietWeb Blocker"))

        model.openSettings()
        safari.answerSettings(1, error: notRegistered)
        await settle { !model.busy }
        XCTAssertTrue(model.status.contains("QuietWeb Blocker"))
        XCTAssertEqual(model.status, SafariSettingsOpener.message(for: notRegistered, extensionName: "QuietWeb Blocker"))
    }

    func testTimeoutGivesTheControlsBackAndALateAnswerIsIgnored() async {
        let model = makeModel(timeout: .milliseconds(20))
        model.check()
        await settle { !model.busy }
        XCTAssertFalse(model.busy)
        XCTAssertEqual(model.status, SafariStatusMessage.noAnswer)

        safari.answerState(0, enabled: true)
        await settle { model.board.report(for: .youtube) == .enabled }
        XCTAssertNil(model.enabled, "a late answer must not replace the timeout message")
        XCTAssertEqual(model.status, SafariStatusMessage.noAnswer)
        XCTAssertEqual(model.board.report(for: .youtube), .enabled, "the summary still records what Safari said")
    }

    func testReturningRechecksOnlyWhenIdleAndStale() async {
        let model = makeModel()
        model.returnedToApp()
        XCTAssertEqual(safari.stateIdentifiers.count, 2, "never checked: check both packs")

        model.returnedToApp()
        XCTAssertEqual(safari.stateIdentifiers.count, 2, "busy: no new request")

        safari.answerState(0, enabled: true)
        await settle { !model.busy }
        model.returnedToApp()
        XCTAssertEqual(safari.stateIdentifiers.count, 2, "just checked: no new request")

        clock.advance(RecheckPolicy.minimumInterval + 1)
        model.returnedToApp()
        XCTAssertEqual(safari.stateIdentifiers.count, 4)
    }
}
