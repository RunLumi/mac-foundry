import Foundation
import ImageIO

/// Words for a perceptual-fingerprint distance. These describe the fingerprint only, never identity.
enum Closeness: Sendable, Equatable {
    case veryClose, close, loose

    static func band(forDistance d: Int) -> Closeness {
        switch d {
        case 0...2: .veryClose
        case 3...6: .close
        default: .loose
        }
    }

    var label: String {
        switch self {
        case .veryClose: String(localized: "Very close")
        case .close: String(localized: "Close")
        case .loose: String(localized: "Loose")
        }
    }

    var symbolName: String {
        switch self {
        case .veryClose: "circle.fill"
        case .close: "circle.lefthalf.filled"
        case .loose: "circle.dashed"
        }
    }
}

struct PixelSize: Equatable, Sendable {
    let width: Int
    let height: Int
}

enum SizeComparison: Equatable, Sendable {
    case same, different, unknown
}

/// Pair facts from file metadata only. Never decodes pixels.
enum PairFacts {
    static func compare(_ a: PixelSize?, _ b: PixelSize?) -> SizeComparison {
        guard let a, let b else { return .unknown }
        return a == b ? .same : .different
    }

    static func pixelSize(of url: URL) -> PixelSize? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0 else { return nil }
        // EXIF orientations 5-8 are rotated by 90 degrees, so the displayed size swaps axes.
        let orientation = properties[kCGImagePropertyOrientation] as? Int ?? 1
        if (5...8).contains(orientation) {
            return PixelSize(width: height, height: width)
        }
        return PixelSize(width: width, height: height)
    }
}
