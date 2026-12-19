import SwiftUI
import FoundryUI
import FoundryCompare

/// The marked-up galley: revised text with deletions struck through in red and insertions
/// underlined in blue, each change led by its "[n]" proof mark. Selecting a change scrolls to it
/// and highlights it.
struct RedlineGalley: View {
    let result: CompareResult
    let selected: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    if result.isIdentical {
                        Label("No differences were found in the compared text.", systemImage: "equal.circle")
                            .font(.headline)
                            .padding(.bottom, 6)
                    }
                    ForEach(result.paragraphs) { paragraph in
                        Text(GalleyText.attributed(paragraph, selected: selected))
                            .font(.system(size: 15, design: .serif))
                            .lineSpacing(3)
                            .textSelection(.enabled)
                            .frame(maxWidth: 680, alignment: .leading)
                            .id(paragraph.id)
                            .accessibilityLabel(GalleyText.spoken(paragraph))
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Compared text, \(result.paragraphs.count) paragraphs")
                .padding(.horizontal, 48).padding(.vertical, 36)
                .frame(maxWidth: .infinity)
                .background(Desk.paper, in: .rect(cornerRadius: 4))
                .shadow(color: .black.opacity(0.12), radius: 3, y: 1)
                .padding(20)
            }
            .onChange(of: selected) { _, id in
                scroll(to: id, proxy: proxy)
                if let id, let text = ChangeNavigation.announcement(for: id, in: result) {
                    ChangeNavigation.announce(text)
                }
            }
            .onAppear { scroll(to: selected, proxy: proxy) }
        }
        .accessibilityLabel("Redline")
    }

    private func scroll(to id: Int?, proxy: ScrollViewProxy) {
        guard let id, let change = result.change(id) else { return }
        if reduceMotion {
            proxy.scrollTo(change.redlineParagraph, anchor: .center)
        } else {
            withAnimation(.easeInOut(duration: 0.2)) {
                proxy.scrollTo(change.redlineParagraph, anchor: .center)
            }
        }
    }
}

enum GalleyText {
    static func attributed(_ paragraph: RedlineParagraph, selected: Int?) -> AttributedString {
        var text = AttributedString()
        for segment in paragraph.segments {
            var piece = AttributedString(segment.text)
            switch segment.kind {
            case .unchanged, .moved:
                break
            case .deleted:
                piece.foregroundColor = Desk.deletion
                piece.strikethroughStyle = .single
            case .inserted:
                piece.foregroundColor = Desk.insertion
                piece.underlineStyle = .single
            case .marker:
                piece.font = .system(size: 11, weight: .semibold).monospacedDigit()
                piece.foregroundColor = Desk.ochre
            case .note:
                piece.font = .system(size: 13, design: .serif).italic()
                piece.foregroundColor = Color(nsColor: FoundrySecondaryStyle.nsColor)
            }
            if let id = segment.changeID, id == selected { piece.backgroundColor = Desk.highlight }
            text += piece
        }
        return text
    }

    /// VoiceOver cannot hear strikethrough, so the marks are spoken as words.
    static func spoken(_ paragraph: RedlineParagraph) -> String {
        paragraph.segments.map(spokenSegment).joined()
    }

    private static func spokenSegment(_ segment: RedlineSegment) -> String {
        switch segment.kind {
        case .unchanged, .moved, .note:
            return segment.text
        case .deleted:
            return " " + String(localized: "deleted: \(segment.text).") + " "
        case .inserted:
            return " " + String(localized: "inserted: \(segment.text).") + " "
        case .marker:
            let number = segment.changeID.map(String.init) ?? ""
            return " " + String(localized: "change \(number):") + " "
        }
    }
}
