import Testing
@testable import FoundryCore

@Test func quotedCSV() throws {
    let cues = try ShowCSV.parse("title,speaker,seconds\r\n\"Intro, welcome\",\"A \"\"DJ\"\"\",90\r\n")
    #expect(cues.count == 1)
    #expect(cues.first?.title == "Intro, welcome")
    #expect(cues.first?.speaker == "A \"DJ\"")
    #expect(cues.first?.seconds == 90)
}
@Test func rejectsBadCue() {
    #expect(throws: ShowCSVError.self) { try ShowCSV.parse("title,speaker,seconds\nA,B,-1") }
    #expect(throws: ShowCSVError.self) { try ShowCSV.parse("title,speaker,seconds\n\"A,B,1") }
}
