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
                                   prefix: model.prefix)
                            .tag(exhibit.id)
                            .contextMenu {
                                Button("Remove from Binder") { model.remove([exhibit.id]) }.disabled(model.busy)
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
            guard !model.busy else { return false }
            model.add(urls); return true
        } isTargeted: { dropTargeted = $0 }
        .overlay { if dropTargeted { RoundedRectangle(cornerRadius: 8).strokeBorder(.tint, lineWidth: 2).padding(4) } }
    }

    private func label(_ index: Int) -> String? {
        model.options.labelExhibits ? model.options.labelStyle.label(index) : nil
    }

    private var footer: some View {
        HStack {
            Text(model.scanned ? counted(model.totalPages, "page") : "Not scanned").monospacedDigit()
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

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label ?? String(index + 1))
                .font(.system(.callout, design: .serif).weight(.semibold)).monospacedDigit()
                .frame(minWidth: 28).padding(.vertical, 2).padding(.horizontal, 4)
                .background(RoundedRectangle(cornerRadius: 4).fill(.quaternary))
                .accessibilityLabel(label.map { "Exhibit \($0)" } ?? "Position \(index + 1)")
            VStack(alignment: .leading, spacing: 2) {
                Text(exhibit.name).lineLimit(1).truncationMode(.middle)
                Text(detail).font(.caption).foregroundStyle(.foundrySecondary).monospacedDigit()
            }
        }
        .padding(.vertical, 2)
    }

    private var detail: String {
        guard let scan = exhibit.scan else { return "Not scanned" }
        let pages = scan.pages == 1 ? "1 page" : "\(scan.pages) pages"
        guard let range else { return pages }
        return "\(pages) · \(range.batesRange(prefix: prefix))"
    }
}
