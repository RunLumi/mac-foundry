import Testing
@testable import FoundryCore

@Test func cueClockFormatsOvertimeAndHours() {
    #expect(ShowClock.format(remaining: 0) == "00:00")
    #expect(ShowClock.format(remaining: -75) == "+01:15")
    #expect(ShowClock.format(remaining: 3661) == "1:01:01")
}
@Test func csvRoundTrip() throws {
    let cue = ShowCue(title: "Welcome, everyone", speaker: "A \"host\"", seconds: 60)
    let decoded = try ShowCSV.parse(ShowCSV.encode([cue]))
    #expect(decoded.first?.title == cue.title)
    #expect(decoded.first?.speaker == cue.speaker)
    #expect(decoded.first?.seconds == cue.seconds)
}
