import AppKit
import Foundation
import Observation

/// The one object an app touches. Build it once at launch, call `start()`, and optionally mount
/// `TelemetryConsentToggle` somewhere the user can find it.
///
/// A build that has no endpoint and key gets an inert controller: `isAvailable` is false, nothing is
/// stored, nothing is sent, and the consent toggle renders nothing. A configured build still sends
/// nothing until the user turns the toggle on. Consent is read before the client is touched.
@MainActor
@Observable
public final class TelemetryController {
    /// True only when this build carries a valid endpoint and ingestion key.
    public let isAvailable: Bool
    /// True only after the user explicitly opted in.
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
        isEnabled = client != nil && consent.decision == .granted
    }

    /// Reads the build configuration from the app's Info.plist (and `FOUNDRY_TELEMETRY_*` variables).
    /// Returns an inert controller when the build has none.
    public static func live(
        policy: TelemetryPolicy,
        bundle: Bundle = .main,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> TelemetryController {
        make(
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

    static func unavailable(consent: any TelemetryConsentStore) -> TelemetryController {
        TelemetryController(client: nil, consent: consent, lifecycle: nil, isApplicationActive: { false })
    }

    /// Applies the saved consent. Idempotent. With no consent on file the client is told to stay off and wipe its storage.
    public func start() {
        guard !started, let client, let lifecycle else { return }
        started = true
        let enable = isEnabled
        enqueue { [self] in
            await client.setEnabled(enable)
            if enable, isEnabled { lifecycle.start(isApplicationActive: isApplicationActive()) }
        }
    }

    /// The user's choice. Opting out is applied at once: events stop, the queue is erased, in-flight sends are cancelled.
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
