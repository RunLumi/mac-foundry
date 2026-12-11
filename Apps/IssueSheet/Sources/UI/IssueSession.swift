import Foundation
import Observation

/// Per-window working state around a register: the next issue being prepared, scanning, the
/// selection and the last outcome. The register itself lives in the document.
@MainActor @Observable
final class IssueSession {
    enum Activity: Equatable {
        case idle
        case reading
        case issued(count: Int, issueID: UUID)
    }

    var draft: IssueDraft?
    var skipped: [SetScanner.Skipped] = []
    var activity: Activity = .idle
    var errorMessage: String?
    var selection: Set<String> = []
    var issueDate = Date()
    var purpose = ""
    var recipients = ""

    private var scanTask: Task<Void, Never>?
    /// Each scan gets a generation; results and state changes from a superseded scan are ignored.
    private var generation = 0
    /// Reads the document's current register, so results are checked against it when they arrive.
    var currentRegister: () -> Register = { Register(project: "") }

    var isReading: Bool { activity == .reading }

    /// Reads dropped or chosen files. Files are only read: never moved, renamed or modified.
    func addDrawings(_ urls: [URL]) {
        guard !urls.isEmpty, !isReading else { return }
        scanTask?.cancel()
        generation += 1
        let mine = generation
        if draft == nil { issueDate = Date() }
        activity = .reading
        errorMessage = nil
        scanTask = Task { [weak self] in
            let granted = urls.map { $0.startAccessingSecurityScopedResource() }
            defer { for (url, ok) in zip(urls, granted) where ok { url.stopAccessingSecurityScopedResource() } }
            let outcome: Swift.Result<SetScanner.Result, Error>
            do { outcome = .success(try await SetScanner().scan(urls)) } catch { outcome = .failure(error) }
            guard let self, self.generation == mine else { return }
            switch outcome {
            case .success(let result) where !Task.isCancelled: self.receive(result)
            case .failure(let error) where !(error is CancellationError):
                self.activity = .idle
                self.errorMessage = error.localizedDescription
            default: self.activity = .idle
            }
        }
    }

    func cancelReading() {
        scanTask?.cancel()
        scanTask = nil
        generation += 1
        activity = .idle
    }

    private func receive(_ result: SetScanner.Result) {
        let register = currentRegister()
        activity = .idle
        skipped += result.skipped
        guard !result.inputs.isEmpty else {
            if draft == nil {
                errorMessage = result.skipped.isEmpty
                    ? "No drawings were found."
                    : "None of those files are drawings Issue Sheet can list (PDF, DWG, DXF, IFC, RVT, PLN, VWX)."
            }
            return
        }
        draft = (draft ?? IssueDraft(rows: [], notIncluded: [])).adding(result.inputs, against: register)
        // Put the most serious finding in front of the person first.
        if let first = draft?.rows.filter({ $0.finding.severity != .ok }).max(by: { $0.finding.severity < $1.finding.severity }) {
            selection = [SheetLine.id(for: first)]
        }
    }

    func discardDraft() {
        cancelReading()
        draft = nil
        skipped = []
    }

    func acknowledge(_ row: DraftRow) {
        draft = draft?.acknowledging(row.id)
    }

    func edit(_ row: DraftRow, number: String, revisionText: String, against register: Register) {
        guard !isReading else { return }
        let revision = Revision.parse(revisionText)
        draft = draft?.editing(row.id, number: number, revision: revision, against: register)
        if let edited = draft?.rows.first(where: { $0.id == row.id }) { selection = [SheetLine.id(for: edited)] }
    }

    func remove(_ row: DraftRow, against register: Register) {
        draft = draft?.removing(row.id, against: register)
        if draft?.rows.isEmpty == true { draft = nil }
    }

    /// Re-checks the draft after the register changed underneath it (undo, another edit).
    func refresh(against register: Register) {
        draft = draft?.rechecked(against: register)
    }

    /// Returns the new register, or nil with an explanation if the draft cannot be issued.
    func issue(from register: Register) -> Register? {
        guard let draft, !isReading else { return nil }
        // Stored at local noon so the calendar day survives being opened in nearby time zones.
        let day = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: issueDate) ?? issueDate
        do {
            let next = try register.issuing(draft, date: day, purpose: purpose, recipients: recipients)
            if let issue = next.issues.last { activity = .issued(count: issue.entries.count, issueID: issue.id) }
            self.draft = nil
            skipped = []
            purpose = ""
            return next
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
}

/// One table row: a sheet in the register, a new sheet proposed by the draft, or a draft file
/// that has no sheet number yet.
struct SheetLine: Identifiable, Equatable {
    let id: String
    let number: String?
    let title: String
    let draftRow: DraftRow?

    /// Rows that cannot sit on a sheet's line (no number, or one of several files claiming the
    /// same number) get a line of their own so nothing in the draft is ever hidden.
    static func id(for row: DraftRow) -> String {
        guard let number = row.number, row.finding != .duplicateInSet else { return "file:\(row.id.uuidString)" }
        return number
    }

    static func lines(register: Register, draft: IssueDraft?) -> [SheetLine] {
        let rows = draft?.rows ?? []
        var byNumber: [String: DraftRow] = [:]
        for row in rows where id(for: row) == row.number { if let number = row.number { byNumber[number] = row } }
        var lines = register.sheets.map {
            SheetLine(id: $0.number, number: $0.number, title: $0.title, draftRow: byNumber[$0.number])
        }
        let known = Set(register.sheets.map(\.number))
        for row in rows {
            let lineID = id(for: row)
            if lineID == row.number {
                guard let number = row.number, !known.contains(number) else { continue }
                lines.append(SheetLine(id: number, number: number, title: row.title, draftRow: row))
            } else {
                lines.append(SheetLine(id: lineID, number: row.number, title: row.filename, draftRow: row))
            }
        }
        return lines.sorted { lhs, rhs in
            switch (lhs.number, rhs.number) {
            case let (l?, r?): l.localizedStandardCompare(r) == .orderedAscending
            case (_?, nil): true
            case (nil, _?): false
            case (nil, nil): lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            }
        }
    }
}
