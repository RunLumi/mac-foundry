import Foundation

enum RedlineOp {
    /// A whole paragraph identical in both versions.
    case same(old: Int, new: Int)
    case equal(DiffToken, DiffToken)
    case delete(DiffToken)
    case insert(DiffToken)
    case moveSource(old: Int, new: Int)
    case moveTarget(old: Int, new: Int)

    var oldParagraph: Int? {
        switch self {
        case .same(let old, _), .moveSource(let old, _): old
        case .equal(let token, _), .delete(let token): token.paragraph
        case .insert, .moveTarget: nil
        }
    }

    var newParagraph: Int? {
        switch self {
        case .same(_, let new), .moveTarget(_, let new): new
        case .equal(_, let token), .insert(let token): token.paragraph
        case .delete, .moveSource: nil
        }
    }
}

/// Turns the operation stream into redline paragraphs and numbered changes.
/// A redline paragraph follows its source paragraphs: it starts again whenever a token comes from a
/// different source paragraph than the one the current redline paragraph already represents.
struct RedlineBuilder {
    let old: DiffSide
    let new: DiffSide
    let contextWords: Int
    private var paragraphs: [RedlineParagraph] = []
    private var segments: [RedlineSegment] = []
    private var paragraphOld: Int?
    private var paragraphNew: Int?
    private var drafts: [ChangeDraft] = []
    private var open: ChangeDraft?
    private var recent: [DiffToken] = []
    private var awaitingContext: [Int] = []
    private var moveIDs: [Int: Int] = [:]
    private var spaceAfterMarker = false

    init(old: DiffSide, new: DiffSide, contextWords: Int) {
        self.old = old
        self.new = new
        self.contextWords = contextWords
    }

    mutating func consume(_ op: RedlineOp) {
        switch op {
        case .same(let o, let n):
            closeChange()
            startParagraph()
            paragraphOld = o
            paragraphNew = n
            append(.unchanged, new.document.paragraphs[n].text, space: false, change: nil)
            noteUnchanged(new.paragraphs[n])
        case .equal(let a, let b):
            closeChange()
            enter(old: a.paragraph, new: b.paragraph)
            append(.unchanged, b.text, space: b.leadingSpace, change: nil)
            noteUnchanged([b])
        case .delete(let token):
            enter(old: token.paragraph, new: nil)
            let id = openChange()
            open?.deleted.append(token)
            append(.deleted, token.text, space: token.leadingSpace, change: id)
        case .insert(let token):
            enter(old: nil, new: token.paragraph)
            let id = openChange()
            open?.inserted.append(token)
            append(.inserted, token.text, space: token.leadingSpace, change: id)
        case .moveSource(let o, let n):
            moveNote(old: o, new: n, text: "Moved to revised ¶\(n + 1)", body: nil)
        case .moveTarget(let o, let n):
            moveNote(old: o, new: n, text: "Moved from original ¶\(o + 1)", body: new.document.paragraphs[n].text)
        }
    }

    mutating func finish(original: DocumentInfo, revised: DocumentInfo) -> CompareResult {
        closeChange()
        startParagraph()
        let changes = drafts.map { $0.change(old: old, new: new) }
        return CompareResult(original: original, revised: revised, paragraphs: paragraphs,
                             changes: changes, summary: CompareSummary(changes))
    }

    // MARK: Paragraphs

    private mutating func startParagraph() {
        if !segments.isEmpty {
            paragraphs.append(RedlineParagraph(id: paragraphs.count, segments: segments))
        }
        segments = []
        paragraphOld = nil
        paragraphNew = nil
    }

    /// Stays in the current redline paragraph when each given source paragraph matches or is unclaimed.
    private mutating func enter(old o: Int?, new n: Int?) {
        let oldFits = o == nil || paragraphOld == nil || paragraphOld == o
        let newFits = n == nil || paragraphNew == nil || paragraphNew == n
        if !(oldFits && newFits) { startParagraph() }
        if let o { paragraphOld = o }
        if let n { paragraphNew = n }
    }

