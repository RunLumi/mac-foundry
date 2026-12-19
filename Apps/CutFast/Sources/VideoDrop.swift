import Foundation
import UniformTypeIdentifiers

enum VideoDropError: Error, Equatable {
    case none, multiple, folder, notMovie

    var message: String {
        switch self {
        case .none: String(localized: "Drop one video file.")
        case .multiple: String(localized: "Drop one video at a time.")
        case .folder: String(localized: "Drop a video file, not a folder.")
        case .notMovie: String(localized: "This file is not a video CutFast can open.")
        }
    }
}

enum VideoDrop {
    static func accept(_ urls: [URL]) -> Result<URL, VideoDropError> {
        guard let url = urls.first else { return .failure(.none) }
        guard urls.count == 1 else { return .failure(.multiple) }
        if url.hasDirectoryPath || (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true {
            return .failure(.folder)
        }
        guard UTType(filenameExtension: url.pathExtension)?.conforms(to: .movie) == true else {
            return .failure(.notMovie)
        }
        return .success(url)
    }
}
