import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TelemetryKit

final class MemoryConsent: TelemetryConsentStore, @unchecked Sendable {
    private let lock = NSLock()
    private var value: ConsentDecision
    private var writes = 0
    init(_ initial: ConsentDecision = .notAsked) { value = initial }
    var decision: ConsentDecision { lock.lock(); defer { lock.unlock() }; return value }
    var writeCount: Int { lock.lock(); defer { lock.unlock() }; return writes }
    func set(_ decision: ConsentDecision) { lock.lock(); value = decision; writes += 1; lock.unlock() }
}

@MainActor
private struct Rig {
    let harness: ClientHarness
    let consent: MemoryConsent
    let center = NotificationCenter()
    let controller: TelemetryController
    let lifecycle: TelemetryLifecycle

    init(consent initial: ConsentDecision = .notAsked, appIsActive: Bool = false, heartbeat: TimeInterval = 3600) {
        // Offline, so a flush on resign keeps events queued where the test can inspect them.
        harness = ClientHarness(transport: FakeTransport(Array(repeating: .fail, count: 50)))
        consent = MemoryConsent(initial)
        let flag = ActiveFlag()
        flag.value = appIsActive
        lifecycle = TelemetryLifecycle(client: harness.client, center: center, heartbeatInterval: heartbeat)
        controller = TelemetryController(
            client: harness.client, consent: consent, lifecycle: lifecycle,
            isApplicationActive: { flag.value }
        )
    }

    func names() async -> [String] { await harness.client.queuedEvents().map(\.name) }
    func post(_ name: Notification.Name) { center.post(name: name, object: nil) }
}

@MainActor
final class ActiveFlag { var value = false }

@MainActor
@Suite("Controller")
struct ControllerTests {
    @Test("a build without configuration is inert and records no consent")
    func unavailable() async throws {
        let consent = MemoryConsent()
        let controller = TelemetryController.unavailable(consent: consent)
        #expect(controller.isAvailable == false)
        #expect(controller.isEnabled == false)
        controller.start()
        controller.setEnabled(true)
        controller.track("feature_used", properties: ["feature": "export"])
        await controller.settle()
        #expect(controller.isEnabled == false)
        #expect(consent.writeCount == 0)
    }

    @Test("a configured build collects from first launch with no prompt, because the owner chose on by default")
    func onByDefault() async throws {
        let rig = Rig(appIsActive: true)
        #expect(rig.controller.isAvailable)
        #expect(rig.controller.isEnabled)
        rig.controller.start()
        await rig.controller.settle()
        let client = rig.harness.client
        #expect(await waitUntil { await client.queuedEvents().map(\.name) == ["first_open", "session_start"] })
        #expect(rig.lifecycle.isRunning)
        #expect(await client.isEnabled)
        // No choice is written on the user's behalf: the default stays the default until they flip the switch.
        #expect(rig.consent.decision == .notAsked)
        #expect(rig.consent.writeCount == 0)
    }

    @Test("turning the default off persists, wipes the queue and install id, and survives a relaunch")
    func defaultTurnedOffPersists() async throws {
        let rig = Rig(appIsActive: true)
        rig.controller.start()
        await rig.controller.settle()
        let client = rig.harness.client
        #expect(await waitUntil { await client.queuedEvents().count == 2 })
        rig.controller.setEnabled(false)
        await rig.controller.settle()
        #expect(rig.consent.decision == .denied)
        #expect(await client.queuedEvents().isEmpty)
        #expect(await client.installationIDForPrivacy() == nil)
        #expect(rig.harness.storage.stored == TelemetryState())

        let relaunched = TelemetryController(
            client: rig.harness.client, consent: rig.consent, lifecycle: rig.lifecycle, isApplicationActive: { true }
        )
        #expect(relaunched.isEnabled == false)
    }

    @Test("a process hosting XCTest gets an inert controller even with a valid configuration")
    func inertUnderTests() {
        #expect(TelemetryController.isHostingTests(["XCTestConfigurationFilePath": "/tmp/x.xctestconfiguration"]))
        #expect(TelemetryController.isHostingTests(["XCTestBundlePath": "/tmp/x.xctest"]))
        #expect(TelemetryController.isHostingTests([:]) == false)
        let controller = TelemetryController.live(
            policy: TelemetryPolicy(events: []),
            environment: [
                "XCTestConfigurationFilePath": "/tmp/x.xctestconfiguration",
                "FOUNDRY_TELEMETRY_ENDPOINT": "telemetry.example.com",
                "FOUNDRY_TELEMETRY_KEY": String(repeating: "A", count: 43),
            ]
        )
        #expect(controller.isAvailable == false)
        #expect(controller.isEnabled == false)
    }

