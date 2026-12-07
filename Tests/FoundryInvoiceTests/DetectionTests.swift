import Foundation
import Testing
import FoundryCore
@testable import FoundryInvoice

// Header sets mirror the best-effort presets; they are not copies of verified vendor exports.

@Test func detectsTogglTrack() {
    let headers = ["User", "Email", "Client", "Project", "Task", "Description", "Billable", "Start date",
                   "Start time", "End date", "End time", "Duration", "Tags", "Amount ()"]
    let mapping = ColumnDetector.detect(headers: headers)
    #expect(mapping.presetName == ImportPreset.toggl.name)
    #expect(mapping[.date] == 7 && mapping[.client] == 2 && mapping[.project] == 3)
    #expect(mapping[.description] == 5 && mapping[.duration] == 11 && mapping[.billable] == 6 && mapping[.user] == 0)
    #expect(mapping.missingRequirements.isEmpty)
}

@Test func detectsClockify() {
    let headers = ["Project", "Client", "Description", "Task", "User", "Group", "Email", "Tags", "Billable",
                   "Start Date", "Start Time", "End Date", "End Time", "Duration (h)", "Duration (decimal)",
                   "Billable Rate (USD)", "Billable Amount (USD)"]
    let mapping = ColumnDetector.detect(headers: headers)
    #expect(mapping.presetName == ImportPreset.clockify.name)
    #expect(mapping[.date] == 9 && mapping[.duration] == 13 && mapping[.rate] == 15)
    #expect(mapping[.description] == 2 && mapping[.client] == 1)
}

@Test func detectsHarvest() {
    let headers = ["Date", "Client", "Project", "Project Code", "Task", "Notes", "Hours", "Hours Rounded",
                   "Billable?", "Invoiced?", "First Name", "Last Name", "Billable Rate", "Billable Amount", "Currency"]
    let mapping = ColumnDetector.detect(headers: headers)
    #expect(mapping.presetName == ImportPreset.harvest.name)
    #expect(mapping[.date] == 0 && mapping[.description] == 5 && mapping[.duration] == 6)
    #expect(mapping[.billable] == 8 && mapping[.rate] == 12)
}

@Test func detectsTiming() throws {
    let headers = ["Project", "Title", "Notes", "Start Date", "End Date", "Duration"]
    let mapping = ColumnDetector.detect(headers: headers)
    #expect(mapping.presetName == ImportPreset.timing.name)
    #expect(mapping[.date] == 3 && mapping[.description] == 1 && mapping[.duration] == 5 && mapping[.client] == nil)
    // No client column: project is used as client, and the import says so.
    let csv = "Project,Title,Notes,Start Date,End Date,Duration\nBluebird Labs (fictitious),Call,,2026-11-03 09:00,2026-11-03 10:00,1:00:00\n"
    let result = try Fixture.importCSV(csv)
    #expect(result.entries.first?.client == "Bluebird Labs (fictitious)")
    #expect(result.notices.contains { $0.contains("project names are used as clients") })
}

@Test func genericHeadersUseSynonyms() {
    let mapping = ColumnDetector.detect(headers: ["Day", "Customer", "Project", "Task", "Time (h)", "Member", "Hourly Rate"])
    #expect(mapping.presetName == nil)
    #expect(mapping[.date] == 0 && mapping[.client] == 1 && mapping[.description] == 3)
    #expect(mapping[.duration] == 4 && mapping[.user] == 5 && mapping[.rate] == 6)
}

@Test func manualOverrideReassignsColumn() {
    let detected = ColumnDetector.detect(headers: ["Date", "Client", "Notes", "Hours", "Memo"])
    let overridden = detected.assigning(.description, to: 4)
    #expect(overridden[.description] == 4)
    // A column holds one role: moving duration onto Notes clears description from Notes.
    let moved = detected.assigning(.duration, to: 2)
    #expect(moved[.duration] == 2 && moved[.description] == nil)
    #expect(moved.assigning(.date, to: nil).missingRequirements == ["Date"])
}

@Test func clockifyFixtureImportsEndToEnd() throws {
    let result = try Fixture.importCSV(Fixture.clockifyCSV(count: 40))
    #expect(result.entries.count == 40 && result.issues.isEmpty)
    #expect(result.mapping.presetName == ImportPreset.clockify.name)
}
