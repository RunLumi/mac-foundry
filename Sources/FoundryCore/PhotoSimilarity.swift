import Foundation
import ImageIO
import CoreGraphics
import UniformTypeIdentifiers

public struct VisualPhoto: Identifiable, Sendable {
    public let file: ScannedFile
    public let thumbnail: Data
    public let fingerprint: UInt64
    public var id: URL { file.url }
}
public struct VisualPair: Identifiable, Sendable {
    public let first: VisualPhoto
    public let second: VisualPhoto
    public let distance: Int
    public var id: String { first.id.path + "\0" + second.id.path }
}
public struct VisualScan: Sendable {
    public let pairs: [VisualPair]
    public let examined: Int
    public let skipped: Int
    public let truncated: Bool
}
public enum PhotoSimilarity {
    public static func distance(_ a: UInt64, _ b: UInt64) -> Int { (a ^ b).nonzeroBitCount }
    public static func scan(_ root: URL, threshold: Int = 6) throws -> VisualScan {
        guard (0...12).contains(threshold) else { throw UtilityError.invalid("Unsupported similarity threshold.") }
        return try LocalFiles.withAccess(to: root) { root in
            // Inspect file data rather than trusting a filename extension. A dynamic UTType
            // derived from an extension is not guaranteed to carry image conformance.
            let files = try UtilityFiles.scan(root).sorted { $0.url.path < $1.url.path }
            guard files.count <= 1000 else { throw UtilityError.invalid("Visual search supports up to 1,000 images. Choose a smaller folder.") }
            var photos: [VisualPhoto] = []
            var skipped = 0
            for file in files {
                try Task.checkCancellation()
                guard file.bytes <= 64 * 1024 * 1024,
                      let source = CGImageSourceCreateWithURL(file.url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary),
                      CGImageSourceGetCount(source) == 1,
                      let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                      let w = properties[kCGImagePropertyPixelWidth] as? Int,
                      let h = properties[kCGImagePropertyPixelHeight] as? Int,
                      w > 0, h > 0, w <= 40_000_000 / h,
                      let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                          kCGImageSourceCreateThumbnailFromImageAlways: true,
                          kCGImageSourceCreateThumbnailWithTransform: true,
                          kCGImageSourceThumbnailMaxPixelSize: 160
                      ] as CFDictionary),
                      let hash = fingerprint(image) else { skipped += 1; continue }
                let buffer = NSMutableData()
                guard let writer = CGImageDestinationCreateWithData(buffer, UTType.jpeg.identifier as CFString, 1, nil) else {
                    skipped += 1; continue
                }
                CGImageDestinationAddImage(writer, image, [kCGImageDestinationLossyCompressionQuality: 0.65] as CFDictionary)
                guard CGImageDestinationFinalize(writer), buffer.length <= 64 * 1024 else { skipped += 1; continue }
                photos.append(VisualPhoto(file: file, thumbnail: buffer as Data, fingerprint: hash))
            }
            var pairs: [VisualPair] = []
            var truncated = false
            for i in photos.indices {
                try Task.checkCancellation()
                for j in (i + 1)..<photos.count {
                    let d = distance(photos[i].fingerprint, photos[j].fingerprint)
                    if d <= threshold {
                        if pairs.count < 500 { pairs.append(VisualPair(first: photos[i], second: photos[j], distance: d)) }
                        else { truncated = true }
                    }
                }
            }
            pairs.sort { $0.distance < $1.distance }
            return VisualScan(pairs: pairs, examined: photos.count, skipped: skipped, truncated: truncated)
        }
    }
    private static func fingerprint(_ image: CGImage) -> UInt64? {
        var pixels = [UInt8](repeating: 0, count: 72)
        let ok = pixels.withUnsafeMutableBytes { bytes -> Bool in
            guard let canvas = CGContext(data: bytes.baseAddress, width: 9, height: 8,
                bitsPerComponent: 8, bytesPerRow: 9, space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            canvas.setFillColor(gray: 1, alpha: 1); canvas.fill(CGRect(x: 0, y: 0, width: 9, height: 8))
            canvas.interpolationQuality = .medium
            canvas.draw(image, in: CGRect(x: 0, y: 0, width: 9, height: 8))
            return true
        }
        guard ok else { return nil }
        var hash: UInt64 = 0
        for y in 0..<8 { for x in 0..<8 {
            if pixels[y * 9 + x] > pixels[y * 9 + x + 1] { hash |= UInt64(1) << (y * 8 + x) }
        } }
        return hash
    }
}
