import Foundation

/// Header sets of common time-tracker CSV exports.
///
/// BEST-EFFORT: these header names are plausible reconstructions of each vendor's detailed
/// time-entry export. They have NOT been verified against real exports from Toggl Track,
/// Clockify, Harvest or Timing, and vendors change their formats. Verify against a real export
/// before relying on a preset; the mapping sheet always lets the user correct any column.
public struct ImportPreset: Sendable, Equatable {
    public let name: String
    /// Normalized header keys that must all be present for the preset to be recognized.
    public let signature: [String]
    /// Normalized header keys per role, in preference order.
    public let roles: [ColumnRole: [String]]

    public func matches(_ keys: [String]) -> Bool {
        let present = Set(keys)
        return signature.allSatisfy(present.contains)
    }

    func mapping(_ keys: [String]) -> ColumnMapping {
        var mapping = ColumnMapping(presetName: name)
        for role in ColumnRole.allCases {
            guard let wanted = roles[role] else { continue }
            if let index = wanted.lazy.compactMap({ key in keys.firstIndex(of: key) }).first {
                mapping = mapping.assigning(role, to: index)
            }
        }
        return mapping
    }

    /// Checked in order; more specific signatures first.
    public static let all: [ImportPreset] = [toggl, clockify, harvest, timing]

    /// Toggl Track "Detailed report" CSV (best-effort).
    /// User, Email, Client, Project, Task, Description, Billable, Start date, Start time,
    /// End date, End time, Duration (hh:mm:ss), Tags, Amount ()
    public static let toggl = ImportPreset(
        name: "Toggl Track (best-effort)",
        signature: ["user", "email", "client", "project", "description", "billable",
                    "startdate", "starttime", "enddate", "endtime", "duration"],
        roles: [.date: ["startdate"], .client: ["client"], .project: ["project"],
                .description: ["description", "task"], .duration: ["duration"],
                .startTime: ["starttime"], .endTime: ["endtime"], .billable: ["billable"], .user: ["user"]])

    /// Clockify "Detailed report" CSV (best-effort).
    /// Project, Client, Description, Task, User, Group, Email, Tags, Billable, Start Date,
    /// Start Time, End Date, End Time, Duration (h), Duration (decimal), Billable Rate (USD),
    /// Billable Amount (USD)
    public static let clockify = ImportPreset(
        name: "Clockify (best-effort)",
        signature: ["project", "client", "description", "task", "user", "billable",
                    "startdate", "starttime", "durationh", "durationdecimal"],
        roles: [.date: ["startdate"], .client: ["client"], .project: ["project"],
                .description: ["description", "task"], .duration: ["durationh", "durationdecimal"],
                .startTime: ["starttime"], .endTime: ["endtime"], .billable: ["billable"],
                .rate: ["billablerate"], .user: ["user"]])

    /// Harvest "Detailed time report" CSV (best-effort).
    /// Date, Client, Project, Project Code, Task, Notes, Hours, Hours Rounded, Billable?,
    /// Invoiced?, First Name, Last Name, Billable Rate, Billable Amount, Currency
    public static let harvest = ImportPreset(
        name: "Harvest (best-effort)",
        signature: ["date", "client", "project", "task", "notes", "hours", "billable", "firstname", "lastname"],
        roles: [.date: ["date"], .client: ["client"], .project: ["project"],
                .description: ["notes", "task"], .duration: ["hours"], .billable: ["billable"],
                .rate: ["billablerate"]])

    /// Timing (timingapp.com) time-entry CSV export (best-effort).
    /// Project, Title, Notes, Start Date, End Date, Duration. No client column: the importer
    /// uses the project as the client and reports that it did so.
    public static let timing = ImportPreset(
        name: "Timing (best-effort)",
        signature: ["project", "title", "startdate", "enddate", "duration"],
        roles: [.date: ["startdate"], .project: ["project"], .description: ["title", "notes"],
                .duration: ["duration"]])
}
