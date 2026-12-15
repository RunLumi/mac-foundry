import Foundation

/// A synthetic register (Help ▸ Open Sample Register) so the issue sheet can be explored without
/// real project data. Every name and fingerprint here is invented.
enum SampleRegister {
    private static let sheets: [(String, String)] = [
        ("A-001", "Location Plan"), ("A-100", "Site Plan"), ("A-101", "Ground Floor Plan"),
        ("A-102", "First Floor Plan"), ("A-103", "Roof Plan"), ("A-201", "North and South Elevations"),
        ("A-202", "East and West Elevations"), ("A-301", "Sections A-A and B-B"),
    ]

    static func make(today: Date = Date()) -> Register {
        let calendar = Calendar(identifier: .gregorian)
        func daysAgo(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: today) ?? today }

        func input(_ index: Int, _ revision: String, version: Int) -> DraftInput {
            let (number, title) = sheets[index]
            return DraftInput(filename: "\(number)_\(revision)_\(title).pdf", fingerprint: FileFingerprint.sha256(of: Data("sample \(number) \(version)".utf8)),
                              byteCount: Int64(180_000 + index * 9_000), number: number,
                              revision: Revision.parse(revision), title: title)
        }

        var register = Register(project: "Harbour House (sample)")
        let stages: [(days: Int, purpose: String, to: String, set: [(Int, String, Int)])] = [
            (63, "For Comment", "Client", [(0, "A", 1), (1, "A", 1), (2, "A", 1), (3, "A", 1), (5, "A", 1), (6, "A", 1)]),
            (42, "For Planning", "Planning authority; Client",
             [(0, "A", 1), (1, "B", 2), (2, "B", 2), (3, "B", 2), (4, "A", 1), (5, "B", 2), (6, "B", 2), (7, "A", 1)]),
            (14, "For Tender", "Contractors; QS; Structural engineer",
             [(1, "C", 3), (2, "C", 3), (3, "B", 2), (4, "B", 2), (5, "C", 3), (6, "C", 3), (7, "B", 2)]),
        ]
        for stage in stages {
            let draft = IssueStager.stage(stage.set.map { input($0.0, $0.1, version: $0.2) }, against: register)
            if let next = try? register.issuing(draft, date: daysAgo(stage.days), purpose: stage.purpose, recipients: stage.to) {
                register = next
            }
        }
        return register
    }
}
