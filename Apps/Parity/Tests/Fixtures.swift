import Foundation
@testable import Parity

/// Synthetic fixtures committed in Apps/Parity/Fixtures. Fictional text only.
enum Fixtures {
    static let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Fixtures", isDirectory: true)

    static func url(_ name: String) -> URL { folder.appendingPathComponent(name) }

    static func read(_ name: String) throws -> BilingualFile { try XLIFFReader().read(url(name)) }

    /// Builds an XLIFF 1.2 file from (source, target) pairs; `nil` target leaves the target element out.
    static func xliff12(_ pairs: [(String, String?)], source: String = "en", target: String = "de") -> Data {
        var units = ""
        for (index, pair) in pairs.enumerated() {
            let targetXML = pair.1.map { "<target>\($0)</target>" } ?? ""
            units += "<trans-unit id=\"\(index + 1)\"><source>\(pair.0)</source>\(targetXML)</trans-unit>\n"
        }
        return Data("""
        <?xml version="1.0" encoding="UTF-8"?>
        <xliff version="1.2" xmlns="urn:oasis:names:tc:xliff:document:1.2">
        <file original="x" source-language="\(source)" target-language="\(target)" datatype="plaintext"><body>
        \(units)</body></file></xliff>
        """.utf8)
    }

    static func segments(_ pairs: [(String, String?)]) throws -> [Segment] {
        try XLIFFReader().parse(xliff12(pairs), name: "t.xlf").segments
    }

    static func findings(_ pairs: [(String, String?)], glossary: Glossary? = nil) throws -> [Finding] {
        let file = try XLIFFReader().parse(xliff12(pairs), name: "t.xlf")
        return try ProofChecker.check([file], glossary: glossary).findings
    }
}
