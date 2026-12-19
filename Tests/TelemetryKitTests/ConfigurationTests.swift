import Foundation
import Testing
@testable import TelemetryKit

@Suite("Configuration")
struct ConfigurationTests {
    @Test("accepts an https endpoint, a bare host and a trailing slash")
    func acceptedEndpoints() throws {
        for endpoint in ["https://telemetry.example.test", "telemetry.example.test", " https://telemetry.example.test/ "] {
            let configuration = try #require(TelemetryConfiguration(endpoint: endpoint, key: vectorKey))
            #expect(configuration.endpoint.absoluteString == "https://telemetry.example.test/v1/ingest")
        }
        let withPort = try #require(TelemetryConfiguration(endpoint: "https://telemetry.example.test:8443", key: vectorKey))
        #expect(withPort.endpoint.absoluteString == "https://telemetry.example.test:8443/v1/ingest")
    }

    @Test("rejects http, credentials, paths, queries and unexpanded build settings")
    func rejectedEndpoints() {
        let bad = [
            "", "   ", "http://telemetry.example.test", "ftp://telemetry.example.test",
            "https://user:pw@telemetry.example.test", "https://telemetry.example.test/other",
            "https://telemetry.example.test?x=1", "https://telemetry.example.test#frag",
            "$(FOUNDRY_TELEMETRY_ENDPOINT)", "https://", "https://bad host.test", "https:/",
        ]
        for endpoint in bad {
            #expect(TelemetryConfiguration(endpoint: endpoint, key: vectorKey) == nil, "\(endpoint)")
        }
    }

    @Test("rejects keys that are not 32 base64url bytes")
    func rejectedKeys() {
        for key in ["", "AAEC", "$(FOUNDRY_TELEMETRY_KEY)", vectorKey + "A", "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=", "+AECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8"] {
            #expect(TelemetryConfiguration(endpoint: testEndpoint, key: key) == nil, "\(key)")
        }
    }

    @Test("rejects malformed key ids")
    func rejectedKeyIDs() {
        for kid in ["", "has space", String(repeating: "a", count: 33), "bad/slash"] {
            #expect(TelemetryConfiguration(endpoint: testEndpoint, key: vectorKey, keyID: kid) == nil, "\(kid)")
        }
        #expect(TelemetryConfiguration(endpoint: testEndpoint, key: vectorKey, keyID: "v1-b_2") != nil)
    }

    @Test("never prints the key")
    func redacts() throws {
        let configuration = try #require(TelemetryConfiguration(endpoint: testEndpoint, key: vectorKey))
        #expect(!"\(configuration)".contains(vectorKey))
        #expect(!String(reflecting: configuration).contains(vectorKey))
        #expect("\(configuration)".contains("redacted"))
    }

    @Test("loads from Info.plist values and falls back to the environment per field")
    func loads() throws {
        let info: [String: Any] = [
            TelemetryConfiguration.endpointInfoKey: "telemetry.example.test",
            TelemetryConfiguration.keyInfoKey: vectorKey,
            TelemetryConfiguration.keyIDInfoKey: "v2",
            TelemetryConfiguration.environmentInfoKey: "staging",
        ]
        let fromInfo = try #require(TelemetryConfiguration.load(info: info, environment: [:]))
        #expect(fromInfo.keyID == "v2")
        #expect(fromInfo.environment == .staging)

        let env = [
            "FOUNDRY_TELEMETRY_ENDPOINT": "https://env.example.test",
            "FOUNDRY_TELEMETRY_KEY": vectorKey,
        ]
        let fromEnv = try #require(TelemetryConfiguration.load(info: nil, environment: env, defaultEnvironment: .development))
        #expect(fromEnv.endpoint.host == "env.example.test")
        #expect(fromEnv.keyID == "v1")
        #expect(fromEnv.environment == .development)

        let mixed = try #require(TelemetryConfiguration.load(
            info: [TelemetryConfiguration.endpointInfoKey: "info.example.test"],
            environment: env
        ))
        #expect(mixed.endpoint.host == "info.example.test")
    }

    @Test("empty, missing or non-string values mean no configuration")
    func missingConfiguration() {
        #expect(TelemetryConfiguration.load(info: nil, environment: [:]) == nil)
        #expect(TelemetryConfiguration.load(info: [:], environment: [:]) == nil)
        // An unset xcconfig variable expands to an empty string.
        #expect(TelemetryConfiguration.load(info: [
            TelemetryConfiguration.endpointInfoKey: "", TelemetryConfiguration.keyInfoKey: "",
        ], environment: [:]) == nil)
        #expect(TelemetryConfiguration.load(info: [
            TelemetryConfiguration.endpointInfoKey: 5, TelemetryConfiguration.keyInfoKey: vectorKey,
        ], environment: [:]) == nil)
        #expect(TelemetryConfiguration.load(info: [
            TelemetryConfiguration.endpointInfoKey: testEndpoint,
        ], environment: [:]) == nil)
    }

    @Test("an unknown environment falls back to the build default")
    func unknownEnvironment() throws {
        let info: [String: Any] = [
            TelemetryConfiguration.endpointInfoKey: testEndpoint,
            TelemetryConfiguration.keyInfoKey: vectorKey,
            TelemetryConfiguration.environmentInfoKey: "qa-lab",
        ]
        let configuration = try #require(TelemetryConfiguration.load(info: info, environment: [:], defaultEnvironment: .staging))
        #expect(configuration.environment == .staging)
    }
}
