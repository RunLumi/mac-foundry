import Testing
import Foundation
@testable import FoundryFonts

@Suite struct CoverageTests {
    static let studioNoClientWork = LicenceRecord(vendor: "Foundry A", families: ["Studio Sans"], licensee: .studio)
    static let studioClientWork = LicenceRecord(vendor: "Foundry B", families: ["Open Serif"], licensee: .studio, allowsClientWork: true)
    static let clientOwned = LicenceRecord(vendor: "Foundry C", families: ["Client Grotesk"], licensee: .client("Acme Co"))
    static let listsClient = LicenceRecord(vendor: "Foundry D", families: ["Shared Mono"], licensee: .studio, coveredClients: ["Acme Co", "Beta Ltd"])
    static let webOnly = LicenceRecord(vendor: "Foundry E", families: ["Web Display"], type: .web, licensee: .client("Acme Co"))
    static let all = [studioNoClientWork, studioClientWork, clientOwned, listsClient, webOnly]

    static func status(_ family: String, client: String?, use: LicenceType? = nil) -> CoverageStatus {
        CoverageCheck.verdict(family: family, client: client, use: use, licences: all).status
    }

    @Test(arguments: [
        // family, client, expected
        ("Studio Sans", "Acme Co", CoverageStatus.notCovered),   // studio licence, client work not allowed
        ("Studio Sans", nil, .covered),                          // in-house use of a studio licence
        ("Open Serif", "Acme Co", .covered),                     // studio licence marked for client work
        ("Client Grotesk", "Acme Co", .covered),                 // licensed to the client
        ("Client Grotesk", "acme  co", .covered),                // name match ignores case and spacing
        ("Client Grotesk", "Beta Ltd", .notCovered),             // licensed to a different client
        ("Client Grotesk", nil, .notCovered),                    // client's licence does not cover in-house work
        ("Shared Mono", "Beta Ltd", .covered),                   // listed as a covered client
        ("Shared Mono", "Gamma GmbH", .notCovered),
        ("Unrecorded Face", "Acme Co", .unknown),                // no licence record at all
        ("Unrecorded Face", nil, .unknown)
    ] as [(String, String?, CoverageStatus)])
    func coverageMatrix(family: String, client: String?, expected: CoverageStatus) {
        #expect(Self.status(family, client: client) == expected)
    }

    @Test func intendedUseMustMatchLicenceType() {
        #expect(Self.status("Web Display", client: "Acme Co", use: .web) == .covered)
        let desktop = CoverageCheck.verdict(family: "Web Display", client: "Acme Co", use: .desktop, licences: Self.all)
        #expect(desktop.status == .notCovered)
        #expect(desktop.reason.contains("Web") && desktop.reason.contains("Desktop"))
        #expect(Self.status("Open Serif", client: "Acme Co", use: .web) == .notCovered)
    }

    @Test func evaluatesProjectLinesAndMissingFaces() {
        let faces = [Fixtures.face("Open Serif"), Fixtures.face("Open Serif", "Bold", weight: 0.4),
                     Fixtures.face("Client Grotesk"), Fixtures.face("Nobody Knows")]
        let project = FontProject(name: "Launch", clientName: "Beta Ltd", faceIDs: faces.map(\.id) + ["/gone.otf#0"])
        let result = CoverageCheck.evaluate(project: project, faces: faces, licences: Self.all)
        #expect(result.lines.map(\.status) == [.covered, .covered, .notCovered, .unknown])
        #expect(result.missingFaceIDs == ["/gone.otf#0"])
        #expect(result.summary == "4 fonts: 2 covered · 1 not covered · 1 unknown · 1 missing from library")
        #expect(result.lines[0].verdict.licences.map(\.vendor) == ["Foundry B"])
    }

    @Test func statusMapMatchesVerdicts() {
        let faces = [Fixtures.face("Open Serif"), Fixtures.face("Studio Sans"), Fixtures.face("Nobody Knows")]
        let map = CoverageCheck.statusMap(faces: faces, client: "Acme Co", use: nil, licences: Self.all)
        #expect(faces.map { map[$0.id] } == [.covered, .notCovered, .unknown])
    }
}
