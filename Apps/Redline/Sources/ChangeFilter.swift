import FoundryCompare

/// Which kinds of change the margin notes and change stepping show. Numbers never change.
enum ChangeFilter: String, CaseIterable, Identifiable, Sendable {
    case all, insertion, deletion, replacement, move

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: String(localized: "All Changes")
        case .insertion: String(localized: "Insertions")
        case .deletion: String(localized: "Deletions")
        case .replacement: String(localized: "Replacements")
        case .move: String(localized: "Moves")
        }
    }

    var systemImage: String {
        switch self {
        case .all: "list.bullet"
        case .insertion: "text.insert"
        case .deletion: "strikethrough"
        case .replacement: "arrow.left.arrow.right"
        case .move: "arrow.up.arrow.down"
        }
    }

    func includes(_ kind: ChangeKind) -> Bool {
        switch self {
        case .all: true
        case .insertion: kind == .insertion
        case .deletion: kind == .deletion
        case .replacement: kind == .replacement
        case .move: kind == .move
        }
    }

    /// The changes this filter shows, in their original order and with their original numbers.
    func apply(to changes: [Change]) -> [Change] {
        changes.filter { includes($0.kind) }
    }

    /// Shown when the comparison has changes but this filter hides all of them.
    var emptyMessage: String {
        switch self {
        case .all: String(localized: "No changes")
        case .insertion: String(localized: "No insertions in this comparison.")
        case .deletion: String(localized: "No deletions in this comparison.")
        case .replacement: String(localized: "No replacements in this comparison.")
        case .move: String(localized: "No moved paragraphs in this comparison.")
        }
    }
}
