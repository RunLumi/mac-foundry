import Foundation

/// Why a bilingual file could not be read. Every case names the file and says what to do next.
enum XLIFFReadError: LocalizedError, Equatable {
    case unreadable(String)
    case tooLarge(String, limitMB: Int)
    case notXLIFF(String)
    case unsupportedVersion(String, String)
    case malformed(String, line: Int, reason: String)
    case tooManySegments(String, limit: Int)
    case noSegments(String)
    case cancelled

    var errorDescription: String? {
        switch self {
        case .unreadable(let name): "“\(name)” could not be opened."
        case .tooLarge(let name, let limit): "“\(name)” is larger than \(limit) MB."
        case .notXLIFF(let name): "“\(name)” is not an XLIFF file."
        case .unsupportedVersion(let name, let version): "“\(name)” uses XLIFF \(version), which Parity does not read."
        case .malformed(let name, let line, _): "“\(name)” is damaged near line \(line)."
        case .tooManySegments(let name, let limit): "“\(name)” has more than \(limit.formatted()) segments."
        case .noSegments(let name): "“\(name)” has no segments to check."
        case .cancelled: "Reading was cancelled."
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .unreadable: "Check that the file still exists and that you can open it in Finder."
        case .tooLarge, .tooManySegments: "Split the project into smaller files in your CAT tool and check them separately."
        case .notXLIFF: "Export a bilingual XLIFF (.xlf, .xliff, .sdlxliff, .mqxliff) from your CAT tool."
        case .unsupportedVersion: "Export as XLIFF 1.2 or 2.x."
        case .malformed: "Its XML is incomplete or broken. Export the file again from your CAT tool."
        case .noSegments: "The file may contain only locked or non-translatable units."
        case .cancelled: nil
        }
    }
}

/// Reads XLIFF 1.2 (including CAT-tool flavours such as .sdlxliff and .mqxliff, with `seg-source`
/// segmentation) and XLIFF 2.x. Streaming, read-only, bounded, cancellable; no network or external entities.
struct XLIFFReader: Sendable {
    var maxBytes = 64 * 1024 * 1024
    var maxSegments = 200_000
    var maxCharacters = 40_000_000
    var maxElements = 5_000_000
    static let maxAttributeLength = 256

    func read(_ url: URL, isCancelled: @escaping @Sendable () -> Bool = { Task.isCancelled }) throws -> BilingualFile {
        let name = url.lastPathComponent
        let data = try BoundedFile.read(url, limit: maxBytes,
                                        unreadable: XLIFFReadError.unreadable(name),
                                        tooLarge: XLIFFReadError.tooLarge(name, limitMB: maxBytes / 1_048_576))
        return try parse(data, name: name, isCancelled: isCancelled)
    }

    func parse(_ data: Data, name: String, isCancelled: @escaping @Sendable () -> Bool = { Task.isCancelled }) throws -> BilingualFile {
        if data.count > maxBytes { throw XLIFFReadError.tooLarge(name, limitMB: maxBytes / 1_048_576) }
        // XLIFF never declares entities. Refusing them up front rules out entity-expansion attacks
        // whatever the XML library's own limits are.
        if data.range(of: Data("<!ENTITY".utf8)) != nil {
            throw XLIFFReadError.malformed(name, line: 1, reason: "entity declarations are not allowed")
        }
        let state = XLIFFParseState(name: name, limits: self, isCancelled: isCancelled)
        let parser = XMLParser(data: data)
        parser.shouldProcessNamespaces = true
        parser.shouldResolveExternalEntities = false
        parser.delegate = state
        let ok = parser.parse()
        if let error = state.error { throw error }
        guard ok else {
            guard state.sawRoot else { throw XLIFFReadError.notXLIFF(name) }
            let reason = parser.parserError.map { ($0 as NSError).localizedDescription } ?? "unknown error"
            throw XLIFFReadError.malformed(name, line: max(parser.lineNumber, 1), reason: reason)
        }
        guard state.sawRoot else { throw XLIFFReadError.notXLIFF(name) }
        guard !state.segments.isEmpty else { throw XLIFFReadError.noSegments(name) }
        return BilingualFile(name: name, version: state.version, sourceLanguage: state.sourceLanguage,
                             targetLanguage: state.targetLanguage, segments: state.segments,
                             skippedUnits: state.skippedUnits)
    }
}

/// XMLParser delegate. Lives only for one synchronous `parse` call.
private final class XLIFFParseState: NSObject, XMLParserDelegate {
    enum Capture { case source, segSource, target }

    let name: String
    let limits: XLIFFReader
    let isCancelled: () -> Bool

