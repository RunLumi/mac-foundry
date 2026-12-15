import Foundation

enum Severity: Int, Comparable, Sendable {
    /// Wrong or impossible: the application cannot be exported until it is fixed.
    case error = 0
    /// Possible, but worth a look before it is sent.
    case check = 1

    static func < (lhs: Severity, rhs: Severity) -> Bool { lhs.rawValue < rhs.rawValue }
}

struct Finding: Equatable, Identifiable, Sendable {
    var id: String
    var severity: Severity
    var lineID: UUID?
    var title: String
    var detail: String
}

struct Verdict: Equatable, Sendable {
    enum Level: Sendable { case blocked, review, clean }
    var level: Level
    var errors: Int
    var checks: Int

    init(_ findings: [Finding]) {
        errors = findings.filter { $0.severity == .error }.count
        checks = findings.count - errors
        level = errors > 0 ? .blocked : (checks > 0 ? .review : .clean)
    }

    var headline: String {
        switch level {
        case .blocked: "\(errors) \(errors == 1 ? "problem" : "problems") to fix before this can be sent"
        case .review: "\(checks) \(checks == 1 ? "thing" : "things") to look at; the arithmetic is sound"
        case .clean: "No problems found by Draw's checks"
        }
    }
}

enum Checks {
    /// Every check on one application, errors first, then by line order.
    static func run(_ job: Job, applicationIndex: Int) -> [Finding] {
        guard job.applications.indices.contains(applicationIndex) else { return [] }
        let sheet = Calculator.sheet(job, applicationIndex: applicationIndex)
        var findings: [Finding] = []

        if job.lines.isEmpty {
            findings.append(Finding(
                id: "no-lines", severity: .error, lineID: nil, title: "No schedule of values",
                detail: "Import the schedule of values or add its lines before billing."))
        }
        let rate = job.applications[applicationIndex].retainageBP
        if rate < 0 || rate > 10_000 {
            findings.append(Finding(
                id: "retainage-range", severity: .error, lineID: nil, title: "Retainage is outside 0–100%",
                detail: "The retainage rate is \(Money.percentText(rate)). Set it in Job Details."))
        }
        if job.contractSumCents == 0 {
            if !job.lines.isEmpty {
                findings.append(Finding(
                    id: "contract-sum-missing", severity: .check, lineID: nil, title: "Contract sum not entered",
                    detail: "Enter the subcontract sum in Job Details so Draw can compare it with the schedule of values."))
            }
        } else if job.contractSumCents != sheet.summary.originalContract {
            let difference = sheet.summary.originalContract - job.contractSumCents
            findings.append(Finding(
                id: "contract-sum-mismatch", severity: .error, lineID: nil, title: "Schedule of values does not add up to the contract",
                detail: "Original lines total \(Money.format(sheet.summary.originalContract)); the contract sum is \(Money.format(job.contractSumCents)) (\(difference > 0 ? "over" : "under") by \(Money.format(abs(difference))))."))
        }

        var seen: [String: Int] = [:]
        for row in sheet.lines {
            let line = row.line
            let name = lineName(line)
            let number = line.number.trimmingCharacters(in: .whitespaces)
            if !number.isEmpty { seen[number, default: 0] += 1 }
            if line.title.trimmingCharacters(in: .whitespaces).isEmpty {
                findings.append(Finding(
                    id: "no-title-\(line.id)", severity: .check, lineID: line.id, title: "\(name) has no description",
                    detail: "Give the line a description so the owner can match it to the contract."))
            }
            if line.scheduledCents < 0 {
                findings.append(Finding(
                    id: "negative-scheduled-\(line.id)", severity: .check, lineID: line.id, title: "\(name) has a negative scheduled value",
                    detail: "A deductive change order is possible; confirm \(Money.format(line.scheduledCents)) is intended."))
            }
            if !line.approved && (row.previous != 0 || row.work != 0 || row.stored != 0) {
                findings.append(Finding(
                    id: "unapproved-\(line.id)", severity: .error, lineID: line.id,
                    title: "\(name) is billed before \(line.changeOrder ?? "its change order") is approved",
                    detail: "Billed to date is \(Money.format(row.completed)). Mark the change order approved, or remove the billing."))
            }
            if row.completed > line.scheduledCents && line.scheduledCents >= 0 {
                findings.append(Finding(
                    id: "over-\(line.id)", severity: .error, lineID: line.id, title: "\(name) is billed past its scheduled value",
                    detail: "Billed to date \(Money.format(row.completed)) exceeds \(Money.format(line.scheduledCents)) by \(Money.format(row.completed - line.scheduledCents))."))
            }
            if row.completed < 0 {
                findings.append(Finding(
                    id: "negative-completed-\(line.id)", severity: .error, lineID: line.id, title: "\(name) is billed below zero",
                    detail: "Billed to date is \(Money.format(row.completed)). A credit cannot be larger than what was billed."))
            } else if row.work < 0 {
                findings.append(Finding(
                    id: "credit-\(line.id)", severity: .check, lineID: line.id, title: "\(name) has a credit this period",
                    detail: "This period is \(Money.format(row.work)). Confirm the owner expects a reduction."))
            }
            if row.stored < 0 {
                findings.append(Finding(
                    id: "negative-stored-\(line.id)", severity: .error, lineID: line.id, title: "\(name) has negative stored materials",
                    detail: "Stored materials are a balance at period end and cannot be below zero."))
            }
        }
        for (number, count) in seen where count > 1 {
            findings.append(Finding(
                id: "duplicate-\(number)", severity: .check, lineID: nil, title: "Line number \(number) is used \(count) times",
                detail: "Duplicate numbers make the owner's review harder."))
        }
        if !job.lines.isEmpty, job.applications[applicationIndex].entries.allSatisfy({ $0.workCents == 0 && $0.storedCents == 0 }) {
            findings.append(Finding(
                id: "nothing-billed", severity: .check, lineID: nil, title: "Nothing is billed this period",
                detail: "No line has work or stored materials for this application."))
        }
        if sheet.summary.currentDue < 0 {
            findings.append(Finding(
                id: "negative-due", severity: .check, lineID: nil, title: "Current payment due is a credit",
                detail: "The total is \(Money.format(sheet.summary.currentDue)). Confirm the owner expects a credit memo."))
        }
        let order = Dictionary(uniqueKeysWithValues: job.lines.enumerated().map { ($1.id, $0) })
        return findings.sorted {
            if $0.severity != $1.severity { return $0.severity < $1.severity }
            let left = $0.lineID.flatMap { order[$0] } ?? -1, right = $1.lineID.flatMap { order[$0] } ?? -1
            return left != right ? left < right : $0.id < $1.id
        }
    }

    private static func lineName(_ line: Line) -> String {
        let number = line.number.trimmingCharacters(in: .whitespaces)
        let title = line.title.trimmingCharacters(in: .whitespaces)
        switch (number.isEmpty, title.isEmpty) {
        case (false, false): return "Line \(number), \(title)"
        case (false, true): return "Line \(number)"
        case (true, false): return title
        case (true, true): return "An unnamed line"
        }
    }
}
