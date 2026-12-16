import Foundation

/// Counted phrases for the history and reading pane. Each count is one whole localized phrase, so a language can
/// choose its own plural form. The number uses the current locale, as the English helpers did with en_US.
enum ClipCount {
    /// "1 character", "2 characters".
    static func characters(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1 ? String(localized: "\(number) character") : String(localized: "\(number) characters")
    }

    /// "1 word", "2 words".
    static func words(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1 ? String(localized: "\(number) word") : String(localized: "\(number) words")
    }

    /// "1 line", "2 lines".
    static func lines(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1 ? String(localized: "\(number) line") : String(localized: "\(number) lines")
    }

    /// "Copied 1 time", "Copied 3 times".
    static func copiedTimes(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1 ? String(localized: "Copied \(number) time") : String(localized: "Copied \(number) times")
    }

    /// "Copied 3 times, last at 3:42 PM.". Only for two or more copies, so the plural is always used.
    static func copiedTimesLastAt(_ count: Int, time: String) -> String {
        String(localized: "Copied \(count.formatted()) times, last at \(time).")
    }

    /// "Copied 1 character back to the clipboard.", "Copied 42 characters back to the clipboard."
    static func copiedBack(characters count: Int) -> String {
        let number = count.formatted()
        return count == 1
            ? String(localized: "Copied \(number) character back to the clipboard.")
            : String(localized: "Copied \(number) characters back to the clipboard.")
    }

    /// "Copied trimmed text, 1 character.", "Copied trimmed text, 40 characters."
    static func copiedTrimmed(characters count: Int) -> String {
        let number = count.formatted()
        return count == 1
            ? String(localized: "Copied trimmed text, \(number) character.")
            : String(localized: "Copied trimmed text, \(number) characters.")
    }

    /// "1 of 100 items", "37 of 100 items".
    static func itemsOfLimit(_ count: Int) -> String {
        String(localized: "\(count.formatted()) of 100 items")
    }

    /// "1 minute left", "12 minutes left".
    static func minutesLeft(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1 ? String(localized: "\(number) minute left") : String(localized: "\(number) minutes left")
    }

    /// "1 min left", "12 min left". The short form used in the capture switch title.
    static func shortMinutesLeft(_ count: Int) -> String {
        String(localized: "\(count.formatted()) min left")
    }

    /// "Cleared 1 unpinned item. Pinned items kept.", "Cleared 3 unpinned items. Pinned items kept."
    static func clearedUnpinned(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1
            ? String(localized: "Cleared \(number) unpinned item. Pinned items kept.")
            : String(localized: "Cleared \(number) unpinned items. Pinned items kept.")
    }

    /// "Clear all items, including 2 pinned?"
    static func clearAllConfirmation(pinned count: Int) -> String {
        String(localized: "Clear all items, including \(count.formatted()) pinned?")
    }
}
