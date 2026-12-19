import Foundation
import Testing
@testable import TelemetryKit

@Suite("Policy")
struct PolicyTests {
    private let policy = TelemetryPolicy(
        events: ["feature_used", "export_done"],
        stringValues: ["feature": ["export", "import"], "result": ["ok", "failed"]]
    )

    @Test("only declared event names pass")
    func declaredEventsOnly() {
        #expect(policy.sanitize(event: "feature_used", properties: [:]) != nil)
        #expect(policy.sanitize(event: "export_done", properties: [:]) != nil)
        #expect(policy.sanitize(event: "opened_contract_pdf", properties: [:]) == nil)
        #expect(TelemetryPolicy().sanitize(event: "feature_used", properties: [:]) == nil)
    }

    @Test("lifecycle and revenue names are reserved for the SDK")
    func reservedNames() {
        let greedy = TelemetryPolicy(events: [
            "first_open", "session_start", "active_day", "session_end", "telemetry_queue_loss",
            "purchase_completed", "ad_impression", "feature_used",
        ])
        #expect(greedy.events == ["feature_used"])
        for name in TelemetryPolicy.reservedEvents {
            #expect(greedy.sanitize(event: name, properties: [:]) == nil)
        }
    }

    @Test("malformed names are dropped when the policy is built")
    func malformedNames() {
        let built = TelemetryPolicy(events: ["ok_name", "has space", "", "-leading", "tab\tname", "émoji", String(repeating: "a", count: 65), String(repeating: "a", count: 64)])
        #expect(built.events == ["ok_name", String(repeating: "a", count: 64)])
    }

    @Test("string values pass only when enumerated for that key")
    func stringValuesAreEnumerated() throws {
        let clean = try #require(policy.sanitize(event: "feature_used", properties: [
            "feature": "export", "result": "ok",
        ]))
        #expect(clean == ["feature": "export", "result": "ok"])

        // Content-bearing strings never pass, even if they look like safe tokens.
        let dropped = try #require(policy.sanitize(event: "feature_used", properties: [
            "feature": "Q3-Contract.pdf", "result": "export", "reason": "export", "step": "anything",
        ]))
        #expect(dropped.isEmpty)
    }

    @Test("property keys outside the allowlist are dropped")
    func keyAllowlist() throws {
        let clean = try #require(policy.sanitize(event: "feature_used", properties: [
            "filename": 1, "path": true, "email": "a", "transaction_id": 1, "currency": "usd", "amount_minor": 5,
            "duration_ms": 120, "level": true,
        ]))
        #expect(clean == ["duration_ms": 120, "level": true])
        #expect(TelemetryPolicy.allowedPropertyKeys.isSuperset(of: ["feature", "duration_seconds", "dropped_count"]))
    }

    @Test("numbers must be finite and within 1e12")
    func numberBounds() throws {
        let clean = try #require(policy.sanitize(event: "feature_used", properties: [
            "duration_ms": 1_000_000_000_000, "duration_seconds": .double(2.5), "level": .double(.infinity),
            "step": .double(.nan), "error_code": 1_000_000_000_001, "dropped_count": -3,
        ]))
        #expect(clean == ["duration_ms": 1_000_000_000_000, "duration_seconds": .double(2.5), "dropped_count": -3])
        let extreme = try #require(policy.sanitize(event: "feature_used", properties: ["level": .int(Int.min)]))
        #expect(extreme.isEmpty)
    }

    @Test("at most eight properties survive, chosen deterministically")
    func eightPropertyCap() throws {
        let policy = TelemetryPolicy(events: ["e"])
        var props: [String: TelemetryValue] = [:]
        for key in TelemetryPolicy.allowedPropertyKeys { props[key] = 1 }
        let clean = try #require(policy.sanitize(event: "e", properties: props))
        #expect(clean.count == min(8, TelemetryPolicy.allowedPropertyKeys.count))
        let again = try #require(policy.sanitize(event: "e", properties: props))
        #expect(clean == again)
    }

    @Test("enumerated values that are not safe tokens are discarded at build time")
    func unsafeEnumeration() throws {
        let built = TelemetryPolicy(events: ["e"], stringValues: [
            "feature": ["fine", "has space", "slash/er", ""],
            "filename": ["x"],
        ])
        #expect(built.stringValues == ["feature": ["fine"]])
    }

    @Test("values encode as plain JSON scalars and decode back")
    func valueCoding() throws {
        let values: [String: TelemetryValue] = ["a": true, "b": 3, "c": 2.5, "d": "x"]
        let data = try JSONEncoder().encode(values)
        let json = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(json["a"] as? Bool == true)
        #expect(json["b"] as? Int == 3)
        #expect(json["c"] as? Double == 2.5)
        #expect(json["d"] as? String == "x")
        #expect(try JSONDecoder().decode([String: TelemetryValue].self, from: data) == values)
        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(TelemetryValue.self, from: Data("[1]".utf8))
        }
    }
}
