import Foundation

/// "1 page", "12 pages", "1 entry", "3 entries": a count with a correctly inflected English noun.
/// The apps' interface text is English, so the number uses English digit grouping.
public func counted(_ count: Int, _ singular: String, _ plural: String? = nil) -> String {
    let number = count.formatted(.number.locale(Locale(identifier: "en_US")))
    return "\(number) \(count == 1 ? singular : plural ?? singular + "s")"
}
