import Foundation

enum TrimPreset: String, CaseIterable, Identifiable, Sendable {
    case any, a4, a5, a6, usLetter, usLegal, businessCard, custom

    var id: String { rawValue }

    /// Millimetres, portrait orientation. Nil for custom.
    var size: (width: Double, height: Double)? {
        switch self {
        case .any: return (0, 0)
        case .a4: return (210, 297)
        case .a5: return (148, 210)
        case .a6: return (105, 148)
        case .usLetter: return (215.9, 279.4)
        case .usLegal: return (215.9, 355.6)
        case .businessCard: return (85, 55)
        case .custom: return nil
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .any: return "Any size"
        case .a4: return "A4"
        case .a5: return "A5"
        case .a6: return "A6"
        case .usLetter: return "US Letter"
        case .usLegal: return "US Legal"
        case .businessCard: return "Business card"
        case .custom: return "Custom"
        }
    }

    /// Orientation matters: 297 × 210 does not match A4 and resolves to custom.
    static func matching(width: Double, height: Double) -> TrimPreset {
        allCases.first { preset in
            guard preset != .custom, let size = preset.size else { return false }
            return abs(size.width - width) <= 0.01 && abs(size.height - height) <= 0.01
        } ?? .custom
    }
}

enum ProfileCheck {
    /// Mirrors the PreflightEngine guard. Returns the first problem found, or nil when valid.
    static func problem(bleed: Double, width: Double, height: Double) -> String? {
        guard bleed.isFinite, (0...30).contains(bleed) else {
            return String(localized: "Minimum bleed must be between 0 and 30 mm.")
        }
        guard width.isFinite, height.isFinite, (0...2000).contains(width), (0...2000).contains(height) else {
            return String(localized: "Trim width and height must be between 0 and 2000 mm.")
        }
        guard (width == 0) == (height == 0) else {
            return String(localized: "Set both trim width and height, or leave both at 0 for any size.")
        }
        return nil
    }
}
