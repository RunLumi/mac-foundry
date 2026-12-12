import Foundation

/// A file proposed for the next issue, as read from disk (or typed in by the person).
struct DraftInput: Equatable, Sendable {
    var filename: String
    var fingerprint: String
    var byteCount: Int64
    var number: String?
    var revision: Revision?
    var title: String
    /// The revision came from an ambiguous filename token and has not been confirmed.
    var revisionGuessed: Bool

    init(filename: String, fingerprint: String, byteCount: Int64, number: String?, revision: Revision?,
         title: String, revisionGuessed: Bool = false) {
        self.filename = filename
        self.fingerprint = fingerprint
        self.byteCount = byteCount
        self.number = number
        self.revision = revision
        self.title = title
        self.revisionGuessed = revisionGuessed
    }
}

enum Severity: Int, Comparable, Sendable {
    case ok, review, blocking
    static func < (lhs: Severity, rhs: Severity) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// What the stager found when it compared a file with everything issued before.
enum Finding: Equatable, Sendable {
    case new
    case revised(from: Revision)
    case reissued
    case changedWithoutRevision(Revision)
    case identicalButRevised(from: Revision)
    case schemeChanged(from: Revision)
    case revisionUnconfirmed(Revision)
    case revisionBackwards(from: Revision)
    case duplicateInSet
    case missingNumber
    case missingRevision

    var severity: Severity {
        switch self {
        case .new, .revised, .reissued: .ok
        case .changedWithoutRevision, .identicalButRevised, .schemeChanged, .revisionUnconfirmed: .review
        case .revisionBackwards, .duplicateInSet, .missingNumber, .missingRevision: .blocking
        }
    }

    /// One or two words for the issue sheet cell; the symbol and colour never stand alone.
    var shortLabel: String {
        switch self {
        case .new: "New"
        case .revised: "Revised"
        case .reissued: "Reissued"
        case .changedWithoutRevision: "Changed"
        case .identicalButRevised: "Same file"
        case .schemeChanged: "Scheme"
        case .revisionUnconfirmed: "Check rev"
        case .revisionBackwards: "Backwards"
        case .duplicateInSet: "Duplicate"
        case .missingNumber: "No number"
        case .missingRevision: "No revision"
        }
    }

    /// Plain-language statement, also written to the register when a review finding is accepted.
    var summary: String {
        switch self {
        case .new: "New sheet"
        case .revised(let from): "Revised from \(from)"
        case .reissued: "Reissued, unchanged"
        case .changedWithoutRevision(let revision): "Changed without a new revision (\(revision))"
        case .identicalButRevised(let from): "New revision but the file is identical to \(from)"
        case .schemeChanged(let from): "Revision scheme changed from \(from)"
        case .revisionUnconfirmed(let revision): "Revision \(revision) read from a title-like filename"
        case .revisionBackwards(let from): "Revision goes backwards from \(from)"
        case .duplicateInSet: "Sheet appears more than once in this set"
        case .missingNumber: "No sheet number in the filename"
        case .missingRevision: "No revision in the filename"
        }
    }
}

struct DraftRow: Identifiable, Equatable, Sendable {
    let id: UUID
    var input: DraftInput
    var finding: Finding
    var acknowledged: Bool

    var filename: String { input.filename }
    var fingerprint: String { input.fingerprint }
    var byteCount: Int64 { input.byteCount }
    var number: String? { input.number }
    var revision: Revision? { input.revision }
    var title: String { input.title }
}

/// The next issue column, before it is committed. All edits return a new, re-checked draft.
struct IssueDraft: Equatable, Sendable {
    var rows: [DraftRow]
    /// Sheets in the register that this issue does not include (information, not a problem).
    var notIncluded: [String]

    var blockingCount: Int { rows.filter { $0.finding.severity == .blocking }.count }
    var unacknowledgedCount: Int { rows.filter { $0.finding.severity == .review && !$0.acknowledged }.count }
    var canIssue: Bool { !rows.isEmpty && blockingCount == 0 && unacknowledgedCount == 0 }

    func acknowledging(_ id: UUID) -> IssueDraft {
        var copy = self
        copy.rows = rows.map { row in
            guard row.id == id, row.finding.severity == .review else { return row }
            var updated = row
            updated.acknowledged = true
            return updated
        }
        return copy
    }

