import Testing
import Foundation
import PDFKit
import FoundryCore
@testable import FoundryFonts

@Suite struct ReportTests {
    static let licences = [
        LicenceRecord(vendor: "Example Foundry (synthetic)", families: ["Open Serif"], licensee: .studio,
                      allowsClientWork: true, purchaseDate: Fixtures.fixedDate, orderReference: "EF-1042",
                      documentPath: "/Users/someone/Licences/EF-1042 EULA.pdf"),
        LicenceRecord(vendor: "Other Type Co, \"Ltd\"", families: ["Client Grotesk"], licensee: .client("Someone Else"))
    ]

    static func report(extraFaces: Int = 0) -> CoverageReport {
        var faces = [Fixtures.face("Open Serif"), Fixtures.face("Client Grotesk", path: "/fonts/Client, \"Grotesk\".otf"),
                     Fixtures.face("Nobody Knows")]
        faces += (0..<extraFaces).map { Fixtures.face("Filler \($0)") }
        let project = FontProject(name: "Spring campaign", clientName: "Northwind Bakery", faceIDs: faces.map(\.id))
        return CoverageReport(result: CoverageCheck.evaluate(project: project, faces: faces, licences: licences),
                              generated: Fixtures.fixedDate)
    }

    @Test func csvListsFontsMissingFromTheLibrary() throws {
        let faces = [Fixtures.face("Open Serif")]
        let project = FontProject(name: "Spring campaign", clientName: "Northwind Bakery",
                                  faceIDs: faces.map(\.id) + ["/gone.otf#0"])
        let report = CoverageReport(result: CoverageCheck.evaluate(project: project, faces: faces, licences: Self.licences),
                                    generated: Fixtures.fixedDate)
        let rows = try CSVTable.parse(report.csv()).rows
        #expect(rows.contains { $0.contains("/gone.otf#0") && $0.contains(CoverageStatus.unknown.label) })
    }

    @Test func pdfOpensAndContainsFontsStatusesAndDisclaimer() throws {
        let data = try Self.report().pdf()
        let document = try #require(PDFDocument(data: data))
        #expect(document.pageCount == 1)
        let text = try #require(document.string)
        for needle in ["Spring campaign", "Northwind Bakery", "Open Serif Regular", "Client Grotesk Regular",
                       "Nobody Knows Regular", "[COVERED]", "[NOT COVERED]", "[UNKNOWN]", "EF-1042",
                       "EF-1042 EULA.pdf", "not legal advice"] {
            #expect(text.contains(needle), "missing \(needle)")
        }
        #expect(!text.contains("/Users/someone"), "report names documents, not local folders")
    }

    @Test func pdfFlowsAcrossPages() throws {
        let document = try #require(PDFDocument(data: try Self.report(extraFaces: 120).pdf()))
        #expect(document.pageCount > 2)
        let last = try #require(document.page(at: document.pageCount - 1)?.string)
        #expect(last.contains("Licence references") || last.contains("page \(document.pageCount)"))
        #expect(document.string?.contains("Filler 119 Regular") == true, "no row is lost at a page break")
    }

    @Test func csvRoundTripsThroughCSVTable() throws {
        let report = Self.report()
        let table = try CSVTable.parse(report.csv())
        #expect(table.headers == CoverageReport.csvHeaders)
        #expect(table.rows == report.csvRows)
        #expect(table.rows.count == 4)
        #expect(table.rows[1][5] == "Client, \"Grotesk\".otf")
        #expect(table.rows[1][6] == "Not covered")
        #expect(table.rows[1][8].contains("Other Type Co, \"Ltd\""))
        #expect(table.rows.last?[7] == CoverageReport.disclaimer)
    }

    /// `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoCoverageReport` writes a synthetic demo.
    @Test func demoCoverageReport() async throws {
        let folder = try Fixtures.folder()
        defer { Fixtures.remove(folder) }
        try Fixtures.copy(Fixtures.ttf, to: folder)
        try Fixtures.copy(Fixtures.ttc, to: folder)
        let faces = await FontScanner().scan([folder]).faces.filter { !$0.postScriptName.hasPrefix(".") }
        let extra = [Fixtures.face("Brand Sans", "Bold", weight: 0.4), Fixtures.face("Brand Sans")]
        let licences = [
            LicenceRecord(vendor: "Example Foundry (synthetic)", families: ["Andale Mono"], seats: 5, licensee: .studio,
                          allowsClientWork: true, purchaseDate: Fixtures.fixedDate, orderReference: "SYN-0001"),
            LicenceRecord(vendor: "Second Foundry (synthetic)", families: ["Baghdad"], seats: 1,
                          licensee: .client("A different client"), orderReference: "SYN-0002")
        ]
        let project = FontProject(name: "Spring campaign (synthetic)", clientName: "Northwind Bakery",
                                  requiredUse: .desktop, faceIDs: (faces + extra).map(\.id))
        let result = CoverageCheck.evaluate(project: project, faces: faces + extra, licences: licences)
        #expect(Set(result.lines.map(\.status)) == Set(CoverageStatus.allCases))
        let report = CoverageReport(result: result)
        let pdf = try report.pdf()
        #expect(PDFDocument(data: pdf) != nil)
        if let out = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_OUTPUT"] {
            let destination = URL(fileURLWithPath: out)
            try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
            try pdf.write(to: destination.appendingPathComponent("Typecase coverage report (synthetic).pdf"))
            try Data(report.csv().utf8).write(to: destination.appendingPathComponent("Typecase coverage report (synthetic).csv"))
        }
    }
}
