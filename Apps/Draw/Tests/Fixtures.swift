import Foundation
@testable import Draw

/// Synthetic job used across tests: a fictional mechanical subcontract, three lines, one change order.
enum Fixture {
    static let mobilization = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    static let piping = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
    static let equipment = UUID(uuidString: "00000000-0000-0000-0000-000000000003")!
    static let change = UUID(uuidString: "00000000-0000-0000-0000-000000000004")!

    /// Original lines total $100,000.00; the contract sum matches; retainage 10%; one empty application.
    static func job(applications: Int = 1) -> Job {
        var job = Job(name: "Riverside Clinic", owner: "Riverside Health", contractor: "Harbor Mechanical", projectNumber: "24-117",
                      contractSumCents: 10_000_000, retainageBP: 1000,
                      lines: [
                        Line(id: mobilization, number: "1", title: "Mobilization", scheduledCents: 500_000),
                        Line(id: piping, number: "2", title: "Piping rough-in", scheduledCents: 4_500_000),
                        Line(id: equipment, number: "3", title: "Equipment", scheduledCents: 5_000_000),
                        Line(id: change, number: "4", title: "Added vent", scheduledCents: 250_000, changeOrder: "CO-1", approved: true)
                      ], applications: [])
        for _ in 0..<applications { job.addApplication() }
        return job
    }

    static func billed(_ job: Job, app: Int, work: [UUID: Cents], stored: [UUID: Cents] = [:]) -> Job {
        var copy = job
        for (id, cents) in work { copy = copy.settingWork(.amount(cents), line: id, applicationIndex: app)! }
        for (id, cents) in stored { copy = copy.settingStored(cents, line: id, applicationIndex: app)! }
        return copy
    }
}
