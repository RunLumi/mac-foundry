import Foundation

/// One continuation-sheet row for one application.
struct LineResult: Equatable, Identifiable, Sendable {
    var line: Line
    /// Work billed by every earlier application.
    var previous: Cents
    /// Work billed by this application.
    var work: Cents
    /// Materials stored at the end of this period.
    var stored: Cents
    /// Previous + work + stored.
    var completed: Cents
    /// Scheduled value less completed.
    var balance: Cents
    var retainage: Cents
    /// Completed as a share of the scheduled value, in basis points; nil when nothing is scheduled.
    var percentBP: Int?

    var id: UUID { line.id }
    /// The scheduled value that counts toward the contract: change-order lines count only once approved.
    var countedScheduled: Cents { line.approved ? line.scheduledCents : 0 }
}

/// The application summary, in the order a pay application reads.
struct Summary: Equatable, Sendable {
    var originalContract: Cents
    var netChangeOrders: Cents
    var contractToDate: Cents
    var completedAndStored: Cents
    var retainage: Cents
    var earnedLessRetainage: Cents
    var previousCertificates: Cents
    var currentDue: Cents
    var balanceToFinish: Cents
}

struct Sheet: Equatable, Sendable {
    var applicationNumber: Int
    /// The retainage rate this application was billed at, in basis points.
    var retainageBP: Int
    var periodTo: String
    var lines: [LineResult]
    var summary: Summary
}

enum Calculator {
    /// Computes one application from the whole job. Everything earlier is carried forward from the
    /// entries of earlier applications, never typed again. One forward pass, linear in
    /// applications × (lines + entries): no recursion and no per-line scans.
    static func sheet(_ job: Job, applicationIndex: Int) -> Sheet {
        guard job.applications.indices.contains(applicationIndex) else {
            return Sheet(applicationNumber: 0, retainageBP: 0, periodTo: "", lines: [], summary: zero)
        }
        var cumulativeWork: [UUID: Cents] = [:]
        var results: [LineResult] = []
        var previousEarned: Cents = 0
        for index in 0...applicationIndex {
            let application = job.applications[index]
            var entries: [UUID: Entry] = [:]
            for entry in application.entries { entries[entry.lineID] = entry }
            let last = index == applicationIndex
            var earned: Cents = 0
            if last { results.reserveCapacity(job.lines.count) }
            for line in job.lines {
                let previous = cumulativeWork[line.id] ?? 0
                let entry = entries[line.id]
                let work = entry?.workCents ?? 0, stored = entry?.storedCents ?? 0
                let completed = previous + work + stored
                let retainage = Money.share(of: completed, bp: application.retainageBP)
                earned += completed - retainage
                if last {
                    results.append(LineResult(
                        line: line, previous: previous, work: work, stored: stored, completed: completed,
                        balance: line.scheduledCents - completed, retainage: retainage,
                        percentBP: Money.basisPoints(of: completed, in: line.scheduledCents)))
                }
                cumulativeWork[line.id] = previous + work
            }
            if !last { previousEarned = earned }
        }
        let application = job.applications[applicationIndex]
        let original = job.lines.filter { $0.changeOrder == nil }.reduce(Cents(0)) { $0 + $1.scheduledCents }
        let changes = job.lines.filter { $0.changeOrder != nil && $0.approved }.reduce(Cents(0)) { $0 + $1.scheduledCents }
        let completedTotal = results.reduce(Cents(0)) { $0 + $1.completed }
        let retainage = results.reduce(Cents(0)) { $0 + $1.retainage }
        let earnedNow = completedTotal - retainage
        let previousCertificates = applicationIndex == 0 ? 0 : previousEarned
        return Sheet(
            applicationNumber: application.number, retainageBP: application.retainageBP, periodTo: application.periodTo, lines: results,
            summary: Summary(
                originalContract: original, netChangeOrders: changes, contractToDate: original + changes,
                completedAndStored: completedTotal, retainage: retainage, earnedLessRetainage: earnedNow,
                previousCertificates: previousCertificates, currentDue: earnedNow - previousCertificates,
                balanceToFinish: original + changes - earnedNow))
    }

    static let zero = Summary(
        originalContract: 0, netChangeOrders: 0, contractToDate: 0, completedAndStored: 0, retainage: 0,
        earnedLessRetainage: 0, previousCertificates: 0, currentDue: 0, balanceToFinish: 0)

    /// Column totals for the continuation sheet.
    static func totals(_ sheet: Sheet) -> (scheduled: Cents, previous: Cents, work: Cents, stored: Cents, completed: Cents, balance: Cents, retainage: Cents) {
        sheet.lines.reduce((0, 0, 0, 0, 0, 0, 0)) { total, row in
            (total.0 + row.line.scheduledCents, total.1 + row.previous, total.2 + row.work, total.3 + row.stored,
             total.4 + row.completed, total.5 + row.balance, total.6 + row.retainage)
        }
    }
}

// MARK: Edits

extension Job {
    /// Sets this period's work on a line from a typed cell value. Returns nil when the application cannot change.
    /// A percent means percent complete to date, so work this period is what is left after earlier work and stored materials.
    func settingWork(_ value: CellValue, line lineID: UUID, applicationIndex: Int) -> Job? {
        guard isEditable(applicationIndex), let line = lines.first(where: { $0.id == lineID }) else { return nil }
        var copy = self
        let sheet = Calculator.sheet(self, applicationIndex: applicationIndex)
        guard let row = sheet.lines.first(where: { $0.id == lineID }) else { return nil }
        var entry = copy.applications[applicationIndex].entry(for: lineID)
        switch value {
        case .empty: entry.workCents = 0
        case .amount(let cents): entry.workCents = cents
        case .percentBP(let bp): entry.workCents = Money.share(of: line.scheduledCents, bp: bp) - row.previous - entry.storedCents
        }
        copy.applications[applicationIndex].set(entry)
        return copy
    }

    /// Sets the materials stored at period end on a line. Only amounts are meaningful here.
    func settingStored(_ cents: Cents, line lineID: UUID, applicationIndex: Int) -> Job? {
        guard isEditable(applicationIndex), lines.contains(where: { $0.id == lineID }) else { return nil }
        var copy = self
        var entry = copy.applications[applicationIndex].entry(for: lineID)
        entry.storedCents = cents
        copy.applications[applicationIndex].set(entry)
        return copy
    }
}
