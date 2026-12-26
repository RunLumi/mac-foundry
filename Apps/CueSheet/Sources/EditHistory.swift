import Foundation

/// What undo restores: the sheet plus the marker text and note that go with it.
struct EditSnapshot: Equatable, Sendable {
    var sheet: CueSheet
    var sourceText: String?
    var importNote: String?
}

/// A bounded undo and redo history of value snapshots. Pure value type, so it is tested without a window.
struct EditHistory: Equatable, Sendable {
    static let limit = 100

    private(set) var undoStack: [EditSnapshot] = []
    private(set) var redoStack: [EditSnapshot] = []

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    /// Records the state from before a change. A new change clears redo, and the oldest entry drops past the limit.
    mutating func record(_ snapshot: EditSnapshot) {
        undoStack.append(snapshot)
        if undoStack.count > Self.limit { undoStack.removeFirst(undoStack.count - Self.limit) }
        redoStack.removeAll()
    }

    /// Returns the state to restore, keeping `current` so redo can return to it.
    mutating func undo(current: EditSnapshot) -> EditSnapshot? {
        guard let previous = undoStack.popLast() else { return nil }
        redoStack.append(current)
        return previous
    }

    mutating func redo(current: EditSnapshot) -> EditSnapshot? {
        guard let next = redoStack.popLast() else { return nil }
        undoStack.append(current)
        return next
    }

    mutating func clear() {
        undoStack.removeAll()
        redoStack.removeAll()
    }
}
