import Foundation

public enum ShowClock {
    public static func format(remaining: Int) -> String {
        let seconds = remaining.magnitude
        let hours = seconds / 3600
        let minutes = (seconds / 60) % 60
        let remainder = seconds % 60
        let sign = remaining < 0 ? "+" : ""
        if hours > 0 { return sign + String(format: "%llu:%02llu:%02llu", UInt64(hours), UInt64(minutes), UInt64(remainder)) }
        return sign + String(format: "%02llu:%02llu", UInt64(minutes), UInt64(remainder))
    }
}
public extension ShowCSV {
    static func encode(_ cues: [ShowCue]) -> String {
        func quoted(_ value: String) -> String { "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        return (["title,speaker,seconds"] + cues.map { "\(quoted($0.title)),\(quoted($0.speaker)),\($0.seconds)" }).joined(separator: "\n") + "\n"
    }
}
