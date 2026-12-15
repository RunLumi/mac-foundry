import Foundation

/// Count phrases such as "1 page" / "2 pages". Plural variations live in Localizable.xcstrings,
/// so each language chooses its own forms.
enum LocalizedCount {
    static func pages(_ count: Int) -> String { String(localized: "\(count) pages") }
    static func exhibits(_ count: Int) -> String { String(localized: "\(count) exhibits") }
    static func bookmarks(_ count: Int) -> String { String(localized: "\(count) bookmarks") }
    static func items(_ count: Int) -> String { String(localized: "\(count) items") }
    static func masks(_ count: Int) -> String { String(localized: "\(count) masks") }
}
