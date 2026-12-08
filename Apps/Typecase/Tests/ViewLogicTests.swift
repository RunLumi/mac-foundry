import XCTest
@testable import Typecase
import FoundryFonts

final class LicenceEditorLogicTests: XCTestCase {
    private func record(vendor: String = "Foundry", licensee: Licensee = .studio) -> LicenceRecord {
        LicenceRecord(vendor: vendor, families: [], licensee: licensee)
    }

    func testValidStudioRecord() {
        XCTAssertTrue(LicenceEditor.isValid(record(), families: "Alpha", clientLicensee: "", seats: ""))
    }

    func testVendorMustHaveNonWhitespaceText() {
        XCTAssertFalse(LicenceEditor.isValid(record(vendor: "   "), families: "Alpha", clientLicensee: "", seats: ""))
        XCTAssertFalse(LicenceEditor.isValid(record(vendor: ""), families: "Alpha", clientLicensee: "", seats: ""))
    }

    func testAtLeastOneFamilyIsRequired() {
        XCTAssertFalse(LicenceEditor.isValid(record(), families: "", clientLicensee: "", seats: ""))
        XCTAssertFalse(LicenceEditor.isValid(record(), families: " , \n ", clientLicensee: "", seats: ""))
        XCTAssertTrue(LicenceEditor.isValid(record(), families: "A, B\nC", clientLicensee: "", seats: ""))
    }

    func testClientLicenceNeedsAClientName() {
        let client = record(licensee: .client(""))
        XCTAssertFalse(LicenceEditor.isValid(client, families: "A", clientLicensee: "  ", seats: ""))
        XCTAssertTrue(LicenceEditor.isValid(client, families: "A", clientLicensee: "Northwind", seats: ""))
    }

    func testSeatsMustBeEmptyOrAPositiveInteger() {
        let studio = record()
        XCTAssertTrue(LicenceEditor.isValid(studio, families: "A", clientLicensee: "", seats: "5"))
        for bad in ["0", "-3", "abc", "1.5", " 2"] {
            XCTAssertFalse(LicenceEditor.isValid(studio, families: "A", clientLicensee: "", seats: bad), "seats \(bad)")
        }
    }

    func testSavedTrimsAndParsesFields() {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let original = record(vendor: "  Foundry  ")
        let saved = LicenceEditor.saved(original, families: "Alpha, Beta", clients: "Acme\nGlobex", clientLicensee: "",
                                        seats: "12", date: date)
        XCTAssertEqual(saved.id, original.id)
        XCTAssertEqual(saved.vendor, "Foundry")
        XCTAssertEqual(saved.families, ["Alpha", "Beta"])
        XCTAssertEqual(saved.coveredClients, ["Acme", "Globex"])
        XCTAssertEqual(saved.seats, 12)
        XCTAssertEqual(saved.purchaseDate, date)
        XCTAssertEqual(saved.licensee, .studio)
    }

    func testSavedClearsOptionalValuesAndKeepsStudioClientWorkFlag() {
        var original = record()
        original.allowsClientWork = true
        original.purchaseDate = Date()
        let saved = LicenceEditor.saved(original, families: "A", clients: "", clientLicensee: "", seats: "", date: nil)
        XCTAssertNil(saved.seats)
        XCTAssertNil(saved.purchaseDate)
        XCTAssertTrue(saved.coveredClients.isEmpty)
        XCTAssertTrue(saved.allowsClientWork)
    }

    func testSavedClientLicenceUsesTrimmedNameAndResetsClientWorkFlag() {
        var original = record(licensee: .client("old"))
        original.allowsClientWork = true
        let saved = LicenceEditor.saved(original, families: "A", clients: "", clientLicensee: "  Northwind  ", seats: "", date: nil)
        XCTAssertEqual(saved.licensee, .client("Northwind"))
        XCTAssertFalse(saved.allowsClientWork)
    }
}

@MainActor
final class SidebarTitleTests: ModelTestCase {
    func testTitlesForEachSidebarItem() {
        let model = makeModel()
        let project = model.newProject(named: "Northwind")
        XCTAssertEqual(SidebarItem.allFonts.title(in: model), "All Fonts")
        XCTAssertEqual(SidebarItem.problems.title(in: model), "Problems")
        XCTAssertEqual(SidebarItem.licences.title(in: model), "Licences")
        XCTAssertEqual(SidebarItem.project(project.id).title(in: model), "Northwind")
        XCTAssertEqual(SidebarItem.project(UUID()).title(in: model), "Project", "a removed project falls back to a neutral title")
    }
}
