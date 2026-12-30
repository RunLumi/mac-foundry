import Foundation
import XCTest
@testable import CueSheet

final class CueSheetProjectTests: XCTestCase {
    private let cueA = UUID(uuidString: "00000000-0000-0000-0000-00000000000A")!
    private let cueB = UUID(uuidString: "00000000-0000-0000-0000-00000000000B")!
    private let partyA = UUID(uuidString: "00000000-0000-0000-0000-0000000000C1")!
    private let partyB = UUID(uuidString: "00000000-0000-0000-0000-0000000000C2")!

    private func tc(_ frames: Int, _ rate: FrameRate) -> Timecode {
        Timecode(frames: frames, rate: rate)!
    }

    /// A drop-frame sheet with one cue that has an out-point and one that does not, plus two credited parties.
    private func sampleProject() -> CueSheetProject {
        let rate = FrameRate.fps2997DF
        let sheet = CueSheet(
            production: "Harbor Lights",
            episode: "104",
            rate: rate,
            cues: [
                Cue(id: cueA, number: "1M1", title: "Opening", start: tc(0, rate), end: tc(1_800, rate), usage: .mt),
                Cue(id: cueB, number: "2M1", title: "Harbor Theme", start: tc(1_800, rate), end: nil, usage: .bv)
            ],
            parties: [
                Party(id: partyA, name: "Ada Vale", role: .composer, society: "ASCAP", shareBasisPoints: 6_000),
                Party(id: partyB, name: "Northwind Music", role: .publisher, shareBasisPoints: 10_000)
            ]
        )
        return CueSheetProject(
            formatVersion: CueSheetProject.currentVersion,
            sheet: sheet,
            sourceText: "Name,Start,End\n1M1,0:00:00:00,0:01:00:00\n2M1,0:01:00:00,\n"
        )
    }

    /// Encodes the sample, then edits the JSON object so a test can change one key.
    private func editedJSON(_ change: (inout [String: Any]) -> Void) throws -> Data {
        let data = try CueSheetProjectCoder.encode(sampleProject())
        var object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        change(&object)
        return try JSONSerialization.data(withJSONObject: object)
    }

    // MARK: - Round trip

    func testRoundTripPreservesSheetAndSourceText() throws {
        let project = sampleProject()
        let decoded = try CueSheetProjectCoder.decode(CueSheetProjectCoder.encode(project))
        XCTAssertEqual(decoded, project)
        XCTAssertEqual(decoded.sheet.rate, .fps2997DF)
        XCTAssertEqual(decoded.sheet.cues.count, 2)
        XCTAssertNil(decoded.sheet.cues[1].end)
        XCTAssertEqual(decoded.sheet.parties.map(\.society), ["ASCAP", ""])
        XCTAssertEqual(decoded.sourceText, project.sourceText)
    }