    /// Corrects a row's sheet number or revision. The row is re-checked and any earlier
    /// acknowledgement is cleared, because it applied to different facts.
    func editing(_ id: UUID, number: String?, revision: Revision?, against register: Register) -> IssueDraft {
        let inputs = rows.map { row -> (UUID, DraftInput) in
            guard row.id == id else { return (row.id, row.input) }
            var input = row.input
            let trimmed = number?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            input.number = (trimmed?.isEmpty ?? true) ? nil : trimmed
            input.revision = revision
            input.revisionGuessed = false // typed or confirmed by the person
            return (row.id, input)
        }
        return IssueStager.classify(inputs, against: register, keepingAcknowledged: acceptedFindings(except: id))
    }

    func removing(_ id: UUID, against register: Register) -> IssueDraft {
        let inputs = rows.filter { $0.id != id }.map { ($0.id, $0.input) }
        return IssueStager.classify(inputs, against: register, keepingAcknowledged: acceptedFindings())
    }

    func adding(_ more: [DraftInput], against register: Register) -> IssueDraft {
        let inputs = rows.map { ($0.id, $0.input) } + more.map { (UUID(), $0) }
        return IssueStager.classify(inputs, against: register, keepingAcknowledged: acceptedFindings())
    }

    /// Re-checks every row against a changed register, keeping only acceptances whose finding stands.
    func rechecked(against register: Register) -> IssueDraft {
        IssueStager.classify(rows.map { ($0.id, $0.input) }, against: register, keepingAcknowledged: acceptedFindings())
    }

    /// The exact finding each accepted row was accepted for.
    func acceptedFindings(except excluded: UUID? = nil) -> [UUID: Finding] {
        Dictionary(uniqueKeysWithValues: rows.filter { $0.acknowledged && $0.id != excluded }.map { ($0.id, $0.finding) })
    }
}

enum IssueStager {
    static func stage(_ inputs: [DraftInput], against register: Register) -> IssueDraft {
        classify(inputs.map { (UUID(), $0) }, against: register, keepingAcknowledged: [:])
    }

    static func classify(_ inputs: [(UUID, DraftInput)], against register: Register,
                         keepingAcknowledged acknowledged: [UUID: Finding]) -> IssueDraft {
        var counts: [String: Int] = [:]
        for (_, input) in inputs { if let number = input.number { counts[number, default: 0] += 1 } }

        let rows = inputs.map { id, input -> DraftRow in
            let finding = finding(for: input, duplicate: (input.number.flatMap { counts[$0] } ?? 0) > 1, register: register)
            // An acknowledgement survives only while the very same review finding stands.
            let keep = acknowledged[id] == finding && finding.severity == .review
            return DraftRow(id: id, input: input, finding: finding, acknowledged: keep)
        }
        .sorted { lhs, rhs in
            let l = lhs.number ?? "~" + lhs.filename, r = rhs.number ?? "~" + rhs.filename
            return l.localizedStandardCompare(r) == .orderedAscending
        }
        let included = Set(inputs.compactMap { $0.1.number })
        let notIncluded = register.sheets.map(\.number).filter { !included.contains($0) }
        return IssueDraft(rows: rows, notIncluded: notIncluded)
    }

    private static func finding(for input: DraftInput, duplicate: Bool, register: Register) -> Finding {
        guard let number = input.number else { return .missingNumber }
        if duplicate { return .duplicateInSet }
        guard let revision = input.revision else { return .missingRevision }
        let base = comparison(number: number, revision: revision, fingerprint: input.fingerprint, register: register)
        // A guessed revision is only worth confirming when nothing more serious is wrong.
        return input.revisionGuessed && base.severity == .ok ? .revisionUnconfirmed(revision) : base
    }

    private static func comparison(number: String, revision: Revision, fingerprint: String, register: Register) -> Finding {
        guard let previous = register.latestEntry(of: number) else { return .new }
        let sameBytes = previous.fingerprint == fingerprint
        switch previous.revision.step(to: revision) {
        case .same: return sameBytes ? .reissued : .changedWithoutRevision(revision)
        case .advanced: return sameBytes ? .identicalButRevised(from: previous.revision) : .revised(from: previous.revision)
        case .backwards: return .revisionBackwards(from: previous.revision)
        case .schemeChanged: return .schemeChanged(from: previous.revision)
        }
    }
}
