import FoundryCore
import SwiftUI
import FoundryUI
import FoundryCompare

/// Numbered margin notes, one per change. Selecting a note scrolls the galley to it;
/// arrow keys move through the list and ⌘] / ⌘[ work from anywhere in the window.
struct MarginNotes: View {
    let result: CompareResult
    @Binding var selected: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Margin notes").font(.headline)
                Spacer()
                Text("\(result.changes.count)").font(.headline).monospacedDigit().foregroundStyle(.foundrySecondary)
                    .accessibilityLabel(counted(result.changes.count, "change"))
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            Divider()
            if result.changes.isEmpty {
                ContentUnavailableView("No changes", systemImage: "checkmark.circle",
                                       description: Text("The compared text is the same. Formatting, tables and images were not compared."))
            } else {
                List(result.changes, selection: $selected) { change in
                    NoteRow(change: change).tag(change.id)
                }
                .listStyle(.sidebar)
            }
        }
    }
}

struct NoteRow: View {
    let change: Change

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(change.id)")
                .font(.system(size: 11, weight: .bold).monospacedDigit())
                .frame(minWidth: 22, minHeight: 22)
                .overlay(Circle().strokeBorder(Desk.ochre, lineWidth: 1.2))
            VStack(alignment: .leading, spacing: 3) {
                Label(change.kind.label, systemImage: symbol).font(.callout.weight(.semibold))
                Text(change.locationLabel).font(.caption).foregroundStyle(.foundrySecondary)
                excerpts
            }
        }
        .padding(.vertical, 3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isStaticText)
    }

    @ViewBuilder private var excerpts: some View {
        if !change.deletedText.isEmpty {
            Text("− " + clip(change.deletedText)).strikethrough().foregroundStyle(Desk.deletion).font(.caption)
        }
        if !change.insertedText.isEmpty {
            Text("+ " + clip(change.insertedText)).underline().foregroundStyle(Desk.insertion).font(.caption)
        }
        if !change.movedText.isEmpty {
            Text("⇅ " + clip(change.movedText)).font(.caption).foregroundStyle(.foundrySecondary)
        }
    }

    private var symbol: String {
        switch change.kind {
        case .insertion: "text.insert"
        case .deletion: "strikethrough"
        case .replacement: "arrow.left.arrow.right"
        case .move: "arrow.up.arrow.down"
        }
    }

    private var spoken: String {
        var parts = ["Change \(change.id)", change.kind.label, change.locationLabel]
        if !change.deletedText.isEmpty { parts.append("deleted: \(clip(change.deletedText))") }
        if !change.insertedText.isEmpty { parts.append("inserted: \(clip(change.insertedText))") }
        if !change.movedText.isEmpty { parts.append("moved: \(clip(change.movedText))") }
        return parts.joined(separator: ", ")
    }

    private func clip(_ text: String) -> String {
        text.count <= 90 ? text : String(text.prefix(89)) + "…"
    }
}
