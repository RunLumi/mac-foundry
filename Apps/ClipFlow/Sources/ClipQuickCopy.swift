import SwiftUI

/// Number-key recall for the first nine visible clips. The badge is a key glyph, so it is not localized.
enum ClipQuickCopy {
    static let limit = 9

    /// "⌘1" for the first visible clip through "⌘9" for the ninth. Nil for any other position.
    static func badge(forVisibleIndex index: Int) -> String? {
        guard (0..<limit).contains(index) else { return nil }
        return "⌘\(index + 1)"
    }
}

/// Hidden buttons that bind ⌘1–⌘9 to the matching visible clip. They take no space and are not exposed to VoiceOver.
struct ClipQuickCopyKeys: ViewModifier {
    @ObservedObject var history: ClipHistory

    func body(content: Content) -> some View {
        content.background {
            ForEach(0..<ClipQuickCopy.limit, id: \.self) { index in
                Button { history.copyVisible(at: index) } label: { EmptyView() }
                    .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: .command)
                    .opacity(0)
                    .frame(width: 0, height: 0)
                    .accessibilityHidden(true)
            }
        }
    }
}

extension View {
    func clipQuickCopyKeys(_ history: ClipHistory) -> some View {
        modifier(ClipQuickCopyKeys(history: history))
    }
}
