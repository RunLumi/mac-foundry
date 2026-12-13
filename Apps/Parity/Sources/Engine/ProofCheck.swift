import Foundation

/// How much a finding matters before delivery.
enum Severity: Int, CaseIterable, Comparable, Sendable {
    /// Must be fixed or explicitly marked "Not an error" before delivery.
    case error = 0
    /// Probably wrong; a human should look.
    case check = 1
    /// Typography and spacing.
    case style = 2

    static func < (lhs: Severity, rhs: Severity) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .error: "Errors"
        case .check: "Check"
        case .style: "Style"
        }
    }
}

/// Every check Parity runs. All of them run on every file, free tier included.
enum CheckKind: String, CaseIterable, Sendable, Comparable {
    case untranslated, numbers, tags, links
    case glossary, inconsistentTarget, inconsistentSource, sameAsSource
    case endPunctuation, spacing

    static func < (lhs: CheckKind, rhs: CheckKind) -> Bool {
        allCases.firstIndex(of: lhs)! < allCases.firstIndex(of: rhs)!
    }

    var severity: Severity {
        switch self {
        case .untranslated, .numbers, .tags, .links: .error
        case .glossary, .inconsistentTarget, .inconsistentSource, .sameAsSource: .check
        case .endPunctuation, .spacing: .style
        }
    }

    var title: String {
        switch self {
        case .untranslated: "Untranslated"
        case .numbers: "Numbers"
        case .tags: "Tags"
        case .links: "Links and emails"
        case .glossary: "Terminology"
        case .inconsistentTarget: "Inconsistent target"
        case .inconsistentSource: "Inconsistent source"
        case .sameAsSource: "Target same as source"
        case .endPunctuation: "End punctuation"
        case .spacing: "Spaces"
        }
    }

    var symbol: String {
        switch self {
        case .untranslated: "text.badge.xmark"
        case .numbers: "number"
        case .tags: "chevron.left.forwardslash.chevron.right"
        case .links: "link"
        case .glossary: "character.book.closed"
        case .inconsistentTarget: "arrow.triangle.branch"
        case .inconsistentSource: "arrow.triangle.merge"
        case .sameAsSource: "equal"
        case .endPunctuation: "textformat"
        case .spacing: "space"
        }
    }
}

/// One problem in one segment.
struct Finding: Identifiable, Hashable, Sendable {
    /// Stable across re-checks of the same files, so "Not an error" marks survive a re-check.
    var id: String { "\(segment.id)|\(kind.rawValue)|\(detail)" }
    var kind: CheckKind
    var segment: Segment
    /// What is wrong, in one sentence.
    var detail: String
    /// Exact strings to highlight in the source and target.
    var sourceMarks: [String] = []
    var targetMarks: [String] = []

    var severity: Severity { kind.severity }
}

/// The result of checking a set of files.
struct ProofResult: Sendable {
    var files: [BilingualFile]
    var glossary: Glossary?
    var findings: [Finding]

    var segmentCount: Int { files.reduce(0) { $0 + $1.segments.count } }
}

/// Runs every check. Pure and deterministic: the same files and glossary always give the same findings.
enum ProofChecker {
    static func check(_ files: [BilingualFile], glossary: Glossary? = nil,
                      isCancelled: () -> Bool = { Task.isCancelled }) throws -> ProofResult {
        var findings: [Finding] = []
        var count = 0
        for file in files {
            for segment in file.segments {
                count += 1
                if count % 500 == 0, isCancelled() { throw CancellationError() }
                findings += checkSegment(segment, glossary: glossary)
            }
        }
        if isCancelled() { throw CancellationError() }
        findings += consistency(files.flatMap(\.segments))
        let fileOrder = Dictionary(files.enumerated().map { ($1.name, $0) }, uniquingKeysWith: { first, _ in first })
        findings.sort { a, b in
            if a.segment.fileName != b.segment.fileName {
                return fileOrder[a.segment.fileName, default: 0] < fileOrder[b.segment.fileName, default: 0]
            }
            if a.segment.index != b.segment.index { return a.segment.index < b.segment.index }
            return a.kind < b.kind
        }
        return ProofResult(files: files, glossary: glossary, findings: findings)
    }

