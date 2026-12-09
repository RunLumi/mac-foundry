import XCTest
@testable import QuietWeb

/// Records what the model asks Safari and lets a test decide when and how Safari answers.
private final class FakeClient: ContentBlockerClient, @unchecked Sendable {
    private let lock = NSLock()
    private var stateCompletions: [@Sendable (Bool?, String?) -> Void] = []
    private var reloadCompletions: [@Sendable (String?) -> Void] = []
    private(set) var stateRequests: [String] = []
    private(set) var reloadRequests: [String] = []

    func state(of identifier: String, completion: @escaping @Sendable (Bool?, String?) -> Void) {
        lock.withLock { stateRequests.append(identifier); stateCompletions.append(completion) }
    }
    func reload(_ identifier: String, completion: @escaping @Sendable (String?) -> Void) {
        lock.withLock { reloadRequests.append(identifier); reloadCompletions.append(completion) }
    }
    func answerState(_ enabled: Bool?, _ message: String?) {
        let completion = lock.withLock { stateCompletions.removeFirst() }
        completion(enabled, message)
    }
    func answerReload(_ message: String?) {
        let completion = lock.withLock { reloadCompletions.removeFirst() }
        completion(message)
    }
}

@MainActor
final class ExtensionStatusModelTests: XCTestCase {
    private let checked = "Safari reported the extension state. This does not verify that page selectors match."
    private let reloaded = "Safari accepted the reload request. Refresh the affected page to check the effect."

    private func settle(_ model: ExtensionStatusModel) async {
        for _ in 0..<200 where model.busy { await Task.yield() }
    }

    func testStartsOnYouTubePackWithUnknownStatus() {
        let model = ExtensionStatusModel(client: FakeClient())
        XCTAssertTrue(model.isYouTube)
        XCTAssertNil(model.enabled)
        XCTAssertFalse(model.busy)
        XCTAssertEqual(model.status, "Check Safari extension status.")
    }

    func testTargetsListFollowsTheSelectedPack() {
        let model = ExtensionStatusModel(client: FakeClient())
        XCTAssertEqual(model.targets.map(\.title), ["Home recommendations", "Shorts shelves and navigation link", "Related-video panel"])
        model.identifier = "com.runlumi.quietweb.socialblocker"
        XCTAssertEqual(model.targets.map(\.title), ["Instagram Reels and Explore shortcuts", "X Explore and selected trends", "Reddit Popular and All links"])
        XCTAssertEqual(model.targets.map(\.symbol), ["photo", "bubble.left", "list.bullet"])
    }

    func testDefaultClientCanBeConstructed() {
        let model = ExtensionStatusModel()
        XCTAssertEqual(model.identifier, ExtensionStatusModel.youTubeIdentifier)
    }

    func testCheckReportsEnabledAndEnabledStatesAndClearsBusy() async {
        let client = FakeClient()
        let model = ExtensionStatusModel(client: client)
        model.check()
        XCTAssertTrue(model.busy)
        XCTAssertEqual(client.stateRequests, ["com.runlumi.quietweb.blocker"])
        client.answerState(true, nil)
        await settle(model)
        XCTAssertEqual(model.enabled, true)
        XCTAssertEqual(model.status, checked)

        model.check()
        client.answerState(false, nil)
        await settle(model)
        XCTAssertEqual(model.enabled, false)
    }

    func testCheckErrorShowsSafariMessageAndLeavesStateUnknown() async {
        let client = FakeClient()
        let model = ExtensionStatusModel(client: client)
        model.check()
        client.answerState(nil, "Extension not found.")
        await settle(model)
        XCTAssertNil(model.enabled)
        XCTAssertEqual(model.status, "Extension not found.")
        XCTAssertFalse(model.busy)
    }

    func testSecondRequestIsIgnoredWhileBusy() async {
        let client = FakeClient()
        let model = ExtensionStatusModel(client: client)
        model.check()
        model.check()
        model.reload()
        XCTAssertEqual(client.stateRequests.count, 1)
        XCTAssertTrue(client.reloadRequests.isEmpty)
        client.answerState(true, nil)
        await settle(model)
        XCTAssertFalse(model.busy)
    }

    func testReloadSuccessKeepsKnownEnabledState() async {
        let client = FakeClient()
        let model = ExtensionStatusModel(client: client)
        model.check(); client.answerState(true, nil); await settle(model)
        model.reload()
        XCTAssertTrue(model.busy)
        client.answerReload(nil)
        await settle(model)
        XCTAssertEqual(model.status, reloaded)
        XCTAssertEqual(model.enabled, true)
        XCTAssertEqual(client.reloadRequests, ["com.runlumi.quietweb.blocker"])
    }

    func testReloadFailureShowsMessageAndForgetsState() async {
        let client = FakeClient()
        let model = ExtensionStatusModel(client: client)
        model.check(); client.answerState(true, nil); await settle(model)
        model.reload()
        client.answerReload("Reload failed.")
        await settle(model)
        XCTAssertEqual(model.status, "Reload failed.")
        XCTAssertNil(model.enabled)
        XCTAssertFalse(model.busy)
    }

    func testSwitchingPackResetsStateAndChecksTheNewIdentifier() async {
        let client = FakeClient()
        let model = ExtensionStatusModel(client: client)
        model.check(); client.answerState(true, nil); await settle(model)
        model.identifier = "com.runlumi.quietweb.socialblocker"
        XCTAssertFalse(model.isYouTube)
        model.packChanged()
        XCTAssertNil(model.enabled)
        XCTAssertEqual(client.stateRequests.last, "com.runlumi.quietweb.socialblocker")
        client.answerState(false, nil)
        await settle(model)
        XCTAssertEqual(model.enabled, false)
    }

    func testSafariClientReportsAnErrorForAnUnknownExtension() async {
        let client = SafariContentBlockerClient()
        let state: (Bool?, String?) = await withCheckedContinuation { continuation in
            client.state(of: "com.runlumi.quietweb.tests.unknown") { continuation.resume(returning: ($0, $1)) }
        }
        XCTAssertNotNil(state.1)
        XCTAssertNil(state.0)
        let reload: String? = await withCheckedContinuation { continuation in
            client.reload("com.runlumi.quietweb.tests.unknown") { continuation.resume(returning: $0) }
        }
        XCTAssertNotNil(reload)
    }
}