    var error: XLIFFReadError?
    var sawRoot = false
    var version = ""
    var sourceLanguage = ""
    var targetLanguage = ""
    var segments: [Segment] = []
    var skippedUnits = 0

    private var elementCount = 0
    private var characterCount = 0
    private var isV2 = false

    // Unit and segment context.
    private var unitID: String?
    private var unitTranslatable = true
    private var segmentID = ""
    private var capture: Capture?
    private var codeDepth = 0
    private var activeMid: String?
    private var main: [Capture: [Piece]] = [:]
    private var buckets: [Capture: [String: [Piece]]] = [:]
    private var midOrder: [String] = []
    private var midSeen: Set<String> = []
    private var targetSeen = false

    init(name: String, limits: XLIFFReader, isCancelled: @escaping () -> Bool) {
        self.name = name
        self.limits = limits
        self.isCancelled = isCancelled
    }

    private func fail(_ parser: XMLParser, _ failure: XLIFFReadError) {
        if error == nil { error = failure }
        parser.abortParsing()
    }

    private func isXLIFFNamespace(_ uri: String?) -> Bool {
        guard let uri, !uri.isEmpty else { return true }
        return uri.hasPrefix("urn:oasis:names:tc:xliff:document")
    }

    private func append(_ piece: Piece) {
        guard let capture else { return }
        if let mid = activeMid {
            buckets[capture, default: [:]][mid, default: []].append(piece)
        } else {
            main[capture, default: []].append(piece)
        }
    }

    private func resetSegment() {
        main = [:]
        buckets = [:]
        midOrder = []
        midSeen = []
        targetSeen = false
        activeMid = nil
        annotationMarks = 0
        codeDepth = 0
        capture = nil
    }

    // MARK: Elements

    /// XLIFF structural elements open outside segment content, innermost last, with whether each is
    /// locked (`translate="no"` on it or an ancestor: file, group or unit).
    private var structure: [(name: String, locked: Bool)] = []
    /// Annotation `mrk` elements (comments, terms, revisions) open inside segment content. They wrap
    /// text and are not tags, so a comment in the source alone is not a tag error.
    private var annotationMarks = 0

    func parser(_ parser: XMLParser, didStartElement element: String, namespaceURI: String?,
                qualifiedName: String?, attributes: [String: String] = [:]) {
        elementCount += 1
        if elementCount % 256 == 0, isCancelled() { return fail(parser, .cancelled) }
        if elementCount > limits.maxElements {
            return fail(parser, .tooLarge(name, limitMB: limits.maxBytes / 1_048_576))
        }
        if attributes.values.contains(where: { $0.utf16.count > XLIFFReader.maxAttributeLength }) {
            return fail(parser, .malformed(name, line: parser.lineNumber, reason: "an attribute is too long"))
        }
        if !sawRoot {
            guard element == "xliff", isXLIFFNamespace(namespaceURI) else { return fail(parser, .notXLIFF(name)) }
            sawRoot = true
            version = attributes["version"] ?? (namespaceURI?.hasSuffix(":2.0") == true ? "2.0" : "1.2")
            guard version.hasPrefix("1.") || version.hasPrefix("2.") else {
                return fail(parser, .unsupportedVersion(name, version))
            }
            isV2 = version.hasPrefix("2.")
            sourceLanguage = attributes["srcLang"] ?? ""
            targetLanguage = attributes["trgLang"] ?? ""
            return
        }

        if capture != nil {
            startInline(element, namespaceURI: namespaceURI, attributes: attributes)
            return
        }
        guard isXLIFFNamespace(namespaceURI) else { return }
        let parent = structure.last?.name
        let locked = (structure.last?.locked ?? false) || attributes["translate"] == "no"
        structure.append((element, locked))
        switch element {
        case "file":
            if sourceLanguage.isEmpty { sourceLanguage = attributes["source-language"] ?? "" }
            if targetLanguage.isEmpty { targetLanguage = attributes["target-language"] ?? "" }
        case "trans-unit" where !isV2, "unit" where isV2:
            unitID = attributes["id"] ?? ""
            unitTranslatable = !locked
            if !unitTranslatable { skippedUnits += 1 }
            resetSegment()
        case "segment" where isV2 && unitID != nil:
            segmentID = attributes["id"] ?? ""
            resetSegment()
        // Only the unit's own source and target: not those inside <alt-trans> (TM and MT matches).
        case "source" where unitID != nil && (parent == "trans-unit" || parent == "segment"):
            capture = .source
        case "seg-source" where unitID != nil && !isV2 && parent == "trans-unit":
            capture = .segSource
        case "target" where unitID != nil && (parent == "trans-unit" || parent == "segment"):
            capture = .target
            targetSeen = true
        default:
            break
        }
    }

