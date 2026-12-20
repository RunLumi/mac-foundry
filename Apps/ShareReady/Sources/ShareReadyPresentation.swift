import SwiftUI

enum ShareReadyTab: String, CaseIterable, Identifiable, Sendable {
    case image, pdf, video

    var id: String { rawValue }

    var title: String {
        switch self {
        case .image: String(localized: "Image")
        case .pdf: String(localized: "PDF")
        case .video: String(localized: "Video")
        }
    }

    var systemImage: String {
        switch self {
        case .image: "photo"
        case .pdf: "doc"
        case .video: "film"
        }
    }

    var shortcut: KeyEquivalent {
        switch self {
        case .image: "1"
        case .pdf: "2"
        case .video: "3"
        }
    }
}

enum ShareReadyText {
    static func imageDimensions(width: Int, height: Int) -> String {
        String(format: String(localized: "%lld × %lld pixels"), Int64(width), Int64(height))
    }

    static func meetsLimit(bytes: Int) -> String {
        String(format: String(localized: "Meets selected %lld byte limit."), Int64(bytes))
    }

    static func pdfReadback(pages: Int, dpi: Int) -> String {
        String(format: String(localized: "%lld pages · render target %lld dpi"), Int64(pages), Int64(dpi))
    }

    static func pdfOriginal(bytes: Int) -> String {
        String(format: String(localized: "Original: %@ · within selected byte limit"),
               ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file))
    }

    static func videoReadback(duration: Double, preset: String) -> String {
        let seconds = String(format: "%.2f", duration)
        return String(format: String(localized: "%@ seconds · %@ preset"), seconds, preset)
    }

    static func videoOriginal(bytes: Int) -> String {
        String(format: String(localized: "Original: %@"),
               ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file))
    }

    /// Whole-percent reduction, rounded down so the claim is never overstated. Nil when there is no source size.
    static func savings(sourceBytes: Int, outputBytes: Int) -> String? {
        guard sourceBytes > 0, outputBytes >= 0 else { return nil }
        guard outputBytes < sourceBytes else { return String(localized: "No smaller than the original") }
        let percent = (sourceBytes - outputBytes) * 100 / sourceBytes
        guard percent > 0 else { return String(localized: "Less than 1% smaller") }
        return String(format: String(localized: "%lld%% smaller"), Int64(percent))
    }

    /// VoiceOver summary of the byte row: "From 1.2 MB to 450 KB, 62% smaller".
    static func sizeChange(source: String, output: String, savings: String?) -> String {
        let change = String(format: String(localized: "From %@ to %@"), source, output)
        guard let savings else { return change }
        return change + ", " + savings
    }
}
