import Foundation

/// Space needed for one passthrough export: the temporary clip plus the published copy.
enum ExportSpace {
    /// Covers filesystem bookkeeping and small metadata writes beyond the two copies.
    static let fixedMargin: Int64 = 16 * 1024 * 1024

    /// Estimates bytes for the clip (proportional to its share of the source) written twice, with 10% headroom.
    static func estimateBytes(sourceBytes: Int, duration: Double, length: Double) -> Int64 {
        guard sourceBytes > 0 else { return fixedMargin }
        let fraction: Double
        if duration.isFinite, duration > 0, length.isFinite, length > 0 {
            fraction = min(max(length / duration, 0), 1)
        } else {
            fraction = 0
        }
        let clipBytes = Double(sourceBytes) * fraction
        let total = (clipBytes * 2 * 1.1).rounded(.up)
        let ceiling = Double(Int64.max - fixedMargin)
        let clipped: Int64 = total.isFinite && total < ceiling ? Int64(total) : Int64.max - fixedMargin
        return clipped + fixedMargin
    }

    /// Unknown free space (nil) is allowed through: the check only refuses what it can prove is too large.
    static func check(required: Int64, available: Int64?) -> Result<Void, ExportSpaceError> {
        guard let available, available < required else { return .success(()) }
        return .failure(ExportSpaceError(required: required, available: available))
    }
}

struct ExportSpaceError: Error, Equatable {
    let required: Int64
    let available: Int64

    var message: String {
        let needed = ByteCountFormatter.string(fromByteCount: required, countStyle: .file)
        let free = ByteCountFormatter.string(fromByteCount: available, countStyle: .file)
        return String(localized: "Not enough free space to export this clip. It needs about \(needed), and \(free) is available. Free some space or shorten the range.")
    }
}
