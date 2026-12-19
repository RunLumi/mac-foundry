import FoundryCore
import SwiftUI
import FoundryUI
import UniformTypeIdentifiers
import FoundryDocuments

/// Ordered exhibits with their label and Bates span. Drag to reorder, drop PDFs to add.
struct ExhibitNavigator: View {
    @Bindable var model: BinderModel
    @State private var dropTargeted = false

    var body: some View {
        Group {
            if model.exhibits.isEmpty {
                ContentUnavailableView {
                    Label("No exhibits", systemImage: "books.vertical")
                } description: {
                    Text("Drop PDFs here or choose Add Exhibits (⌘O). Order them, scan, review, then build.")
                }
            } else {
                List(selection: Binding(get: { model.selection }, set: { model.selection = $0; model.focusedPage = 0 })) {
                    ForEach(Array(model.exhibits.enumerated()), id: \.element.id) { index, exhibit in
                        ExhibitRow(index: index, exhibit: exhibit, label: label(index),
                                   range: model.ranges.indices.contains(index) ? model.ranges[index] : nil,
                                   prefix: model.prefix, openFindings: model.openFindings(for: exhibit.id))
                            .tag(exhibit.id)
                            .contextMenu {
                                Button("Remove from Binder") { model.remove([exhibit.id]) }.disabled(model.busy)
                            }
                            .accessibilityAction(named: "Move Up") {
                                guard !model.busy, index > 0 else { return }
                                model.selection = exhibit.id
                                model.moveSelected(by: -1)
                            }
                            .accessibilityAction(named: "Move Down") {
                                guard !model.busy, index < model.exhibits.count - 1 else { return }
                                model.selection = exhibit.id
                                model.moveSelected(by: 1)
                            }
                            .accessibilityAction(named: "Remove from Binder") {
                                guard !model.busy else { return }
                                model.remove([exhibit.id])
                            }
                    }
                    .onMove { model.move(from: $0, to: $1) }
                    .moveDisabled(model.busy)
                }
                .onDeleteCommand { if let id = model.selection, !model.busy { model.remove([id]) } }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) { footer }
        .dropDestination(for: URL.self) { urls, _ in
            model.drop(urls)
        } isTargeted: { dropTargeted = $0 }
        .overlay { if dropTargeted { RoundedRectangle(cornerRadius: 8).strokeBorder(.tint, lineWidth: 2).padding(4) } }
    }

    private func label(_ index: Int) -> String? {
        model.options.labelExhibits ? model.options.labelStyle.label(index) : nil
    }

    private var footer: some View {
        HStack {
            Text(model.scanned ? LocalizedCount.pages(model.totalPages) : String(localized: "Not scanned")).monospacedDigit()
            Spacer()
            Text("Remove does not delete files").foregroundStyle(.foundrySecondary)
        }
        .font(.caption).foregroundStyle(.foundrySecondary).padding(.horizontal, 12).padding(.vertical, 6)
        .background(.bar)
    }
}

private struct ExhibitRow: View {
    let index: Int
    let exhibit: Exhibit
    let label: String?
    let range: ExhibitRange?
    let prefix: String
    /// Findings in this exhibit that are not yet reviewed.
    let openFindings: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label ?? String(index + 1))
                .font(.system(.callout, design: .serif).weight(.semibold)).monospacedDigit()
                .frame(minWidth: 28).padding(.vertical, 2).padding(.horizontal, 4)
                .background(RoundedRectangle(cornerRadius: 4).fill(.quaternary))
            VStack(alignment: .leading, spacing: 2) {
                Text(exhibit.name).lineLimit(1).truncationMode(.middle)
                Text(exhibit.detail(range: range, prefix: prefix)).font(.caption).foregroundStyle(.foundrySecondary).monospacedDigit()
                if openFindings > 0 {
                    // Text and icon carry the count; the colour only adds emphasis.
                    Label {
                        Text("\(openFindings) to review").foregroundStyle(.foundrySecondary)
                    } icon: {
                        Image(systemName: "exclamationmark.magnifyingglass").foregroundStyle(.orange)
                    }
                    .font(.caption).monospacedDigit()
                }
            }
        }
        .padding(.vertical, 2)
        // One VoiceOver stop per row: the badge, name, detail and open findings are spoken as a single sentence.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AccessibilityText.exhibitRow(label: label, position: index + 1, name: exhibit.name,
                                                         detail: exhibit.detail(range: range, prefix: prefix),
                                                         openFindings: openFindings))
    }
}
