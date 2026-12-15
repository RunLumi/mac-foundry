import SwiftUI
import FoundryUI
import PDFKit

/// The selected exhibit's pages, read-only. Jumps to the page a ledger finding points at.
struct EvidenceCanvas: View {
    @Bindable var model: BinderModel

    var body: some View {
        if let exhibit = model.selected {
            VStack(spacing: 0) {
                PDFReader(url: exhibit.url, page: $model.focusedPage)
                Divider()
                HStack {
                    Text(exhibit.url.lastPathComponent).lineLimit(1).truncationMode(.middle)
                    Spacer()
                    if let pages = exhibit.scan?.pages {
                        Text("Page \(model.focusedPage + 1) of \(pages)").monospacedDigit()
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
}

private struct PDFReader: NSViewRepresentable {
    let url: URL
    @Binding var page: Int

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
        if view.document?.documentURL != url {
            view.document = PDFDocument(url: url)
        }
        guard let document = view.document, let target = document.page(at: min(max(page, 0), document.pageCount - 1)),
              view.currentPage != target else { return }
        view.go(to: target)
    }

    static func dismantleNSView(_ view: PDFView, coordinator: Coordinator) {
        NotificationCenter.default.removeObserver(coordinator)
    }

    @MainActor final class Coordinator: NSObject {
        var page: Binding<Int>
        init(page: Binding<Int>) { self.page = page }
        @objc func pageChanged(_ note: Notification) {
            guard let view = note.object as? PDFView, let current = view.currentPage,
                  let index = view.document?.index(for: current), index != page.wrappedValue else { return }
            page.wrappedValue = index
        }
    }
}
