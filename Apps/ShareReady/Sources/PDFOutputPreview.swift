import AppKit
import PDFKit
import SwiftUI

/// A native, read-only continuous page view for the generated image-only PDF.
struct PDFOutputPreview: NSViewRepresentable {
    let data: Data

    func makeCoordinator() -> Coordinator {
        Coordinator(data: data)
    }

    func makeNSView(context: Context) -> PDFView {
        let view = PDFView(frame: .zero)
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.displaysPageBreaks = true
        view.backgroundColor = .windowBackgroundColor
        view.autoScales = true
        view.document = PDFDocument(data: data)
        return view
    }

    func updateNSView(_ view: PDFView, context: Context) {
        guard context.coordinator.data != data else { return }
        context.coordinator.data = data
        view.document = PDFDocument(data: data)
        view.autoScales = true
    }

    @MainActor
    final class Coordinator {
        var data: Data

        init(data: Data) {
            self.data = data
        }
    }
}
