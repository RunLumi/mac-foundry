import AppKit
import FoundryUI

struct Clip: Identifiable, Equatable {
    let id: UUID
    let text: String
    let date: Date
    var pinned: Bool
    var copyCount: Int

    init(id: UUID = UUID(), text: String, date: Date = Date(), pinned: Bool = false, copyCount: Int = 1) {
        self.id = id
        self.text = text
        self.date = date
        self.pinned = pinned
        self.copyCount = copyCount
    }
}

@MainActor protocol ClipPasteboardWriting: PasteboardTextWriting {}

@MainActor enum ClipPasteboardCopy {
    static func replaceText(_ text: String, on pasteboard: any ClipPasteboardWriting) -> Bool {
        PasteboardTextCopy.replaceText(text, on: pasteboard)
    }
}

@MainActor protocol ClipPasteboard: ClipPasteboardWriting {
    var typeNames: Set<String> { get }
    @discardableResult func copy(_ text: String) -> Bool
}

@MainActor final class SystemClipPasteboard: ClipPasteboard {
    private let board: NSPasteboard

    init(board: NSPasteboard = .general) {
        self.board = board
    }

    var changeCount: Int { board.changeCount }
    var typeNames: Set<String> { Set((board.types ?? []).map(\.rawValue)) }
    var plainText: String? { board.string(forType: .string) }

    func prepareForStringWrite() -> Int {
        board.declareTypes([.string], owner: nil)
    }

    @discardableResult
    func setPlainText(_ text: String) -> Bool {
        board.setString(text, forType: .string)
    }

    @discardableResult
    func copy(_ text: String) -> Bool {
        ClipPasteboardCopy.replaceText(text, on: self)
    }
}