    static func checkSegment(_ segment: Segment, glossary: Glossary?) -> [Finding] {
        let source = segment.source.plain
        guard !segment.source.isBlank else { return [] }
        guard let targetText = segment.target, !targetText.isBlank else {
            let detail = segment.target == nil ? "No translation." : "The translation is empty."
            return [Finding(kind: .untranslated, segment: segment, detail: detail)]
        }
        let target = targetText.plain
        var out: [Finding] = []

        // Numbers: every number in the source, in any notation, must appear in the target, and vice versa.
        let sourceNumbers = TextTokens.numbers(in: source), targetNumbers = TextTokens.numbers(in: target)
        let lost = TextTokens.missing(sourceNumbers.map(\.digits), from: targetNumbers.map(\.digits))
        let added = TextTokens.missing(targetNumbers.map(\.digits), from: sourceNumbers.map(\.digits))
        if !lost.isEmpty || !added.isEmpty {
            let lostWritten = written(lost, in: sourceNumbers), addedWritten = written(added, in: targetNumbers)
            var parts: [String] = []
            if !lostWritten.isEmpty { parts.append("\(list(lostWritten)) \(lostWritten.count == 1 ? "is" : "are") in the source but not the target") }
            if !addedWritten.isEmpty { parts.append("\(list(addedWritten)) \(addedWritten.count == 1 ? "is" : "are") only in the target") }
            out.append(Finding(kind: .numbers, segment: segment, detail: sentence(parts),
                               sourceMarks: lostWritten, targetMarks: addedWritten))
        }

        // Tags: same tags (kind and id), in any order.
        let lostTags = TextTokens.missing(segment.source.tags, from: targetText.tags)
        let addedTags = TextTokens.missing(targetText.tags, from: segment.source.tags)
        if !lostTags.isEmpty || !addedTags.isEmpty {
            var parts: [String] = []
            if !lostTags.isEmpty { parts.append("Tag \(list(lostTags.map(\.description))) is missing from the target") }
            if !addedTags.isEmpty { parts.append("tag \(list(addedTags.map(\.description))) is only in the target") }
            out.append(Finding(kind: .tags, segment: segment, detail: sentence(parts),
                               sourceMarks: lostTags.map(\.description), targetMarks: addedTags.map(\.description)))
        }

        // Links and email addresses must be copied exactly.
        let lostLinks = TextTokens.missing(TextTokens.links(in: source), from: TextTokens.links(in: target))
        if !lostLinks.isEmpty {
            out.append(Finding(kind: .links, segment: segment,
                               detail: "\(list(lostLinks)) is not in the target exactly as written.", sourceMarks: lostLinks))
        }

        if let glossary {
            for entry in glossary.violations(source: source, target: target) {
                out.append(Finding(kind: .glossary, segment: segment,
                                   detail: "“\(entry.source)” should be translated as “\(entry.target)”.",
                                   sourceMarks: [entry.source]))
            }
        }

        if TextTokens.normalized(source) == TextTokens.normalized(target), TextTokens.hasLetters(source) {
            out.append(Finding(kind: .sameAsSource, segment: segment,
                               detail: "The target is the same as the source. Fine for names; otherwise untranslated."))
        }

        let sourceEnding = TextTokens.ending(of: source), targetEnding = TextTokens.ending(of: target)
        if sourceEnding != targetEnding {
            out.append(Finding(kind: .endPunctuation, segment: segment,
                               detail: "The source ends with \(describe(sourceEnding)), the target with \(describe(targetEnding))."))
        }

        out += spacing(segment, source: source, target: target)
        return out
    }

    private static func spacing(_ segment: Segment, source: String, target: String) -> [Finding] {
        var parts: [String] = []
        if source.first?.isWhitespace != target.first?.isWhitespace { parts.append("leading space differs") }
        if source.last?.isWhitespace != target.last?.isWhitespace { parts.append("trailing space differs") }
        let doubled = target.contains("  ") && !source.contains("  ")
        if doubled { parts.append("the target has a double space") }
        guard !parts.isEmpty else { return [] }
        return [Finding(kind: .spacing, segment: segment, detail: sentence(parts), targetMarks: doubled ? ["  "] : [])]
    }

    /// Same source translated differently, and different sources translated the same, across all files.
    /// Linear in the number of segments: every key and value is normalised once.
    static func consistency(_ segments: [Segment]) -> [Finding] {
        let translated = segments.compactMap { segment -> (Segment, source: String, target: String)? in
            guard let target = segment.target, !target.isBlank else { return nil }
            return (segment, TextTokens.normalized(segment.source.display), TextTokens.normalized(target.display))
        }
        return groups(translated.map { ($0.0, $0.source, $0.target) }, kind: .inconsistentTarget)
            + groups(translated.map { ($0.0, $0.target, $0.source) }, kind: .inconsistentSource)
    }

    private static func groups(_ items: [(segment: Segment, key: String, value: String)], kind: CheckKind) -> [Finding] {
        var byKey: [String: [(segment: Segment, key: String, value: String)]] = [:]
        var keyOrder: [String] = []
        for item in items where TextTokens.hasLetters(item.key) {
            if byKey[item.key] == nil { keyOrder.append(item.key) }
            byKey[item.key, default: []].append(item)
        }
        var out: [Finding] = []
        let what = kind == .inconsistentTarget ? "Same source, translated differently in" : "Same translation, different source in"
        for key in keyOrder {
            let group = byKey[key]!
            var byValue: [String: [Segment]] = [:]
            for item in group { byValue[item.value, default: []].append(item.segment) }
            guard byValue.count > 1 else { continue }
            // For each variant, name up to three segments that use a different one.
            let variants = byValue.keys.sorted()
            for item in group {
                var shown: [Segment] = []
                for variant in variants where variant != item.value {
                    for other in byValue[variant]! where shown.count < 3 { shown.append(other) }
                    if shown.count == 3 { break }
                }
                let othersCount = group.count - byValue[item.value]!.count
                let names = shown.map { $0.fileName == item.segment.fileName ? "segment \($0.label)" : "\($0.fileName) \($0.label)" }
                let more = othersCount > 3 ? " and \(othersCount - 3) more" : ""
                out.append(Finding(kind: kind, segment: item.segment, detail: "\(what) \(names.joined(separator: ", "))\(more)."))
            }
        }
        return out
    }

    // MARK: Wording

    private static func written(_ digits: [String], in tokens: [NumberToken]) -> [String] {
        var pool = tokens
        return digits.compactMap { digit in
            guard let index = pool.firstIndex(where: { $0.digits == digit }) else { return nil }
            return pool.remove(at: index).written
        }
    }

    static func list(_ items: [String]) -> String {
        switch items.count {
        case 0: ""
        case 1: items[0]
        default: items.dropLast().joined(separator: ", ") + " and " + items.last!
        }
    }

    private static func sentence(_ parts: [String]) -> String {
        let joined = parts.joined(separator: "; ")
        return joined.prefix(1).uppercased() + joined.dropFirst() + "."
    }

    private static func describe(_ ending: TextTokens.Ending) -> String {
        switch ending {
        case .stop: "a full stop"
        case .question: "a question mark"
        case .exclamation: "an exclamation mark"
        case .colon: "a colon"
        case .ellipsis: "an ellipsis"
        case .none: "no punctuation"
        }
    }
}