    @Test("an explicit earlier opt-out stays off and wipes leftovers")
    func deniedStaysOff() async throws {
        let rig = Rig(consent: .denied, appIsActive: true)
        rig.controller.start()
        await rig.controller.settle()
        #expect(rig.controller.isEnabled == false)
        #expect(await rig.names().isEmpty)
        #expect(rig.harness.storage.clearCount == 1)
    }

    @Test("an earlier opt-in resumes at launch and starts a session when the app is frontmost")
    func grantedResumes() async throws {
        let rig = Rig(consent: .granted, appIsActive: true)
        #expect(rig.controller.isEnabled)
        rig.controller.start()
        rig.controller.start() // idempotent
        await rig.controller.settle()
        let client = rig.harness.client
        #expect(await waitUntil { await client.queuedEvents().map(\.name) == ["first_open", "session_start"] })
    }

    @Test("activation, deactivation and termination map to session start and end")
    func lifecycleNotifications() async throws {
        let rig = Rig(consent: .granted, appIsActive: false)
        let client = rig.harness.client
        rig.controller.start()
        await rig.controller.settle()
        #expect(await rig.names() == ["first_open"])

        rig.post(NSApplication.didBecomeActiveNotification)
        #expect(await waitUntil { await client.queuedEvents().map(\.name).contains("session_start") })
        rig.post(NSApplication.didResignActiveNotification)
        #expect(await waitUntil { await client.queuedEvents().map(\.name).contains("session_end") })

        rig.post(NSApplication.didBecomeActiveNotification)
        #expect(await waitUntil { await client.queuedEvents().map(\.name).filter { $0 == "session_start" }.count == 2 })
        rig.post(NSApplication.willTerminateNotification)
        #expect(await waitUntil { await client.queuedEvents().map(\.name).filter { $0 == "session_end" }.count == 2 })
    }

    @Test("turning it back on after an opt-out starts collecting, persists the choice and begins a session if frontmost")
    func optIn() async throws {
        let rig = Rig(consent: .denied, appIsActive: true)
        rig.controller.start()
        #expect(rig.controller.isEnabled == false)
        rig.controller.setEnabled(true)
        #expect(rig.controller.isEnabled)
        #expect(rig.consent.decision == .granted)
        await rig.controller.settle()
        let client = rig.harness.client
        #expect(await waitUntil { await client.queuedEvents().map(\.name) == ["first_open", "session_start"] })
    }

    @Test("opting out clears the queue immediately, persists the choice and ignores later notifications")
    func optOut() async throws {
        let rig = Rig(consent: .granted, appIsActive: true)
        rig.controller.start()
        await rig.controller.settle()
        #expect(rig.lifecycle.isRunning)
        rig.controller.setEnabled(false)
        #expect(rig.controller.isEnabled == false)
        #expect(rig.lifecycle.isRunning == false)
        #expect(rig.consent.decision == .denied)
        await rig.controller.settle()
        #expect(await rig.names().isEmpty)
        #expect(rig.harness.storage.stored == TelemetryState())

        rig.post(NSApplication.didBecomeActiveNotification)
        rig.controller.track("feature_used", properties: ["feature": "export"])
        await rig.controller.settle()
        #expect(await rig.names().isEmpty)
        #expect(await rig.harness.transport.bodies.isEmpty)
    }

    @Test("repeating the current choice changes nothing")
    func repeatedChoice() async throws {
        let rig = Rig(consent: .granted)
        rig.controller.start()
        await rig.controller.settle()
        let writes = rig.consent.writeCount
        rig.controller.setEnabled(true)
        await rig.controller.settle()
        #expect(rig.consent.writeCount == writes)
        #expect(await rig.names() == ["first_open"])
    }

    @Test("rapid toggling is applied in order")
    func rapidToggling() async throws {
        let rig = Rig(appIsActive: false)
        rig.controller.start()
        rig.controller.setEnabled(true)
        rig.controller.setEnabled(false)
        rig.controller.setEnabled(true)
        await rig.controller.settle()
        #expect(rig.controller.isEnabled)
        #expect(await rig.harness.client.isEnabled)
        #expect(await rig.names() == ["first_open"])
        rig.controller.setEnabled(false)
        await rig.controller.settle()
        #expect(await rig.harness.client.isEnabled == false)
    }

    @Test("explicit track calls pass through the policy")
    func trackForwards() async throws {
        let rig = Rig(consent: .granted)
        rig.controller.start()
        await rig.controller.settle()
        rig.controller.track("feature_used", properties: ["feature": "export"])
        rig.controller.track("feature_used", properties: ["feature": "secret.pdf"])
        let client = rig.harness.client
        #expect(await waitUntil { await client.queuedEvents().count == 3 })
        #expect(await client.queuedEvents().last?.props == [:] )
        #expect(await client.queuedEvents().dropFirst().first?.props == ["feature": "export"])
    }

