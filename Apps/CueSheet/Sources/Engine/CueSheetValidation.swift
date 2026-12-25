import Foundation

/// A problem with one cue. Kinds are declared in the order they are reported for each cue.
struct CueIssue: Sendable, Hashable {
    enum Kind: Sendable, Hashable {
        case missingEnd
        case endBeforeStart
        case overlapsNext
        case missingTitle
        case duplicateNumber
        /// The cue's own credit override has composer shares that do not add up to 100%.
        case overrideComposerSharesNot100(total: Int)
        /// The cue's own credit override has publisher shares that do not add up to 100%.
        case overridePublisherSharesNot100(total: Int)
    }

    let cueID: UUID
    let kind: Kind
    var message: String
}

/// A problem with the sheet as a whole, such as missing or unbalanced credits.
struct SheetIssue: Sendable, Hashable {
    enum Kind: Sendable, Hashable {
        case noComposer
        case composerSharesNot100(total: Int)
        case publisherSharesNot100(total: Int)
        case partyMissingName
        case noCues
    }

    let kind: Kind
    var message: String
}

enum CueSheetValidator {
    /// Cue problems in cue order, then in `CueIssue.Kind` order.
    static func cueIssues(_ sheet: CueSheet) -> [CueIssue] {
        sheet.cues.indices.flatMap { cueIssues(at: $0, in: sheet.cues) }
    }

    static func sheetIssues(_ sheet: CueSheet) -> [SheetIssue] {
        var issues: [SheetIssue] = []
        issues += composerIssues(sheet)
        issues += publisherIssues(sheet)
        if sheet.parties.contains(where: { $0.name.trimmedText.isEmpty }) {
            issues.append(SheetIssue(kind: .partyMissingName, message: String(localized: "A composer or publisher has no name. Enter a name or remove that row.")))
        }
        if sheet.cues.isEmpty {
            issues.append(SheetIssue(kind: .noCues, message: String(localized: "Add at least one cue before exporting.")))
        }
        return issues
    }

    /// True when the sheet has no cue issues and no sheet issues.
    static func isReadyToExport(_ sheet: CueSheet) -> Bool {
        cueIssues(sheet).isEmpty && sheetIssues(sheet).isEmpty
    }

    // MARK: - Cue checks

    private static func cueIssues(at index: Int, in cues: [Cue]) -> [CueIssue] {
        let cue = cues[index]
        let label = displayLabel(for: cue, index: index)
        var issues: [CueIssue] = []
        if let end = cue.end {
            if end < cue.start {
                issues.append(issue(cue, .endBeforeStart, String(localized: "\(label) ends before it starts.")))
            }
            if index + 1 < cues.count, end > cues[index + 1].start {
                let next = displayLabel(for: cues[index + 1], index: index + 1)
                issues.append(issue(cue, .overlapsNext, String(localized: "\(label) overlaps \(next).")))
            }
        } else {
            issues.append(issue(cue, .missingEnd, String(localized: "\(label) has no out point. Set where it ends.")))
        }
        if cue.title.trimmedText.isEmpty {
            issues.append(issue(cue, .missingTitle, String(localized: "\(label) has no title. Add the title that appears on the cue sheet.")))
        }
        if isDuplicateNumber(cue, earlier: cues[..<index]) {
            issues.append(issue(cue, .duplicateNumber, String(localized: "Cue number \(cue.number.trimmedText) is used more than once.")))
        }
        if let override = cue.partiesOverride {
            issues += overrideShareIssues(cue, label: label, parties: override)
        }
        return issues
    }

    /// Checks a cue's own credits. Only overrides are checked here; sheet-level shares are checked once per sheet.
    private static func overrideShareIssues(_ cue: Cue, label: String, parties: [Party]) -> [CueIssue] {
        var issues: [CueIssue] = []
        let composers = parties.filter { $0.role == .composer }
        let composerTotal = composers.reduce(0) { $0 + $1.shareBasisPoints }
        if composerTotal != Party.fullShare {
            let percent = Party.formatPercent(composerTotal)
            issues.append(issue(cue, .overrideComposerSharesNot100(total: composerTotal),
                                String(localized: "\(label) composer shares add up to \(percent)%. They must add up to 100%.")))
        }
        let publishers = parties.filter { $0.role == .publisher }
        let publisherTotal = publishers.reduce(0) { $0 + $1.shareBasisPoints }
        if !publishers.isEmpty, publisherTotal != Party.fullShare {
            let percent = Party.formatPercent(publisherTotal)
            issues.append(issue(cue, .overridePublisherSharesNot100(total: publisherTotal),
                                String(localized: "\(label) publisher shares add up to \(percent)%. They must add up to 100%.")))
        }
        return issues
    }

    private static func issue(_ cue: Cue, _ kind: CueIssue.Kind, _ message: String) -> CueIssue {
        CueIssue(cueID: cue.id, kind: kind, message: message)
    }

    private static func displayLabel(for cue: Cue, index: Int) -> String {
        let number = cue.number.trimmedText
        if !number.isEmpty { return number }
        let title = cue.title.trimmedText
        if !title.isEmpty { return title }
        return String(localized: "Cue \(index + 1)")
    }

    private static func isDuplicateNumber(_ cue: Cue, earlier: ArraySlice<Cue>) -> Bool {
        let number = cue.number.trimmedText
        guard !number.isEmpty else { return false }
        return earlier.contains { $0.number.trimmedText == number }
    }

    // MARK: - Sheet checks

    private static func composerIssues(_ sheet: CueSheet) -> [SheetIssue] {
        let composers = sheet.composers
        guard !composers.isEmpty else {
            return [SheetIssue(kind: .noComposer, message: String(localized: "Add at least one composer. A cue sheet needs a composer."))]
        }
        let total = composers.reduce(0) { $0 + $1.shareBasisPoints }
        guard total != Party.fullShare else { return [] }
        let percent = Party.formatPercent(total)
        return [SheetIssue(
            kind: .composerSharesNot100(total: total),
            message: String(localized: "Composer shares add up to \(percent)%. They must add up to 100%.")
        )]
    }

    private static func publisherIssues(_ sheet: CueSheet) -> [SheetIssue] {
        let publishers = sheet.publishers
        guard !publishers.isEmpty else { return [] }
        let total = publishers.reduce(0) { $0 + $1.shareBasisPoints }
        guard total != Party.fullShare else { return [] }
        let percent = Party.formatPercent(total)
        return [SheetIssue(
            kind: .publisherSharesNot100(total: total),
            message: String(localized: "Publisher shares add up to \(percent)%. They must add up to 100%.")
        )]
    }
}