    private mutating func append(_ kind: SegmentKind, _ text: String, space: Bool, change: Int?) {
        let needsSpace = !segments.isEmpty && (space || spaceAfterMarker)
        spaceAfterMarker = kind == .marker || kind == .note
        if needsSpace {
            if let last = segments.last, last.kind == kind, last.changeID == change {
                segments[segments.count - 1].text += " "
            } else {
                appendRaw(.unchanged, " ", change: nil)
            }
        }
        appendRaw(kind, text, change: change)
    }

    private mutating func appendRaw(_ kind: SegmentKind, _ text: String, change: Int?) {
        if let last = segments.last, last.kind == kind, last.changeID == change, kind != .marker {
            segments[segments.count - 1].text += text
        } else {
            segments.append(RedlineSegment(kind: kind, text: text, changeID: change))
        }
    }

    // MARK: Changes

    private mutating func openChange() -> Int {
        if let open { return open.id }
        let id = drafts.count + 1
        open = ChangeDraft(id: id, paragraph: paragraphs.count, before: Self.join(recent))
        append(.marker, "[\(id)]", space: true, change: id)
        return id
    }

    private mutating func closeChange() {
        guard let draft = open else { return }
        drafts.append(draft)
        awaitingContext.append(drafts.count - 1)
        open = nil
    }

    private mutating func noteUnchanged(_ tokens: [DiffToken]) {
        guard contextWords > 0 else { return }
        recent = Array((recent + tokens.suffix(contextWords)).suffix(contextWords))
        for index in awaitingContext {
            drafts[index].after += tokens.prefix(max(0, contextWords - drafts[index].after.count))
        }
        awaitingContext.removeAll { drafts[$0].after.count >= contextWords }
    }

    private mutating func moveNote(old o: Int, new n: Int, text: String, body: String?) {
        closeChange()
        startParagraph()
        let id: Int
        if let existing = moveIDs[o] {
            id = existing
        } else {
            id = drafts.count + 1
            moveIDs[o] = id
            drafts.append(ChangeDraft(id: id, paragraph: paragraphs.count, before: "", move: (o, n)))
        }
        append(.marker, "[\(id)]", space: false, change: id)
        append(.note, text, space: true, change: id)
        if let body { append(.moved, body, space: true, change: id) }
        startParagraph()
        recent = []
    }

    static func join(_ tokens: [DiffToken]) -> String {
        tokens.enumerated().map { index, token in
            (index > 0 && token.leadingSpace ? " " : "") + token.text
        }.joined()
    }
}

struct ChangeDraft {
    let id: Int
    let paragraph: Int
    let before: String
    var move: (old: Int, new: Int)?
    var deleted: [DiffToken] = []
    var inserted: [DiffToken] = []
    var after: [DiffToken] = []

    init(id: Int, paragraph: Int, before: String, move: (Int, Int)? = nil) {
        self.id = id
        self.paragraph = paragraph
        self.before = before
        self.move = move
    }

    func change(old: DiffSide, new: DiffSide) -> Change {
        let kind: ChangeKind = move != nil ? .move : deleted.isEmpty ? .insertion : inserted.isEmpty ? .deletion : .replacement
        let original = move.map { old.location($0.old) } ?? deleted.first.map { old.location($0.paragraph) }
        let revised = move.map { new.location($0.new) } ?? inserted.first.map { new.location($0.paragraph) }
        return Change(id: id, kind: kind,
                      deletedText: RedlineBuilder.join(deleted), insertedText: RedlineBuilder.join(inserted),
                      movedText: move.map { new.document.paragraphs[$0.new].text } ?? "",
                      original: original, revised: revised,
                      contextBefore: before, contextAfter: RedlineBuilder.join(after),
                      wordsRemoved: deleted.filter(\.isWord).count, wordsAdded: inserted.filter(\.isWord).count,
                      redlineParagraph: paragraph)
    }
}
