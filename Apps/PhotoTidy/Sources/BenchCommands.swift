import Foundation

/// The two review benches. Order matches the tab order and the Review menu.
enum Bench: String, CaseIterable, Identifiable, Sendable {
    case exact, similar

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .exact: "Exact Duplicates"
        case .similar: "Similar Photos"
        }
    }

    var shortcutNumber: Int {
        switch self {
        case .exact: 1
        case .similar: 2
        }
    }
}

/// The folder a Rescan command would scan again. Nil until a folder was scanned this session,
/// and nil while a scan or other job is busy, so Rescan never races an active job.
struct RescanTarget: Equatable, Sendable {
    let folder: URL

    static func target(lastFolder: URL?, busy: Bool) -> RescanTarget? {
        guard !busy, let lastFolder else { return nil }
        return RescanTarget(folder: lastFolder)
    }
}