    func testVersionOneFileWrittenByHandDecodes() throws {
        let json = #"""
        {
          "formatVersion": 1,
          "sheet": {
            "production": "Harbor Lights",
            "episode": "104",
            "rate": "24",
            "cues": [
              {
                "id": "00000000-0000-0000-0000-00000000000A",
                "number": "1M1",
                "title": "Opening",
                "start": { "frames": 0, "rate": "24" },
                "end": { "frames": 1440, "rate": "24" },
                "usage": "MT"
              }
            ],
            "parties": [
              {
                "id": "00000000-0000-0000-0000-0000000000C1",
                "name": "Ada Vale",
                "role": "Composer",
                "society": "ASCAP",
                "shareBasisPoints": 10000
              }
            ]
          },
          "sourceText": "Name,Start,End\n1M1,0:00,1:00\n"
        }
        """#
        let project = try CueSheetProjectCoder.decode(Data(json.utf8))
        XCTAssertEqual(project.formatVersion, CueSheetProject.currentVersion, "Decoding upgrades a version 1 file to the current version")
        XCTAssertNil(project.sheet.cues.first?.partiesOverride, "A version 1 cue has no credit override")
        XCTAssertEqual(project.sheet.production, "Harbor Lights")
        XCTAssertEqual(project.sheet.rate, .fps24)
        XCTAssertEqual(project.sheet.cues.first?.usage, .mt)
        XCTAssertEqual(project.sheet.cues.first?.end?.frames, 1_440)
        XCTAssertEqual(project.sheet.parties.first?.role, .composer)
        XCTAssertEqual(project.sourceText, "Name,Start,End\n1M1,0:00,1:00\n")
    }

    // MARK: - Version and damage

    func testVersionFourIsReportedAsNewer() throws {
        let data = try editedJSON { $0["formatVersion"] = 4 }
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(data)) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .newerVersion(4))
        }
    }

    func testVersionTwoWithOverrideDecodes() throws {
        let data = try editedJSON { $0["formatVersion"] = 2 }
        let project = try CueSheetProjectCoder.decode(data)
        XCTAssertEqual(project.formatVersion, CueSheetProject.currentVersion, "Decoding upgrades a version 2 file")
        XCTAssertEqual(project.sheet.cues.count, 2)
        XCTAssertNil(project.sheet.cues.first?.library, "A version 2 cue has no library")
    }

    func testLibraryRoundTripsThroughProjectFile() throws {
        var project = sampleProject()
        project.sheet.cues[0].library = "Northwind Library"
        let decoded = try CueSheetProjectCoder.decode(try CueSheetProjectCoder.encode(project))
        XCTAssertEqual(decoded.sheet.cues[0].library, "Northwind Library")
    }

    func testVersionZeroIsUnreadable() throws {
        let data = try editedJSON { $0["formatVersion"] = 0 }
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(data)) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .unreadable)
        }
    }

    func testMissingVersionIsUnreadable() throws {
        let data = try editedJSON { $0.removeValue(forKey: "formatVersion") }
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(data)) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .unreadable)
        }
    }

    func testBrokenSheetIsUnreadable() throws {
        let data = try editedJSON { $0["sheet"] = "not a sheet" }
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(data)) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .unreadable)
        }
    }

    func testNotJSONIsUnreadable() {
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(Data("not json".utf8))) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .unreadable)
        }
    }

    func testGarbageBytesAreUnreadable() {
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(Data([0xFF, 0x00, 0xC3, 0x28]))) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .unreadable)
        }
    }

    func testOversizedDataIsTooLargeBeforeParsing() {
        let data = Data(count: CueSheetProjectCoder.maxBytes + 1)
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(data)) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .tooLarge)
        }
    }

    func testEncodingAProjectOverTheLimitThrowsTooLarge() {
        var project = sampleProject()
        project.sourceText = String(repeating: "a", count: CueSheetProjectCoder.maxBytes)
        XCTAssertThrowsError(try CueSheetProjectCoder.encode(project)) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .tooLarge)
        }
    }

    func testErrorDescriptionsArePlainSentences() {
        XCTAssertEqual(CueSheetProjectError.tooLarge.errorDescription, "This project file is too large to open.")
        XCTAssertEqual(CueSheetProjectError.unreadable.errorDescription, "This file is not a CueSheet project, or it is damaged.")
        XCTAssertEqual(
            CueSheetProjectError.newerVersion(2).errorDescription,
            "This project was saved by a newer version of CueSheet. Update CueSheet to open it."
        )
    }

    // MARK: - Encoding

    func testEncodingIsDeterministic() throws {
        let project = sampleProject()
        XCTAssertEqual(try CueSheetProjectCoder.encode(project), try CueSheetProjectCoder.encode(project))
    }

    func testEncodedHeaderCarriesCurrentVersion() throws {
        let data = try CueSheetProjectCoder.encode(sampleProject())
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(object["formatVersion"] as? Int, 3)
        XCTAssertEqual(CueSheetProject.currentVersion, 3)
        XCTAssertEqual(CueSheetProjectCoder.fileExtension, "cuesheet")
    }
}