    @Test("the heartbeat reports a UTC rollover while the app stays frontmost")
    func heartbeatLoop() async throws {
        let rig = Rig(consent: .granted, appIsActive: true, heartbeat: 0.01)
        rig.controller.start()
        await rig.controller.settle()
        let client = rig.harness.client
        #expect(await waitUntil { await client.queuedEvents().map(\.name).contains("session_start") })
        rig.harness.clock.advance(86_400)
        #expect(await waitUntil { await client.queuedEvents().map(\.name).contains("active_day") })
        rig.post(NSApplication.didResignActiveNotification)
        rig.controller.setEnabled(false)
        await rig.controller.settle()
    }

    @Test("the heartbeat stops when the app resigns")
    func heartbeatStops() async throws {
        let rig = Rig(consent: .granted, appIsActive: true, heartbeat: 0.01)
        rig.controller.start()
        await rig.controller.settle()
        rig.post(NSApplication.didResignActiveNotification)
        let client = rig.harness.client
        #expect(await waitUntil { await client.queuedEvents().map(\.name).contains("session_end") })
        let count = await client.queuedEvents().count
        rig.harness.clock.advance(3 * 86_400)
        try await Task.sleep(for: .milliseconds(60))
        #expect(await client.queuedEvents().count == count)
    }
}

@MainActor
@Suite("Controller factory")
struct ControllerFactoryTests {
    private let info: [String: Any] = [
        TelemetryConfiguration.endpointInfoKey: testEndpoint,
        TelemetryConfiguration.keyInfoKey: vectorKey,
    ]

    @Test("missing configuration or bundle identifier yields an inert controller")
    func inert() {
        let none = TelemetryController.make(
            info: [:], environment: [:], bundleIdentifier: "com.runlumi.example", policy: TelemetryPolicy(),
            consent: MemoryConsent(.granted)
        )
        #expect(none.isAvailable == false)
        #expect(none.isEnabled == false) // consent cannot enable what is not built in

        let noBundle = TelemetryController.make(
            info: info, environment: [:], bundleIdentifier: nil, policy: TelemetryPolicy(), consent: MemoryConsent()
        )
        #expect(noBundle.isAvailable == false)

        let badBundle = TelemetryController.make(
            info: info, environment: [:], bundleIdentifier: "Not A Valid Id!", policy: TelemetryPolicy(), consent: MemoryConsent()
        )
        #expect(badBundle.isAvailable == false)
    }

    @Test("a configured build is available, on by default, and uses the lowercase bundle identifier")
    func configured() {
        let consent = MemoryConsent()
        let controller = TelemetryController.make(
            info: info, environment: [:], bundleIdentifier: "Com.RunLumi.Example", policy: TelemetryPolicy(),
            consent: consent, storage: MemoryStorage(), transport: FakeTransport()
        )
        #expect(controller.isAvailable)
        #expect(controller.isEnabled)
        #expect(controller.appIdentifier == "com.runlumi.example")
        #expect(consent.writeCount == 0)
    }

    @Test("an explicit app id override is validated and lowercased")
    func override() {
        let controller = TelemetryController.make(
            info: info, environment: [:], bundleIdentifier: "com.runlumi.example", appIdentifierOverride: "Com.RunLumi.Suite",
            policy: TelemetryPolicy(), consent: MemoryConsent(), storage: MemoryStorage(), transport: FakeTransport()
        )
        #expect(controller.appIdentifier == "com.runlumi.suite")
        let rejected = TelemetryController.make(
            info: info, environment: [:], bundleIdentifier: "com.runlumi.example", appIdentifierOverride: "bad id",
            policy: TelemetryPolicy(), consent: MemoryConsent(), storage: MemoryStorage(), transport: FakeTransport()
        )
        #expect(rejected.isAvailable == false)
    }

    @Test("start() asks the real NSApplication whether the app is frontmost when no probe is injected")
    func defaultActivityProbe() async throws {
        let controller = TelemetryController.make(
            info: info, environment: [:], bundleIdentifier: "com.runlumi.example", policy: TelemetryPolicy(),
            consent: MemoryConsent(.granted), storage: MemoryStorage(),
            transport: FakeTransport(Array(repeating: .fail, count: 20)), center: NotificationCenter()
        )
        controller.start()
        await controller.settle()
        controller.setEnabled(false)
        await controller.settle()
        #expect(controller.isEnabled == false)
    }

    @Test("live() with an app that has no telemetry configuration is inert")
    func liveWithoutConfiguration() {
        // The test bundle carries no FoundryTelemetry* keys.
        let controller = TelemetryController.live(policy: TelemetryPolicy(), bundle: .main, environment: [:])
        #expect(controller.isAvailable == false)
    }
}

