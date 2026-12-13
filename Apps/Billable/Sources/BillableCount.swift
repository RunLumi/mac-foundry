import Foundation

/// Counted phrases for the ledger desk. Each count is one whole localized phrase, so a language can choose
/// its own plural form. The number uses the current locale, as the English `counted` helper did with en_US.
enum BillableCount {
    /// "1 entry", "2 entries".
    static func entries(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1 ? String(localized: "\(number) entry") : String(localized: "\(number) entries")
    }

    /// "1 page", "2 pages".
    static func pages(_ count: Int) -> String {
        let number = count.formatted()
        return count == 1 ? String(localized: "\(number) page") : String(localized: "\(number) pages")
    }

    /// "1 included entry was already billed", "2 included entries were already billed".
    static func includedBilled(_ count: Int) -> String {
        count == 1
            ? String(localized: "1 included entry was already billed")
            : String(localized: "\(count) included entries were already billed")
    }
}
