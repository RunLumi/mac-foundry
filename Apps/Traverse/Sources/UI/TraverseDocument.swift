import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let traverseDescription = UTType(exportedAs: "com.runlumi.traverse.description", conformingTo: .json)
}

/// One legal description per document. Saved by the system document architecture
/// (autosave, versions, duplicate, revert).
struct TraverseDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.traverseDescription]
    static let currentVersion = 1

    var text: String
    var threshold: Double

    init(text: String = "", threshold: Double = DescriptionCheck.defaultThreshold) {
        self.text = text
        self.threshold = threshold
    }

    private struct Stored: Codable {
        var version: Int
        var text: String
        var threshold: Double
    }

    enum Failure: Error, LocalizedError {
        case unreadable, newerVersion
        var errorDescription: String? {
            switch self {
            case .unreadable: "This Traverse document is damaged or is not a Traverse document."
            case .newerVersion: "This document was saved by a newer version of Traverse."
            }
        }
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw Failure.unreadable }
        try self.init(data: data)
    }

    init(data: Data) throws {
        guard data.count <= DescriptionImport.maximumBytes * 2,
              let stored = try? JSONDecoder().decode(Stored.self, from: data) else { throw Failure.unreadable }
        guard stored.version <= Self.currentVersion else { throw Failure.newerVersion }
        guard (stored.text as NSString).length <= DescriptionParser.maximumCharacters,
              stored.threshold.isFinite, stored.threshold >= 100, stored.threshold <= 1_000_000 else { throw Failure.unreadable }
        text = stored.text
        threshold = stored.threshold
    }

    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(Stored(version: Self.currentVersion, text: text, threshold: threshold))
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: try encoded())
    }
}

enum SampleDescription {
    static let title = "Harrow Creek Tract (sample)"
    /// Synthetic. Call 3 carries a deliberate typo so the sample shows the typo search.
    static let text = """
    SAMPLE. Synthetic description; not a real parcel.

    Commencing at the northwest corner of Lot 12, Block 4; thence S 12°15'30" E, 85.40 feet to an iron rod set, \
    the POINT OF BEGINNING;
    thence N 05°16'48" E, a distance of 414.13 feet to an iron rod;
    thence North 78 degrees 42 minutes 42 seconds East 268.97 feet along the south line of Mill Road;
    thence N29-58-14E 307.77' to a fence post;
    thence S 40°20'53" W, 302.01 ft. to a concrete monument;
    thence N 83°02'10" W, 262.03 feet to the POINT OF BEGINNING, containing 3.73 acres, more or less.
    """
}