@Suite("Metadata")
struct MetadataTests {
    @Test("collects only coarse, non-identifying facts")
    func coarseFacts() {
        let metadata = TelemetryMetadata.current(
            info: ["CFBundleShortVersionString": "2.4.1"],
            locale: Locale(identifier: "en_US"),
            operatingSystem: OperatingSystemVersion(majorVersion: 15, minorVersion: 1, patchVersion: 3)
        )
        #expect(metadata.version == "2.4.1")
        #expect(metadata.os == "15.1")
        #expect(metadata.device == "mac")
        #expect(metadata.locale == "en-US")
        #expect(metadata.arch == "arm64" || metadata.arch == "x86_64")
        #expect(metadata.sdkVersion == TelemetryMetadata.sdkVersion)
    }

    @Test("values that would not validate are omitted rather than sent")
    func invalidValuesOmitted() {
        let metadata = TelemetryMetadata.current(
            info: ["CFBundleShortVersionString": "1.0 beta (3)"],
            locale: Locale(identifier: "en_US"),
            operatingSystem: OperatingSystemVersion(majorVersion: 26, minorVersion: 0, patchVersion: 0)
        )
        #expect(metadata.version == nil)
        #expect(metadata.os == "26.0")
        #expect(TelemetryMetadata.localeIdentifier(language: nil, region: "US") == nil)
        #expect(TelemetryMetadata.localeIdentifier(language: String(repeating: "a", count: 25), region: nil) == nil)
        #expect(TelemetryMetadata.localeIdentifier(language: "en", region: "US@x") == nil)
        #expect(TelemetryMetadata.localeIdentifier(language: "", region: nil) == nil)
        #expect(TelemetryMetadata.localeIdentifier(language: "zh", region: nil) == "zh")
        #expect(TelemetryMetadata.current(info: nil, locale: Locale(identifier: "vi")).locale == "vi")
        #expect(TelemetryMetadata.current(info: nil).version == nil)
    }
}

@MainActor
@Suite("Consent view")
struct ConsentViewTests {
    @Test("the disclosure states what is sent, what is not, that it is on by default and how to stop it")
    func disclosureText() {
        let text = TelemetryDisclosure.summary
        for phrase in [
            "our own server", "app opens", "session length", "macOS version", "language", "random install ID",
            "Not linked to you", "not used for tracking", "Never your files, file names or text", "On by default",
            "Turning it off stops sending and erases anything not yet sent",
        ] {
            #expect(text.contains(phrase), "\(phrase)")
        }
        #expect(TelemetryDisclosure.title == "Share anonymous usage statistics")
        #expect(TelemetryDisclosure.detail.contains("IP address"))
        #expect(TelemetryDisclosure.unavailable.contains("does not send"))
    }

    @Test("every shipped translation has every disclosure string, so no locale falls back mid-sentence")
    func translationsComplete() throws {
        let bundle = Bundle.module
        let keys = ["telemetry.title", "telemetry.summary", "telemetry.detail", "telemetry.unavailable", "telemetry.tab"]
        let locales = bundle.localizations.filter { $0 != "Base" }
        #expect(locales.count >= 20, "\(locales)")
        for locale in locales {
            let path = try #require(bundle.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: locale))
            let table = try #require(NSDictionary(contentsOfFile: path) as? [String: String], "\(locale)")
            for key in keys {
                #expect(!(table[key] ?? "").isEmpty, "\(locale) \(key)")
            }
        }
    }

    @Test("the toggle reads and writes the controller")
    func binding() async throws {
        let rig = Rig(appIsActive: false)
        let binding = TelemetryConsentToggle.binding(for: rig.controller)
        #expect(binding.wrappedValue)
        binding.wrappedValue = false
        #expect(rig.controller.isEnabled == false)
        #expect(binding.wrappedValue == false)
        await rig.controller.settle()
        #expect(rig.consent.decision == .denied)
        binding.wrappedValue = true
        await rig.controller.settle()
        #expect(rig.consent.decision == .granted)
    }

    @Test("the view renders for a configured build, and for an inert one says this build sends nothing")
    func rendering() {
        let rig = Rig()
        let shown = NSHostingView(rootView: TelemetryConsentToggle(controller: rig.controller))
        #expect(shown.fittingSize.height > 0)
        let inert = TelemetryController.unavailable(consent: MemoryConsent())
        let explained = NSHostingView(rootView: TelemetryConsentToggle(controller: inert))
        #expect(explained.fittingSize.height > 0)
        let binding = TelemetryConsentToggle.binding(for: inert)
        binding.wrappedValue = true
        #expect(inert.isEnabled == false)
        _ = TelemetryConsentSettings(controller: rig.controller).body
    }
}
