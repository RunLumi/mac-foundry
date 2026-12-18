import Foundation

/// English report text for the review PDF. The review PDF is English by design, so these
/// strings are not localized and numbers never follow the user's locale.
enum ReportCriteria {
    /// Millimetres with "." as decimal separator: whole numbers have no decimals,
    /// other values keep up to two decimals with trailing zeros trimmed.
    static func mmText(_ value: Double) -> String {
        var text = String(format: "%.2f", value)
        if text.contains(".") {
            while text.hasSuffix("0") { text.removeLast() }
            if text.hasSuffix(".") { text.removeLast() }
        }
        return text
    }

    /// The criteria line printed in the review PDF.
    static func line(bleed: Double, width: Double, height: Double) -> String {
        let bleedText = "Minimum bleed: \(mmText(bleed)) mm"
        if width == 0 && height == 0 {
            return "\(bleedText) · Target trim: any size"
        }
        let preset = TrimPreset.matching(width: width, height: height)
        if let name = preset.englishName, let size = preset.size {
            return "\(bleedText) · Target trim: \(name) (\(mmText(size.width)) × \(mmText(size.height)) mm)"
        }
        return "\(bleedText) · Target trim: \(mmText(width)) × \(mmText(height)) mm"
    }

    /// Default export file name without extension.
    static func fileName(reference: String, date: Date, timeZone: TimeZone = .current) -> String {
        let stamp = formatted(date, format: "yyyy-MM-dd", timeZone: timeZone)
        let cleaned = cleanReference(reference)
        return cleaned.isEmpty ? "Preflight-Review-\(stamp)" : "Preflight-Review-\(cleaned)-\(stamp)"
    }

    /// "Made: 2026-12-18 22:40" in the given time zone.
    static func madeLine(_ date: Date, timeZone: TimeZone = .current) -> String {
        "Made: " + formatted(date, format: "yyyy-MM-dd HH:mm", timeZone: timeZone)
    }

    private static let maximumReferenceLength = 80

    /// Keeps letters, digits, "-" and "_". Each run of other characters becomes one "-".
    /// Leading and trailing "-" are removed, and the result is capped at 80 characters.
    private static func cleanReference(_ reference: String) -> String {
        let trimmed = reference.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        var result = ""
        var inRun = false
        for character in trimmed {
            if character.unicodeScalars.allSatisfy({ allowed.contains($0) }) {
                result.append(character)
                inRun = false
            } else if !inRun {
                result.append("-")
                inRun = true
            }
        }
        let capped = String(trimHyphens(result).prefix(maximumReferenceLength))
        return trimHyphens(capped)
    }

    private static func trimHyphens(_ text: String) -> String {
        var value = Substring(text)
        while value.hasPrefix("-") { value.removeFirst() }
        while value.hasSuffix("-") { value.removeLast() }
        return String(value)
    }

    private static func formatted(_ date: Date, format: String, timeZone: TimeZone) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = format
        return formatter.string(from: date)
    }
}

private extension TrimPreset {
    /// English name for the report. Nil for presets that are not named (any and custom).
    var englishName: String? {
        switch self {
        case .a4: return "A4"
        case .a5: return "A5"
        case .a6: return "A6"
        case .usLetter: return "US Letter"
        case .usLegal: return "US Legal"
        case .businessCard: return "Business card"
        case .any, .custom: return nil
        }
    }
}
