import SwiftUI
import FoundryUI
import PDFKit

/// The selected exhibit's pages, read-only. Jumps to the page a ledger finding points at, and to find-in-exhibit hits.
struct EvidenceCanvas: View {
    @Bindable var model: BinderModel
    @Bindable var find: CanvasFindController = CanvasFindController()
    @FocusState private var fieldFocused: Bool

    var body: some View {
        Group {
            if let exhibit = model.selected {
                VStack(spacing: 0) {
                    PDFReader(document: find.document(for: exhibit.url), page: $model.focusedPage, hits: find.hits,
                              currentHit: find.search.current, jump: find.revision)
                    Divider()
                    if find.isOpen {
                        findBar(for: exhibit)
                        Divider()
                    }
                    HStack {
                        Text(exhibit.url.lastPathComponent).lineLimit(1).truncationMode(.middle)
                        Spacer()
                        if let pages = exhibit.scan?.pages {
                            Text("Page \(model.focusedPage + 1) of \(pages)").monospacedDigit()
                            if let bates = model.currentBates {
                                Text("·").accessibilityHidden(true)
                                Text(bates).monospacedDigit()
                            }
                        }
                    }
                    .font(.caption).foregroundStyle(.foundrySecondary).padding(.horizontal, 12).padding(.vertical, 6)
                }
            } else {
                ContentUnavailableView("Select an exhibit", systemImage: "doc.text.magnifyingglass",
                                       description: Text("Its pages appear here for review. Originals are never modified."))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        // Results belong to one exhibit: selecting another (or none) drops them, so stale highlights never linger.
        .onChange(of: model.selection) { _, _ in find.clearResults() }
        .onChange(of: find.revision) { _, _ in
            if let page = find.search.currentPage { model.focusedPage = page }
        }
    }

    private func findBar(for exhibit: Exhibit) -> some View {
        HStack(spacing: 8) {
            TextField("Find in exhibit", text: $find.draft)
                .textFieldStyle(.roundedBorder)
                .focused($fieldFocused)
                .accessibilityLabel("Find in exhibit")
                .onSubmit { find.submit(document: find.document(for: exhibit.url)) }
            Text(find.search.summary)
                .font(.caption).monospacedDigit().foregroundStyle(.foundrySecondary)
                .lineLimit(1)
            Button("Previous Match", systemImage: "chevron.up") { find.previous() }
                .labelStyle(.iconOnly)
                .disabled(find.search.hitPages.isEmpty)
            Button("Next Match", systemImage: "chevron.down") { find.next() }
                .labelStyle(.iconOnly)
                .disabled(find.search.hitPages.isEmpty)
            Button("Done") { find.close() }
                .keyboardShortcut(.cancelAction)
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .onExitCommand { find.close() }
        .onAppear { fieldFocused = true }
        .onChange(of: find.focusRequests) { _, _ in fieldFocused = true }
    }
}

private struct PDFReader: NSViewRepresentable {
    /// The same instance the find controller searches, so its selections belong to the document on screen.
    let document: PDFDocument?
    @Binding var page: Int
    /// Every find hit in the document, highlighted together.
    var hits: [PDFSelection] = []
    /// The hit that is current; it is selected and scrolled into view when `jump` changes.
    var currentHit: Int?
    var jump = 0

    func makeCoordinator() -> Coordinator { Coordinator(page: $page) }

    func makeNSView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.backgroundColor = .underPageBackgroundColor
        view.setAccessibilityLabel(String(localized: "Exhibit pages"))
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.pageChanged(_:)),
                                               name: .PDFViewPageChanged, object: view)
        return view
    }

    func updateNSView(_ view: PDFView, context: Context) {
        context.coordinator.page = $page
        if view.document !== document {
            view.document = document
        }
        if let document = view.document, let target = document.page(at: min(max(page, 0), document.pageCount - 1)),
           view.currentPage != target {
            view.go(to: target)
        }
        syncFindHits(in: view, coordinator: context.coordinator)
    }

    /// Highlights only change when the hits change, and the view scrolls only when `jump` changes, so scrolling
    /// by hand is never undone by a later SwiftUI update.
    private func syncFindHits(in view: PDFView, coordinator: Coordinator) {
        if coordinator.highlights != hits {
            coordinator.highlights = hits
            view.highlightedSelections = hits.isEmpty ? nil : hits
        }
        guard coordinator.jump != jump else { return }
        coordinator.jump = jump
        if let currentHit, hits.indices.contains(currentHit) {
            let selection = hits[currentHit]
            view.setCurrentSelection(selection, animate: true)
            view.go(to: selection)
        } else {
            view.setCurrentSelection(nil, animate: false)
        }
    }

    static func dismantleNSView(_ view: PDFView, coordinator: Coordinator) {
        NotificationCenter.default.removeObserver(coordinator)
    }

    @MainActor final class Coordinator: NSObject {
        var page: Binding<Int>
        var highlights: [PDFSelection] = []
        var jump = 0
        init(page: Binding<Int>) { self.page = page }
        @objc func pageChanged(_ note: Notification) {
            guard let view = note.object as? PDFView, let current = view.currentPage,
                  let index = view.document?.index(for: current), index != page.wrappedValue else { return }
            page.wrappedValue = index
        }
    }
}
