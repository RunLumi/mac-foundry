import Foundation

public enum TelemetryEnvironment: String, Sendable, CaseIterable {
    case production, development, staging

    /// Debug builds report as development so they never mix with release numbers.
    public static var buildDefault: TelemetryEnvironment {
        #if DEBUG
        .development
        #else
        .production
        #endif
    }
}

/// Endpoint, ingestion key and key id, injected at build time. Never committed.
///
/// The key is the shared ingestion key, not an admin credential. It ships inside every build, so
/// it cannot prove an event is genuine. Anything that cannot be validated yields `nil`, and a
/// build without a valid configuration simply has no telemetry.
public struct TelemetryConfiguration: Sendable, Equatable, CustomStringConvertible, CustomDebugStringConvertible {
    public static let endpointInfoKey = "FoundryTelemetryEndpoint"
    public static let keyInfoKey = "FoundryTelemetryKey"
    public static let keyIDInfoKey = "FoundryTelemetryKeyID"
    public static let environmentInfoKey = "FoundryTelemetryEnvironment"

    static let endpointVariable = "FOUNDRY_TELEMETRY_ENDPOINT"
    static let keyVariable = "FOUNDRY_TELEMETRY_KEY"
    static let keyIDVariable = "FOUNDRY_TELEMETRY_KEY_ID"
    static let environmentVariable = "FOUNDRY_TELEMETRY_ENVIRONMENT"

    /// The full `https://host/v1/ingest` URL.
    let endpoint: URL
    let keyBytes: Data
    let keyID: String
    let environment: TelemetryEnvironment

    /// `endpoint` may be a bare host (`telemetry.example.com`), which avoids the `//` comment trap in
    /// `.xcconfig` files, or an `https://` origin. Anything else is rejected.
    init?(endpoint: String, key: String, keyID: String = "v1", environment: TelemetryEnvironment = .buildDefault) {
        guard let url = Self.ingestURL(from: endpoint),
              let bytes = Base64URL.decode(key), bytes.count == 32,
              Self.isKeyID(keyID) else { return nil }
        self.endpoint = url
        self.keyBytes = bytes
        self.keyID = keyID
        self.environment = environment
    }

    /// Reads Info.plist values first (filled from `.xcconfig` build settings) and falls back to
    /// `FOUNDRY_TELEMETRY_*` environment variables per field, which suits an Xcode scheme on a developer Mac.
    static func load(
        info: [String: Any]?,
        environment variables: [String: String],
        defaultEnvironment: TelemetryEnvironment = .buildDefault
    ) -> TelemetryConfiguration? {
        func value(_ infoKey: String, _ variable: String) -> String? {
            if let text = info?[infoKey] as? String, !text.isEmpty { return text }
            if let text = variables[variable], !text.isEmpty { return text }
            return nil
        }
        guard let endpoint = value(endpointInfoKey, endpointVariable),
              let key = value(keyInfoKey, keyVariable) else { return nil }
        let keyID = value(keyIDInfoKey, keyIDVariable) ?? "v1"
        let environment = value(environmentInfoKey, environmentVariable).flatMap(TelemetryEnvironment.init(rawValue:)) ?? defaultEnvironment
        return TelemetryConfiguration(endpoint: endpoint, key: key, keyID: keyID, environment: environment)
    }

    public var description: String {
        "TelemetryConfiguration(host: \(endpoint.host ?? "?"), keyID: \(keyID), key: <redacted>, environment: \(environment.rawValue))"
    }

    public var debugDescription: String { description }

    private static func ingestURL(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        // A bare host has no scheme. "https:/" and similar half-written schemes must not become a host name.
        guard trimmed.contains("://") || !trimmed.contains(":/") else { return nil }
        let candidate = trimmed.contains("://") ? trimmed : "https://" + trimmed
        guard var components = URLComponents(string: candidate),
              components.scheme == "https",
              let host = components.host, isHostName(host),
              components.user == nil, components.password == nil,
              components.query == nil, components.fragment == nil,
              components.path.isEmpty || components.path == "/" else { return nil }
        components.path = "/v1/ingest"
        return components.url
    }

    private static func isHostName(_ host: String) -> Bool {
        !host.isEmpty && host.utf8.allSatisfy {
            ($0 >= UInt8(ascii: "a") && $0 <= UInt8(ascii: "z")) || ($0 >= UInt8(ascii: "A") && $0 <= UInt8(ascii: "Z"))
                || ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) || $0 == UInt8(ascii: ".") || $0 == UInt8(ascii: "-")
        }
    }

    private static func isKeyID(_ text: String) -> Bool {
        (1...32).contains(text.utf8.count) && text.utf8.allSatisfy {
            ($0 >= UInt8(ascii: "a") && $0 <= UInt8(ascii: "z")) || ($0 >= UInt8(ascii: "A") && $0 <= UInt8(ascii: "Z"))
                || ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) || $0 == UInt8(ascii: "_") || $0 == UInt8(ascii: "-")
        }
    }
}
