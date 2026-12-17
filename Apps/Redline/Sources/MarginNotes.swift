import FoundryCore
import SwiftUI
import FoundryUI
import FoundryCompare

/// Numbered margin notes, one per change. Selecting a note scrolls the galley to it;
/// arrow keys move through the list and ⌘] / ⌘[ work from anywhere in the window.
struct MarginNotes: View {
    let result: CompareResult
    @Binding var selected: Int?
    @Binding var filter: ChangeFilter
    @Binding var searchText: String
    /// Changing this value (Find in Changes, ⌘F) moves keyboard focus to the search field.
    let focusRequest: Int
    @FocusState private var searchFocused: Bool

    init(result: CompareResult, selected: Binding<Int?>, filter: Binding<ChangeFilter> = .constant(.all),
         searchText: Binding<String> = .constant(""), focusRequest: Int = 0) {
        self.result = result
        _selected = selected
        _filter = filter
        _searchText = searchText
        self.focusRequest = focusRequest
    }

    private var visible: [Change] { filter.apply(to: result.changes, query: searchText) }
    private var trimmedQuery: String { searchText.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Margin notes").font(.headline)
                Spacer()
                Picker("Show changes", selection: $filter) {
                    ForEach(ChangeFilter.allCases) { option in
                        Label(option.title, systemImage: option.systemImage).tag(option)
                    }
                }
                .pickerStyle(.menu).labelsHidden().fixedSize()
                .help("Show one kind of change. Numbers, Copy Change List and the PDF always include every change.")
                .accessibilityLabel("Show changes")
                Text("\(visible.count)").font(.headline).monospacedDigit().foregroundStyle(.foundrySecondary)
                    .accessibilityLabel(countLabel)
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            if !result.changes.isEmpty {
                TextField("Find in changes", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .focused($searchFocused)
                    .onExitCommand { searchText = "" }
                    .accessibilityLabel("Find in changes")
                    .padding(.horizontal, 14).padding(.bottom, 8)
            }
            Divider()
            if result.changes.isEmpty {
                ContentUnavailableView("No changes", systemImage: "checkmark.circle",
                                       description: Text("The compared text is the same. Formatting, tables and images were not compared."))
            } else if visible.isEmpty {
                if trimmedQuery.isEmpty {
                    ContentUnavailableView {
                        Label(filter.emptyMessage, systemImage: filter.systemImage)
                    } actions: {
                        Button("Show All Changes") { filter = .all }
                    }
                } else {
                    ContentUnavailableView {
                        Label(String(localized: "No changes contain “\(trimmedQuery)”."), systemImage: "magnifyingglass")
                    } actions: {
                        Button("Clear Search") { searchText = "" }
                    }
                }
            } else {
                List(visible, selection: $selected) { change in
                    NoteRow(change: change).tag(change.id)
                        .contextMenu { Button("Copy Change") { ChangeListText.copy(change: change) } }
                }
                .listStyle(.sidebar)
            }
        }
        .onChange(of: focusRequest) { searchFocused = true }
    }

    private var countLabel: String {
        let total = RedlineText.changeCount(result.changes.count)
        let narrowed = filter != .all || !trimmedQuery.isEmpty
        return narrowed ? String(localized: "\(visible.count) of \(total) shown") : total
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
                Label(RedlineText.kind(change.kind), systemImage: symbol).font(.callout.weight(.semibold))
                Text(RedlineText.location(change)).font(.caption).foregroundStyle(.foundrySecondary)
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
        var parts = [
            String(localized: "Change \(change.id)"),
            RedlineText.kind(change.kind),
            RedlineText.location(change),
        ]
        if !change.deletedText.isEmpty { parts.append(String(localized: "deleted: \(clip(change.deletedText))")) }
        if !change.insertedText.isEmpty { parts.append(String(localized: "inserted: \(clip(change.insertedText))")) }
        if !change.movedText.isEmpty { parts.append(String(localized: "moved: \(clip(change.movedText))")) }
        return parts.joined(separator: RedlineText.listSeparator)
    }

    private func clip(_ text: String) -> String {
        text.count <= 90 ? text : String(text.prefix(89)) + "…"
    }
}
