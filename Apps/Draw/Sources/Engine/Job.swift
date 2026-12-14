import Foundation

/// One line of the schedule of values. A line added by a change order carries its change-order number.
struct Line: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var number: String
    var title: String
    var scheduledCents: Cents
    /// Set when the line was added by a change order, for example "CO-2".
    var changeOrder: String?
    /// A change-order line counts toward the contract only once approved. Original lines are always approved.
    var approved: Bool

    init(id: UUID = UUID(), number: String, title: String, scheduledCents: Cents, changeOrder: String? = nil, approved: Bool = true) {
        self.id = id
        self.number = number
        self.title = title
        self.scheduledCents = scheduledCents
        self.changeOrder = changeOrder
        self.approved = approved
    }
}

/// What one application bills against one line: work this period and materials stored at the period end.
struct Entry: Codable, Equatable, Sendable {
    var lineID: UUID
    var workCents: Cents
    /// Materials presently stored and not yet installed. A balance at period end, not a running total.
    var storedCents: Cents
}

struct Application: Codable, Equatable, Identifiable, Sendable {
    var number: Int
    /// The retainage rate this application was billed at, in basis points. A copy, so changing the job's
    /// rate later cannot change an application that was already sent or the next one's previous certificates.
    var retainageBP: Int = 1000
    /// The period end, "yyyy-MM-dd". A string so it never shifts with the time zone.
    var periodTo: String
    var entries: [Entry]

    var id: Int { number }

    func entry(for lineID: UUID) -> Entry {
        entries.first { $0.lineID == lineID } ?? Entry(lineID: lineID, workCents: 0, storedCents: 0)
    }

    mutating func set(_ entry: Entry) {
        if let index = entries.firstIndex(where: { $0.lineID == entry.lineID }) {
            entries[index] = entry
        } else {
            entries.append(entry)
        }
    }
}

/// A job: the subcontract, its schedule of values and every monthly application so far.
struct Job: Codable, Equatable, Sendable {
    static let currentVersion = 1

    var version: Int = Job.currentVersion
    var name: String = ""
    var owner: String = ""
    var contractor: String = ""
    var projectNumber: String = ""
    /// The subcontract sum as written in the contract, entered by the user; checked against the schedule.
    var contractSumCents: Cents = 0
    /// Retainage in basis points: 1000 = 10%.
    var retainageBP: Int = 1000
    var lines: [Line] = []
    var applications: [Application] = []

    var isEmpty: Bool { lines.isEmpty && applications.isEmpty && name.isEmpty }

    /// Only the newest application can change: earlier ones are the numbers already sent.
    func isEditable(_ applicationIndex: Int) -> Bool { applicationIndex == applications.count - 1 }

    /// Adds the next application, due at the end of the month after the last one.
    mutating func addApplication() {
        let next = (applications.last?.number ?? 0) + 1
        let period = applications.last.map { PeriodDate.endOfNextMonth(after: $0.periodTo) } ?? PeriodDate.endOfMonth(of: Date())
        applications.append(Application(number: next, retainageBP: retainageBP, periodTo: period, entries: []))
    }

    /// Sets the rate for the job and for the newest application only; earlier applications keep theirs.
    mutating func setRetainage(_ bp: Int) {
        retainageBP = bp
        if !applications.isEmpty { applications[applications.count - 1].retainageBP = bp }
    }
}

enum PeriodDate {
    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    static func string(from date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04ld-%02ld-%02ld", parts.year ?? 1970, parts.month ?? 1, parts.day ?? 1)
    }

    static func date(from text: String) -> Date? {
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1900...2200).contains(parts[0]) else { return nil }
        let date = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
        guard let date, string(from: date) == String(format: "%04ld-%02ld-%02ld", parts[0], parts[1], parts[2]) else { return nil }
        return date
    }

    static func endOfMonth(of date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month], from: date)
        guard let start = calendar.date(from: parts), let range = calendar.range(of: .day, in: .month, for: start),
              let end = calendar.date(byAdding: .day, value: range.count - 1, to: start) else { return string(from: date) }
        return string(from: end)
    }

    static func endOfNextMonth(after period: String) -> String {
        guard let date = date(from: period), let next = calendar.date(byAdding: .month, value: 1, to: calendar.startOfDay(for: date)) else {
            return endOfMonth(of: Date())
        }
        return endOfMonth(of: next)
    }

    /// "November 30, 2026", fixed to English month names so a PDF reads the same on every Mac.
    static func display(_ period: String) -> String {
        guard let date = date(from: period) else { return period }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: date)
    }
}

/// The job file on disk: JSON, stable key order, ISO-free (dates are strings).
enum JobFile {
    static let maxBytes = 8 * 1024 * 1024
    /// Bounds a hostile file cannot exceed: with them, every sum below stays far inside Int64.
    static let maxLines = 5_000
    static let maxApplications = 240

    enum Failure: Error, Equatable, LocalizedError {
        case tooLarge
        case unreadable
        case newerVersion(Int)

        var errorDescription: String? {
            switch self {
            case .tooLarge: "This file is too large to be a Draw job."
            case .unreadable: "This file is not a Draw job, or it is damaged."
            case .newerVersion(let version): "This job was saved by a newer version of Draw (file version \(version)). Update Draw to open it."
            }
        }
    }

    static func encode(_ job: Job) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(job)
    }

    static func decode(_ data: Data) throws -> Job {
        guard data.count <= maxBytes else { throw Failure.tooLarge }
        var job: Job
        do { job = try JSONDecoder().decode(Job.self, from: data) } catch { throw Failure.unreadable }
        guard job.version <= Job.currentVersion else { throw Failure.newerVersion(job.version) }
        // Zero entries left behind by a removed line carry no billing; drop them. Billing on an unknown line is corruption.
        let known = Set(job.lines.map(\.id))
        for index in job.applications.indices {
            job.applications[index].entries.removeAll { !known.contains($0.lineID) && $0.workCents == 0 && $0.storedCents == 0 }
        }
        try validate(job)
        return job
    }

    /// Rejects a file whose numbers could overflow or whose size would make opening it slow.
    static func validate(_ job: Job) throws {
        let limit = Money.limit
        func inRange(_ cents: Cents) -> Bool { cents >= -limit && cents <= limit }
        guard job.lines.count <= maxLines, job.applications.count <= maxApplications,
              (0...10_000).contains(job.retainageBP), job.applications.allSatisfy({ (0...10_000).contains($0.retainageBP) }),
              inRange(job.contractSumCents),
              Set(job.lines.map(\.id)).count == job.lines.count,
              job.lines.allSatisfy({ inRange($0.scheduledCents) })
        else { throw Failure.unreadable }
        let known = Set(job.lines.map(\.id))
        for (offset, application) in job.applications.enumerated() {
            guard application.number == offset + 1, PeriodDate.date(from: application.periodTo) != nil,
                  application.entries.count <= job.lines.count,
                  Set(application.entries.map(\.lineID)).count == application.entries.count,
                  application.entries.allSatisfy({ known.contains($0.lineID) && inRange($0.workCents) && inRange($0.storedCents) })
            else { throw Failure.unreadable }
        }
    }
}
