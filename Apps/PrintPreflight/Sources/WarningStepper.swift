import Foundation
import FoundryDocuments

enum WarningStepper {
    /// `visible` is the findings in on-screen order (as produced by FindingGroups.group(...).flatMap(\.findings)).
    /// Returns the id of the next (forward) or previous warning after/before `current`, wrapping around.
    /// If `current` is nil or not in `visible`, forward returns the first warning, backward the last.
    /// Review and info rows are skipped. Returns nil when there are no warnings.
    static func step(from current: UUID?, in visible: [PreflightFinding], forward: Bool) -> UUID? {
        let warningIndices = visible.indices.filter { visible[$0].level == .warning }
        guard let first = warningIndices.first, let last = warningIndices.last else { return nil }
        guard let current, let position = visible.firstIndex(where: { $0.id == current }) else {
            return visible[forward ? first : last].id
        }
        if forward {
            let next = warningIndices.first { $0 > position } ?? first
            return visible[next].id
        }
        let previous = warningIndices.last { $0 < position } ?? last
        return visible[previous].id
    }
}
