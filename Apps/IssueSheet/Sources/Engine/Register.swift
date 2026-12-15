import Foundation

/// One drawing in the register.
struct SheetRecord: Codable, Equatable, Sendable, Identifiable {
    var number: String
    var title: String
    var id: String { number }
}

/// What was sent for one sheet in one issue. The fingerprint is the SHA-256 of the issued file,
/// so a later issue can tell whether the content changed even when the revision did not.
struct IssueEntry: Codable, Equatable, Sendable {
    let number: String
    let revision: Revision
    let fingerprint: String
    let filename: String
    let byteCount: Int64
    /// The review finding the person accepted when issuing, recorded for the audit trail.
    let acknowledgedFinding: String?
}

/// One column of the issue sheet: a dated transmittal of a set of sheets.
struct Issue: Codable, Equatable, Sendable, Identifiable {
    let id: UUID
    let date: Date
    let purpose: String
    let recipients: String
    let entries: [IssueEntry]

    func entry(for number: String) -> IssueEntry? { entries.first { $0.number == number } }
}

/// The project's drawing register. Value type: every change returns a new register, which keeps
/// document undo exact and makes "what did the sheet say before" a simple comparison.
struct Register: Codable, Equatable, Sendable {
    static let currentFormat = 1

    var formatVersion = Register.currentFormat
    var project: String
    var sheets: [SheetRecord] = []
    var issues: [Issue] = []

    init(project: String) {
        self.project = project
    }

    func entry(sheet number: String, issue id: UUID) -> IssueEntry? {
        issues.first { $0.id == id }?.entry(for: number)
    }

    /// The most recent issued entry for a sheet, if it has ever been issued.
    func latestEntry(of number: String) -> IssueEntry? {
        for issue in issues.reversed() {
            if let entry = issue.entry(for: number) { return entry }
        }
        return nil
    }

    func latestRevision(of number: String) -> Revision? { latestEntry(of: number)?.revision }

    func renamingProject(_ name: String) -> Register {
        var copy = self
        copy.project = name
        return copy
    }

    func retitling(sheet number: String, to title: String) -> Register {
        var copy = self
        copy.sheets = sheets.map { $0.number == number ? SheetRecord(number: number, title: title) : $0 }
        return copy
    }
}

enum IssueError: Error, Equatable, LocalizedError {
    case empty
    case blocked(Int)
    case unacknowledged(Int)

    var errorDescription: String? {
        switch self {
        case .empty: "Add at least one drawing before issuing."
        case .blocked(let count): "\(count) \(count == 1 ? "drawing needs" : "drawings need") a sheet number, a revision or a fix before issuing."
        case .unacknowledged(let count): "\(count) \(count == 1 ? "finding needs" : "findings need") your review before issuing."
        }
    }
}

extension Register {
    /// Adds the draft as a new issue column. Throws rather than issuing anything unresolved.
    func issuing(_ draft: IssueDraft, date: Date, purpose: String, recipients: String) throws -> Register {
        guard !draft.rows.isEmpty else { throw IssueError.empty }
        guard draft.blockingCount == 0 else { throw IssueError.blocked(draft.blockingCount) }
        guard draft.unacknowledgedCount == 0 else { throw IssueError.unacknowledged(draft.unacknowledgedCount) }

        var copy = self
        var entries: [IssueEntry] = []
        for row in draft.rows {
            // Blocking checks above guarantee both values.
            guard let number = row.number, let revision = row.revision else { throw IssueError.blocked(1) }
            entries.append(IssueEntry(number: number, revision: revision, fingerprint: row.fingerprint,
                                      filename: row.filename, byteCount: row.byteCount,
                                      acknowledgedFinding: row.finding.severity == .review ? row.finding.summary : nil))
            if let index = copy.sheets.firstIndex(where: { $0.number == number }) {
                if copy.sheets[index].title.isEmpty, !row.title.isEmpty {
                    copy.sheets[index] = SheetRecord(number: number, title: row.title)
                }
            } else {
                copy.sheets.append(SheetRecord(number: number, title: row.title))
            }
        }
        copy.sheets.sort { $0.number.localizedStandardCompare($1.number) == .orderedAscending }
        copy.issues.append(Issue(id: UUID(), date: date, purpose: purpose.trimmingCharacters(in: .whitespacesAndNewlines),
                                 recipients: recipients.trimmingCharacters(in: .whitespacesAndNewlines), entries: entries))
        return copy
    }
}

/// Document encoding. Versioned, and strict about what it will open.
enum RegisterCoding {
    enum Failure: Error, Equatable, LocalizedError {
        case unreadable
        case newerFormat(Int)

        var errorDescription: String? {
            switch self {
            case .unreadable: "This file is not an Issue Sheet register, or it is damaged."
            case .newerFormat(let version): "This register was saved by a newer version of Issue Sheet (format \(version)). Update the app to open it."
            }
        }
    }

    private struct Header: Decodable { let formatVersion: Int }

    static func encode(_ register: Register) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(register)
    }

    /// Hard bounds on what a register file may contain; real projects are far below them.
    enum Limits {
        static let bytes = 16 * 1_048_576
        static let sheets = 10_000
        static let issues = 2_000
        static let entriesPerIssue = 10_000
        static let text = 2_000
    }

    static func decode(_ data: Data) throws -> Register {
        guard data.count <= Limits.bytes else { throw Failure.unreadable }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let register = try? decoder.decode(Register.self, from: data) else {
            // Explain a newer format rather than calling the file damaged.
            if let header = try? decoder.decode(Header.self, from: data), header.formatVersion > Register.currentFormat {
                throw Failure.newerFormat(header.formatVersion)
            }
            throw Failure.unreadable
        }
        guard register.formatVersion <= Register.currentFormat else { throw Failure.newerFormat(register.formatVersion) }
        guard isValid(register) else { throw Failure.unreadable }
        return register
    }

    /// Structural checks a hand-edited or hostile file must pass before any view or export sees it.
    static func isValid(_ register: Register) -> Bool {
        func short(_ text: String) -> Bool { text.count <= Limits.text }
        let numbers = register.sheets.map(\.number)
        let known = Set(numbers)
        guard register.formatVersion >= 1, short(register.project),
              register.sheets.count <= Limits.sheets, register.issues.count <= Limits.issues,
              known.count == numbers.count,
              register.sheets.allSatisfy({ !$0.number.isEmpty && short($0.number) && short($0.title) }),
              Set(register.issues.map(\.id)).count == register.issues.count else { return false }
        let hex = CharacterSet(charactersIn: "0123456789abcdef")
        for issue in register.issues {
            guard short(issue.purpose), short(issue.recipients), issue.entries.count <= Limits.entriesPerIssue,
                  Set(issue.entries.map(\.number)).count == issue.entries.count else { return false }
            for entry in issue.entries {
                guard known.contains(entry.number), entry.byteCount >= 0, short(entry.filename),
                      short(entry.acknowledgedFinding ?? ""),
                      entry.fingerprint.count == 64, entry.fingerprint.unicodeScalars.allSatisfy(hex.contains)
                else { return false }
            }
        }
        return true
    }
}

/// Free tier: the full job, every check and every export, on a limited number of issues per
/// register. Stated before work starts. Not enforced until a Pro purchase path exists.
enum IssueAllowance {
    static let freeIssuesPerRegister = 3

    static func remainingFreeIssues(in register: Register) -> Int {
        max(0, freeIssuesPerRegister - register.issues.count)
    }

    static func allowsAnotherIssue(in register: Register, isPro: Bool) -> Bool {
        isPro || remainingFreeIssues(in: register) > 0
    }
}
