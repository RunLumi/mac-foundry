import Foundation

extension DocumentComparer {
    /// Longest run of unchanged punctuation that is folded into the surrounding changes.
    static let bridgeLimit = 3

    /// Joins change hunks separated only by a little punctuation, so "thirty (30)" → "forty-five (45)"
    /// is one replacement rather than two. Within a joined hunk, deletions are listed before insertions.
    static func coalesce(_ ops: [RedlineOp]) -> [RedlineOp] {
        var runs: [[RedlineOp]] = []
        for op in ops {
            if let last = runs.last?.last, isEqual(last) == isEqual(op) {
                runs[runs.count - 1].append(op)
            } else {
                runs.append([op])
            }
        }
        var result: [RedlineOp] = []
        var pending: [RedlineOp] = []
        for (index, run) in runs.enumerated() {
            guard let first = run.first, isEqual(first) else {
                pending += run
                continue
            }
            if index > 0, index < runs.count - 1, isBridge(run) {
                pending += run.flatMap(split)
                continue
            }
            result += ordered(pending) + run
            pending = []
        }
        return result + ordered(pending)
    }

    static func isEqual(_ op: RedlineOp) -> Bool {
        if case .equal = op { return true }
        return false
    }

    static func isBridge(_ run: [RedlineOp]) -> Bool {
        run.count <= bridgeLimit && run.allSatisfy { op in
            if case .equal(let token, _) = op { return !token.isWord }
            return false
        }
    }

    static func split(_ op: RedlineOp) -> [RedlineOp] {
        if case .equal(let old, let new) = op { return [.delete(old), .insert(new)] }
        return [op]
    }

    static func ordered(_ ops: [RedlineOp]) -> [RedlineOp] {
        ops.filter { if case .delete = $0 { true } else { false } }
            + ops.filter { if case .delete = $0 { false } else { true } }
    }
}
