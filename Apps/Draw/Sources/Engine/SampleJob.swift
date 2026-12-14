import Foundation

/// A fictional job (invented names, invented amounts) with two clean applications and a third that has
/// deliberate mistakes, so a first-time user sees the checks work. Not real data.
enum SampleJob {
    private static func id(_ n: Int) -> UUID { UUID(uuidString: String(format: "5A4D0000-0000-4000-8000-%012d", n)) ?? UUID() }

    static func make() -> Job {
        let scheduled: [(String, String, Cents)] = [
            ("1", "Mobilization and submittals", 1_850_000),
            ("2", "Underground rough-in", 6_400_000),
            ("3", "Above-ceiling piping, levels 1–2", 14_200_000),
            ("4", "Above-ceiling piping, level 3", 7_900_000),
            ("5", "Air handling units (2)", 18_600_000),
            ("6", "Pumps and boilers", 12_750_000),
            ("7", "Controls and wiring", 9_300_000),
            ("8", "Insulation", 5_450_000),
            ("9", "Fixtures and trim", 6_100_000),
            ("10", "Test and balance", 2_900_000),
            ("11", "Commissioning", 1_950_000),
            ("12", "Closeout and as-builts", 1_100_000)
        ]
        var job = Job(
            name: "Riverside Clinic, mechanical", owner: "Riverside Health Partners", contractor: "Harbor Mechanical Co.",
            projectNumber: "24-117", contractSumCents: 88_500_000, retainageBP: 1000)
        job.lines = scheduled.enumerated().map { Line(id: id($0 + 1), number: $1.0, title: $1.1, scheduledCents: $1.2) }
        job.lines.append(Line(id: id(13), number: "13", title: "Added exhaust riser", scheduledCents: 640_000, changeOrder: "CO-1", approved: true))
        job.lines.append(Line(id: id(14), number: "14", title: "Relocated condensate drain", scheduledCents: 215_000, changeOrder: "CO-2", approved: false))

        job.applications = [
            Application(number: 1, periodTo: "2026-09-30", entries: [
                Entry(lineID: id(1), workCents: 1_850_000, storedCents: 0),
                Entry(lineID: id(2), workCents: 3_200_000, storedCents: 0),
                Entry(lineID: id(5), workCents: 0, storedCents: 4_650_000)
            ]),
            Application(number: 2, periodTo: "2026-10-31", entries: [
                Entry(lineID: id(2), workCents: 3_200_000, storedCents: 0),
                Entry(lineID: id(3), workCents: 4_260_000, storedCents: 0),
                Entry(lineID: id(5), workCents: 4_650_000, storedCents: 3_100_000),
                Entry(lineID: id(13), workCents: 320_000, storedCents: 0)
            ]),
            Application(number: 3, periodTo: "2026-11-30", entries: [
                Entry(lineID: id(1), workCents: 200_000, storedCents: 0),         // past its scheduled value
                Entry(lineID: id(3), workCents: 5_680_000, storedCents: 0),
                Entry(lineID: id(4), workCents: 1_975_000, storedCents: 0),
                Entry(lineID: id(5), workCents: 3_100_000, storedCents: 2_000_000),
                Entry(lineID: id(6), workCents: 0, storedCents: 3_187_500),
                Entry(lineID: id(14), workCents: 100_000, storedCents: 0)         // billed before approval
            ])
        ]
        return job
    }
}
