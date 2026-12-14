import Foundation

/// What an app is allowed to send. Everything not named here is dropped before it is queued.
///
/// - Event names are declared by the app, so a name can never be built from user content.
/// - Property keys come from a small fixed list shared with the service.
/// - A string property value is sent only if the app enumerated that exact value for that key.
///   Numbers and booleans are bounded. File names, paths and free text therefore cannot pass.
public struct TelemetryPolicy: Sendable, Equatable {
    /// Lifecycle and revenue names the SDK owns. Apps cannot emit these through `track`.
    static let reservedEvents: Set<String> = [
        "first_open", "session_start", "active_day", "session_end", "telemetry_queue_loss",
        "purchase_completed", "ad_impression",
    ]

    /// Property keys the service accepts, minus its revenue keys, which Mac Foundry never sends.
    static let allowedPropertyKeys: Set<String> = [
        "feature", "level", "duration_seconds", "duration_ms", "error_code",
        "source", "result", "reason", "step", "dropped_count",
    ]

    private static let maxProperties = 8
    private static let maxNumber: UInt = 1_000_000_000_000

    let events: Set<String>
    let stringValues: [String: Set<String>]

    public init(events: Set<String> = [], stringValues: [String: Set<String>] = [:]) {
        self.events = events.filter { Self.isCode($0) && !Self.reservedEvents.contains($0) }
        var cleaned: [String: Set<String>] = [:]
        for (key, values) in stringValues where Self.allowedPropertyKeys.contains(key) {
            let safe = values.filter(Self.isCode)
            if !safe.isEmpty { cleaned[key] = safe }
        }
        self.stringValues = cleaned
    }

    /// Returns the properties that may be sent, or nil if the event itself is not allowed.
    func sanitize(event: String, properties: [String: TelemetryValue]) -> [String: TelemetryValue]? {
        guard events.contains(event) else { return nil }
        var clean: [String: TelemetryValue] = [:]
        for key in properties.keys.sorted() where clean.count < Self.maxProperties {
            guard Self.allowedPropertyKeys.contains(key), let value = properties[key], accepts(value, for: key) else { continue }
            clean[key] = value
        }
        return clean
    }

    private func accepts(_ value: TelemetryValue, for key: String) -> Bool {
        switch value {
        case .bool:
            return true
        case .int(let number):
            return number.magnitude <= Self.maxNumber
        case .double(let number):
            return number.isFinite && abs(number) <= Double(Self.maxNumber)
        case .string(let text):
            return stringValues[key]?.contains(text) == true
        }
    }

    /// The service's identifier shape: `[A-Za-z0-9][A-Za-z0-9_.-]{0,63}`, ASCII only.
    static func isCode(_ text: String) -> Bool {
        let bytes = Array(text.utf8)
        guard (1...64).contains(bytes.count), isAlphanumeric(bytes[0]) else { return false }
        return bytes.dropFirst().allSatisfy { isAlphanumeric($0) || $0 == UInt8(ascii: "_") || $0 == UInt8(ascii: ".") || $0 == UInt8(ascii: "-") }
    }

    private static func isAlphanumeric(_ byte: UInt8) -> Bool {
        (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(byte)
            || (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(byte)
            || (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(byte)
    }
}
