/// Keyboard-style stepping through an ordered list of pair ids. Never wraps.
enum PairStepper {
    /// Next/previous id in `ids`. Nil selection: forward → first, backward → last. At either end returns `current`
    /// (no wrap). A current id not in `ids` behaves like nil. Empty ids → nil.
    static func step(ids: [String], current: String?, forward: Bool) -> String? {
        guard !ids.isEmpty else { return nil }
        guard let index = index(of: current, in: ids) else {
            return forward ? ids.first : ids.last
        }
        let target = forward ? index + 1 : index - 1
        guard ids.indices.contains(target) else { return current }
        return ids[target]
    }

    /// True when a step in that direction would change the selection.
    static func canStep(ids: [String], current: String?, forward: Bool) -> Bool {
        guard !ids.isEmpty else { return false }
        guard let index = index(of: current, in: ids) else { return true }
        return forward ? index < ids.count - 1 : index > 0
    }

    /// 1-based position, nil when not found.
    static func position(ids: [String], current: String?) -> Int? {
        index(of: current, in: ids).map { $0 + 1 }
    }

    private static func index(of current: String?, in ids: [String]) -> Int? {
        current.flatMap { ids.firstIndex(of: $0) }
    }
}
