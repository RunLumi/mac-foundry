import AppKit
import Foundation
import Observation

/// The one object an app touches. Build it once at launch, call `start()`, and mount
/// `TelemetryConsentSettings` in the app's Settings scene so the user can turn it off.
///
/// A build that has no endpoint and key gets an inert controller: `isAvailable` is false, nothing is
/// stored and nothing is sent. A configured build is on by default (owner decision 2026-12-19,
/// strategy/decisions/0004) until the user turns the switch off. Consent is read before the client is touched.
@MainActor
@Observable
public final class TelemetryController {
    /// True only when this build carries a valid endpoint and ingestion key.
    public let isAvailable: Bool
    /// True in a configured build unless the user turned it off.
    public private(set) var isEnabled: Bool

    let appIdentifier: String?
    @ObservationIgnored private let client: TelemetryClient?
    @ObservationIgnored private let consent: any TelemetryConsentStore
    @ObservationIgnored private let lifecycle: TelemetryLifecycle?
    @ObservationIgnored private let isApplicationActive: @MainActor () -> Bool
    @ObservationIgnored private var started = false
    @ObservationIgnored private var pending: Task<Void, Never>?

    init(
        client: TelemetryClient?,
        consent: any TelemetryConsentStore,
        lifecycle: TelemetryLifecycle?,
        appIdentifier: String? = nil,
        isApplicationActive: @escaping @MainActor () -> Bool
    ) {
        self.client = client
        self.consent = consent
        self.lifecycle = lifecycle
        self.appIdentifier = appIdentifier
        self.isApplicationActive = isApplicationActive
        isAvailable = client != nil && lifecycle != nil
        isEnabled = client != nil && consent.decision.allowsCollection
    }

    /// Reads the build configuration from the app's Info.plist (and `FOUNDRY_TELEMETRY_*` variables).
    /// Returns an inert controller when the build has none, and when XCTest is injected into the process
    /// (unit tests hosted by the app), so those runs never send or store anything.
    public static func live(
        policy: TelemetryPolicy,
        bundle: Bundle = .main,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> TelemetryController {
        if isHostingTests(environment) {
            let app = bundle.bundleIdentifier?.lowercased() ?? "unknown"
            return unavailable(consent: UserDefaultsConsentStore(key: UserDefaultsConsentStore.key(app: app)))
        }
        return make(
            info: bundle.infoDictionary, environment: environment,
            bundleIdentifier: bundle.bundleIdentifier, policy: policy
        )
    }

    static func make(
        info: [String: Any]?,
        environment: [String: String],
        bundleIdentifier: String?,
        appIdentifierOverride: String? = nil,
        policy: TelemetryPolicy,
        consent: (any TelemetryConsentStore)? = nil,
        storage: (any TelemetryStorage)? = nil,
        transport: (any TelemetryTransport)? = nil,
        center: NotificationCenter = .default,
        isApplicationActive: @escaping @MainActor () -> Bool = { NSApplication.shared.isActive }
    ) -> TelemetryController {
        let app = (appIdentifierOverride ?? bundleIdentifier)?.lowercased()
        let store = consent ?? UserDefaultsConsentStore(key: UserDefaultsConsentStore.key(app: app ?? "unknown"))
        guard let configuration = TelemetryConfiguration.load(info: info, environment: environment),
              let app, isAppIdentifier(app) else {
            return unavailable(consent: store)
        }
        let client = TelemetryClient(
            configuration: configuration,
            app: app,
            metadata: .current(info: info),
            policy: policy,
            storage: storage ?? FileTelemetryStorage(directory: FileTelemetryStorage.defaultDirectory(app: app, environment: configuration.environment)),
            transport: transport ?? URLSessionTelemetryTransport()
        )
        return TelemetryController(
            client: client, consent: store,
            lifecycle: TelemetryLifecycle(client: client, center: center),
            appIdentifier: app, isApplicationActive: isApplicationActive
        )
    }

    /// XCTest sets these in a host app it injects unit tests into.
    static func isHostingTests(_ environment: [String: String]) -> Bool {
        environment["XCTestConfigurationFilePath"] != nil || environment["XCTestBundlePath"] != nil
    }

    static func unavailable(consent: any TelemetryConsentStore) -> TelemetryController {
        TelemetryController(client: nil, consent: consent, lifecycle: nil, isApplicationActive: { false })
    }

    /// Applies the saved choice. Idempotent. No choice on file means on; an earlier opt-out means the client stays
    /// off and wipes anything left in storage.
    public func start() {
        guard !started, let client, let lifecycle else { return }
        started = true
        let enable = isEnabled
        enqueue { [self] in
            await client.setEnabled(enable)
            if enable, isEnabled { lifecycle.start(isApplicationActive: isApplicationActive()) }
        }
    }

    /// The user's choice. Turning it off is applied at once and persists: events stop, the queue and install id
    /// are erased, in-flight sends are cancelled. Turning it back on starts a new install.
    public func setEnabled(_ value: Bool) {
        guard let client, let lifecycle, value != isEnabled else { return }
        isEnabled = value
        consent.set(value ? .granted : .denied)
        if !value { lifecycle.stop() }
        enqueue { [self] in
            await client.setEnabled(value)
            if value, isEnabled { lifecycle.start(isApplicationActive: isApplicationActive()) }
        }
    }

    /// An explicit event. Only names and values declared in the app's `TelemetryPolicy` are sent.
    /// Returns immediately; nothing waits on the network.
    public nonisolated func track(_ name: String, properties: [String: TelemetryValue] = [:]) {
        guard let client else { return }
        Task(priority: .utility) { await client.track(name, properties: properties) }
    }

    /// Waits for queued consent changes to be applied. For tests.
    func settle() async { await pending?.value }

    private func enqueue(_ work: @escaping @MainActor () async -> Void) {
        let previous = pending
        pending = Task {
            await previous?.value
            await work()
        }
    }

    private static func isAppIdentifier(_ text: String) -> Bool {
        guard (1...128).contains(text.utf8.count) else { return false }
        return text.utf8.enumerated().allSatisfy { index, byte in
            let alphanumeric = (byte >= UInt8(ascii: "a") && byte <= UInt8(ascii: "z")) || (byte >= UInt8(ascii: "0") && byte <= UInt8(ascii: "9"))
            return alphanumeric || (index > 0 && (byte == UInt8(ascii: ".") || byte == UInt8(ascii: "_") || byte == UInt8(ascii: "-")))
        }
    }
}
