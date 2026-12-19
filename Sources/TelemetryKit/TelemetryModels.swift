import Foundation

/// One queued event. Only these fields ever leave the app per event.
struct TelemetryEvent: Codable, Equatable, Sendable {
    let id: String
    let installID: String
    let sessionID: String?
    let name: String
    /// UTC epoch milliseconds.
    let occurredAt: Int64
    let props: [String: TelemetryValue]

    enum CodingKeys: String, CodingKey {
        case id, name, props
        case installID = "install_id"
        case sessionID = "session_id"
        case occurredAt = "occurred_at"
    }
}

/// Everything persisted between launches for one app and environment.
struct TelemetryState: Codable, Equatable, Sendable {
    static let currentVersion = 1

    /// A session that has started and not yet been closed by `background()`.
    struct OpenSession: Codable, Equatable, Sendable {
        let id: String
        let startedAt: Int64
        var lastActiveAt: Int64
    }

    var version = TelemetryState.currentVersion
    var installID: String?
    var queue: [TelemetryEvent] = []
    var openSession: OpenSession?

    init(installID: String? = nil, queue: [TelemetryEvent] = [], openSession: OpenSession? = nil) {
        self.installID = installID
        self.queue = queue
        self.openSession = openSession
    }
}

/// Coarse facts about the app and system. No hardware, advertising or account identifiers.
struct TelemetryMetadata: Sendable, Equatable {
    static let sdkVersion = "swift-0.1.0"

    var version: String?
    var os: String?
    var device: String?
    var locale: String?
    var arch: String?
    var sdkVersion: String?

    static func current(
        info: [String: Any]?,
        locale: Locale = .current,
        operatingSystem: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion
    ) -> TelemetryMetadata {
        let version = (info?["CFBundleShortVersionString"] as? String).flatMap { TelemetryPolicy.isCode($0) ? $0 : nil }
        let localeText = localeIdentifier(language: locale.language.languageCode?.identifier, region: locale.region?.identifier)
        #if arch(arm64)
        let arch = "arm64"
        #else
        let arch = "x86_64"
        #endif
        return TelemetryMetadata(
            version: version,
            os: "\(operatingSystem.majorVersion).\(operatingSystem.minorVersion)",
            device: "mac",
            locale: localeText,
            arch: arch,
            sdkVersion: Self.sdkVersion
        )
    }

    /// Language and region only, in the service's `[A-Za-z0-9-]{1,24}` shape. Nothing finer, such as calendars or variants.
    static func localeIdentifier(language: String?, region: String?) -> String? {
        guard let language else { return nil }
        let text = [language, region].compactMap { $0 }.joined(separator: "-")
        let safe = text.utf8.allSatisfy {
            ($0 >= UInt8(ascii: "a") && $0 <= UInt8(ascii: "z")) || ($0 >= UInt8(ascii: "A") && $0 <= UInt8(ascii: "Z"))
                || ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) || $0 == UInt8(ascii: "-")
        }
        return (1...24).contains(text.utf8.count) && safe ? text : nil
    }
}

/// The clear-text body that gets encrypted.
struct TelemetryBatch: Encodable {
    let app: String
    let environment: String
    let metadata: TelemetryMetadata
    let events: [TelemetryEvent]

    enum CodingKeys: String, CodingKey {
        case app, environment, platform, version, os, device, locale, arch, events
        case sdkVersion = "sdk_version"
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(app, forKey: .app)
        try container.encode(environment, forKey: .environment)
        try container.encode("macos", forKey: .platform)
        try container.encodeIfPresent(metadata.version, forKey: .version)
        try container.encodeIfPresent(metadata.os, forKey: .os)
        try container.encodeIfPresent(metadata.device, forKey: .device)
        try container.encodeIfPresent(metadata.locale, forKey: .locale)
        try container.encodeIfPresent(metadata.arch, forKey: .arch)
        try container.encodeIfPresent(metadata.sdkVersion, forKey: .sdkVersion)
        try container.encode(events, forKey: .events)
    }
}

/// Reasons telemetry gave up on something. Never carries content, only the kind of failure.
enum TelemetryIssue: Equatable, Sendable {
    case storageWriteFailed
    case encryptionFailed
    case networkFailed
    case serverRejected(status: Int)
    case serverUnavailable(status: Int)
    case eventTooLarge
}

struct TelemetryLimits: Sendable {
    var maxQueueEvents = 500
    var maxQueueBytes = 256 * 1024
    var maxBatchEvents = 25
    var maxPlaintextBytes = TelemetryEnvelope.maxPlaintextBytes
    /// The service rejects events older than seven days, so prune an hour early to absorb clock skew and delay.
    var maxEventAge: TimeInterval = 7 * 86_400 - 3_600
}