    private func startInline(_ element: String, namespaceURI: String?, attributes: [String: String]) {
        if codeDepth > 0 { codeDepth += 1; return }
        guard isXLIFFNamespace(namespaceURI) else { codeDepth = 1; return }
        let id = attributes["id"] ?? attributes["startRef"] ?? attributes["rid"] ?? ""
        if !isV2, element == "mrk", attributes["mtype"] == "seg", capture != .source, activeMid == nil {
            let mid = attributes["mid"] ?? ""
            activeMid = mid
            if capture == .segSource, midSeen.insert(mid).inserted { midOrder.append(mid) }
            if buckets[capture!]?[mid] == nil { buckets[capture!, default: [:]][mid] = [] }
            return
        }
        switch element {
        case "mrk":
            annotationMarks += 1
        case "g", "pc":
            append(.tag(InlineTag(kind: element, id: id)))
        case "sm", "em":
            // XLIFF 2 annotation markers: not tags.
            codeDepth = 1
        case "x", "bx", "ex", "sc", "ec":
            append(.tag(InlineTag(kind: element, id: id)))
            codeDepth = 1
        case "bpt", "ept", "ph", "it":
            // Native code (for example `&lt;br/&gt;`), not translatable text.
            append(.tag(InlineTag(kind: element, id: id)))
            codeDepth = 1
        default:
            codeDepth = 1
        }
    }

    func parser(_ parser: XMLParser, didEndElement element: String, namespaceURI: String?, qualifiedName: String?) {
        if capture != nil {
            if codeDepth > 0 { codeDepth -= 1; return }
            guard isXLIFFNamespace(namespaceURI) else { return }
            if element == "mrk" {
                if annotationMarks > 0 { annotationMarks -= 1 } else { activeMid = nil }
                return
            }
            switch element {
            case "source" where capture == .source, "seg-source" where capture == .segSource,
                 "target" where capture == .target:
                capture = nil
                annotationMarks = 0
                structure.removeLast()
            default:
                break
            }
            return
        }
        guard isXLIFFNamespace(namespaceURI), !structure.isEmpty else { return }
        structure.removeLast()
        switch element {
        case "segment" where isV2 && unitID != nil:
            emit(segmentID: segmentID, source: main[.source] ?? [], target: targetSeen ? (main[.target] ?? []) : nil, parser)
            resetSegment()
        case "trans-unit" where !isV2:
            emitTransUnit(parser)
            unitID = nil
            resetSegment()
        case "unit" where isV2:
            unitID = nil
        default:
            break
        }
    }

    private func emitTransUnit(_ parser: XMLParser) {
        let unsegmentedTarget = (buckets[.target] ?? [:]).isEmpty && !SegmentText(main[.target] ?? []).isBlank
        if midOrder.isEmpty || unsegmentedTarget {
            // No segmentation, or a target written without segment marks (OmegaT, hand edits):
            // compare the unit as one segment rather than report every part as untranslated.
            emit(segmentID: "", source: main[.source] ?? [], target: targetSeen ? (main[.target] ?? []) : nil, parser)
        } else {
            for mid in midOrder {
                let target = targetSeen ? buckets[.target]?[mid] : nil
                emit(segmentID: mid, source: buckets[.segSource]?[mid] ?? [], target: target, parser)
            }
        }
    }

    private func emit(segmentID: String, source: [Piece], target: [Piece]?, _ parser: XMLParser) {
        guard unitTranslatable, let unitID, error == nil else { return }
        guard segments.count < limits.maxSegments else {
            return fail(parser, .tooManySegments(name, limit: limits.maxSegments))
        }
        segments.append(Segment(fileName: name, unitID: unitID, segmentID: segmentID, index: segments.count + 1,
                                source: SegmentText(source), target: target.map(SegmentText.init)))
    }

    // MARK: Text

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        // Every character counts toward the cap, captured or not.
        characterCount += string.utf16.count
        if characterCount > limits.maxCharacters {
            return fail(parser, .tooLarge(name, limitMB: limits.maxBytes / 1_048_576))
        }
        guard capture != nil, codeDepth == 0 else { return }
        append(.text(string))
    }

    func parser(_ parser: XMLParser, foundCDATA block: Data) {
        guard let text = String(data: block, encoding: .utf8) else { return }
        self.parser(parser, foundCharacters: text)
    }

    func parser(_ parser: XMLParser, resolveExternalEntityName name: String, systemID: String?) -> Data? { nil }
}
