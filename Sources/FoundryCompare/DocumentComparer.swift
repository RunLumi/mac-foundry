import Foundation

/// Compares two documents word by word, paragraph-aware.
///
/// 1. Paragraphs whose normalised text is identical and in the same order become anchors; they
///    cannot produce noise.
/// 2. A paragraph that appears exactly once among the unmatched paragraphs of each side, with
///    identical text and at least `minimumMoveWords` words, is reported as one move.
/// 3. Everything between anchors is compared as a single word/punctuation stream. Paragraph
///    breaks and whitespace are not compared, so reflowed PDF text does not create changes.
///
/// Not detected: a paragraph that was moved *and* edited (shown as a deletion plus an insertion),
/// moved sentences or phrases inside or across paragraphs (deletion plus insertion), changes in
/// paragraph breaks, and anything that is not text (formatting, tables as tables, images, tracked
/// changes or comments inside the files).
public struct DocumentComparer: Sendable {
    public static let minimumMoveWords = 3
    public let options: CompareOptions

    public init(options: CompareOptions = .init()) {
        self.options = options
    }

    public func compare(originalURL: URL, revisedURL: URL) throws -> CompareResult {
        let original = try DocumentExtractor.extract(from: originalURL, options: options)
        let revised = try DocumentExtractor.extract(from: revisedURL, options: options)
        return try compare(original, revised)
    }

    public func compare(_ original: ExtractedDocument, _ revised: ExtractedDocument) throws -> CompareResult {
        var tokens = Interner(), keys = Interner()
        let old = try DiffSide(original, tokens: &tokens, keys: &keys)
        let new = try DiffSide(revised, tokens: &tokens, keys: &keys)
        let anchors = try SequenceAligner.matches(old.keys, new.keys)
        let moves = Self.moves(old, new, anchors: anchors)
        var builder = RedlineBuilder(old: old, new: new, contextWords: options.contextWords)
        var oldPosition = 0, newPosition = 0
        for anchor in anchors + [Match(a: old.count, b: new.count)] {
            try Task.checkCancellation()
            let gap = try Self.gap(old, new, oldRange: oldPosition..<anchor.a, newRange: newPosition..<anchor.b, moves: moves)
            gap.forEach { builder.consume($0) }
            if anchor.a < old.count { builder.consume(.same(old: anchor.a, new: anchor.b)) }
            oldPosition = anchor.a + 1
            newPosition = anchor.b + 1
        }
        return builder.finish(original: old.info, revised: new.info)
    }

    /// Unmatched paragraphs with identical text that is unique among unmatched paragraphs on each side.
    static func moves(_ old: DiffSide, _ new: DiffSide, anchors: [Match]) -> [Int: Int] {
        let matchedOld = Set(anchors.map(\.a)), matchedNew = Set(anchors.map(\.b))
        let freeOld = (0..<old.count).filter { !matchedOld.contains($0) }
        let freeNew = (0..<new.count).filter { !matchedNew.contains($0) }
        var oldByKey: [Int: [Int]] = [:], newByKey: [Int: [Int]] = [:]
        freeOld.forEach { oldByKey[old.keys[$0], default: []].append($0) }
        freeNew.forEach { newByKey[new.keys[$0], default: []].append($0) }
        var moves: [Int: Int] = [:]
        for (key, olds) in oldByKey {
            guard olds.count == 1, let news = newByKey[key], news.count == 1,
                  old.wordCount(of: olds[0]) >= minimumMoveWords else { continue }
            moves[olds[0]] = news[0]
        }
        return moves
    }

    /// Operations for the paragraphs between two anchors, with move notes placed in reading order.
    static func gap(_ old: DiffSide, _ new: DiffSide, oldRange: Range<Int>, newRange: Range<Int>,
                    moves: [Int: Int]) throws -> [RedlineOp] {
        let movedNew = Set(moves.values)
        let a = oldRange.filter { moves[$0] == nil }.flatMap { old.paragraphs[$0] }
        let b = newRange.filter { !movedNew.contains($0) }.flatMap { new.paragraphs[$0] }
        let matches = try SequenceAligner.matches(a.map(\.id), b.map(\.id))
        var ops = coalesce(tokenOps(a, b, matches))
        let sources = oldRange.compactMap { o in moves[o].map { (key: o, op: RedlineOp.moveSource(old: o, new: $0)) } }
        ops = interleave(sources, into: ops, key: \.oldParagraph)
        let reverse = Dictionary(uniqueKeysWithValues: moves.map { ($1, $0) })
        let targets = newRange.compactMap { n in reverse[n].map { (key: n, op: RedlineOp.moveTarget(old: $0, new: n)) } }
        return interleave(targets, into: ops, key: \.newParagraph)
    }

