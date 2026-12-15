import Foundation
import UniformTypeIdentifiers

/// Routes a drag-and-drop payload to one image recognition job. Pure rules first; `liveRoute` reads the file system.
enum ImageDrop {
    enum Outcome: Equatable, Sendable {
        case image(URL)
        case refused(String)
    }

    static func route(_ urls: [URL], isImage: (URL) -> Bool) -> Outcome {
        guard let first = urls.first else {
            return .refused(String(localized: "Drop one image to recognize."))
        }
        guard urls.count == 1 else {
            return .refused(String(localized: "Drop one image at a time."))
        }
        guard first.isFileURL, isImage(first) else {
            return .refused(String(localized: "ScreenText reads still images. Drop a PNG, JPEG, TIFF, or other supported image."))
        }
        return .image(first)
    }

    static func liveRoute(_ urls: [URL]) -> Outcome {
        route(urls) { url in
            let keys: Set<URLResourceKey> = [.isRegularFileKey, .isSymbolicLinkKey, .contentTypeKey]
            guard let values = try? url.resourceValues(forKeys: keys),
                  values.isRegularFile == true,
                  values.isSymbolicLink != true,
                  let type = values.contentType else { return false }
            return type.conforms(to: .image)
        }
    }
}