    static func tokenOps(_ a: [DiffToken], _ b: [DiffToken], _ matches: [Match]) -> [RedlineOp] {
        var ops: [RedlineOp] = []
        var i = 0, j = 0
        for match in matches + [Match(a: a.count, b: b.count)] {
            while i < match.a { ops.append(.delete(a[i])); i += 1 }
            while j < match.b { ops.append(.insert(b[j])); j += 1 }
            if match.a < a.count {
                ops.append(.equal(a[match.a], b[match.b]))
                i += 1
                j += 1
            }
        }
        return ops
    }

    /// Inserts each marker before the first operation whose paragraph (by `key`) is after it.
    static func interleave(_ markers: [(key: Int, op: RedlineOp)], into ops: [RedlineOp],
                           key: KeyPath<RedlineOp, Int?>) -> [RedlineOp] {
        guard !markers.isEmpty else { return ops }
        var pending = markers[...]
        var result: [RedlineOp] = []
        for op in ops {
            if let position = op[keyPath: key] {
                while let first = pending.first, first.key < position {
                    result.append(first.op)
                    pending = pending.dropFirst()
                }
            }
            result.append(op)
        }
        return result + pending.map(\.op)
    }
}

/// Maps strings to dense integer IDs so alignment compares integers, not strings.
struct Interner {
    private var ids: [String: Int] = [:]

    mutating func id(_ text: String) -> Int {
        if let id = ids[text] { return id }
        let id = ids.count
        ids[text] = id
        return id
    }
}

struct DiffToken: Sendable {
    let id: Int
    let text: String
    let isWord: Bool
    let leadingSpace: Bool
    /// 0-based paragraph index in its own document.
    let paragraph: Int
}

/// One document prepared for comparison: per-paragraph tokens (whitespace dropped) and paragraph keys.
struct DiffSide {
    let document: ExtractedDocument
    let paragraphs: [[DiffToken]]
    let keys: [Int]

    var count: Int { paragraphs.count }

    init(_ document: ExtractedDocument, tokens: inout Interner, keys keyInterner: inout Interner) throws {
        var paragraphs: [[DiffToken]] = []
        paragraphs.reserveCapacity(document.paragraphs.count)
        for (index, paragraph) in document.paragraphs.enumerated() {
            if index % 64 == 0 { try Task.checkCancellation() }
            paragraphs.append(Self.tokens(paragraph.text, paragraph: index, interner: &tokens))
        }
        self.document = document
        self.paragraphs = paragraphs
        self.keys = document.paragraphs.map { keyInterner.id($0.text) }
    }

    static func tokens(_ text: String, paragraph: Int, interner: inout Interner) -> [DiffToken] {
        var result: [DiffToken] = []
        var space = false
        for token in Tokenizer.tokenize(text) {
            if token.kind == .whitespace { space = true; continue }
            result.append(DiffToken(id: interner.id(token.text), text: token.text, isWord: token.kind == .word,
                                    leadingSpace: space, paragraph: paragraph))
            space = false
        }
        return result
    }

    func wordCount(of paragraph: Int) -> Int {
        paragraphs[paragraph].filter(\.isWord).count
    }

    func location(_ paragraph: Int) -> DocumentLocation {
        DocumentLocation(paragraph: paragraph + 1, page: document.paragraphs[paragraph].page)
    }

    var info: DocumentInfo {
        DocumentInfo(name: document.name, format: document.format, sha256: document.sha256,
                     pageCount: document.pageCount, paragraphCount: count,
                     wordCount: paragraphs.reduce(0) { $0 + $1.filter(\.isWord).count })
    }
}
