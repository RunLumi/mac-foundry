import FoundryCore
import AppKit
import SwiftUI
import UniformTypeIdentifiers
import FoundryDocuments
import FoundryUI

struct MaskWorkspace: View {
    @State private var model: MaskLabModel
    @State private var importing = false
    @State private var drag: CGRect?

    init(model: MaskLabModel = MaskLabModel()) { _model = State(initialValue: model) }

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 12) {
            Text("Visual masking lab").font(.largeTitle.bold())
            ProductNotice(String(localized: "Experimental image-only PDF. Manually mark all sensitive pixels; no guarantee all sensitive content was found. Text, forms, links and signatures are lost. Inspect the exported file independently before disclosure."))
            HStack {
                Button("Open source PDF", systemImage: "folder") { importing = true }.disabled(model.busy)
                Spacer()
                Button("Previous", systemImage: "chevron.left") { model.show(model.index - 1) }.disabled(!model.canGoBack)
                Text(model.pageLabel).monospacedDigit()
                Button("Next", systemImage: "chevron.right") { model.show(model.index + 1) }.disabled(!model.canGoForward)
            }
            if let image = model.image {
                GeometryReader { geo in
                    let aspect = image.size.width / max(image.size.height, 1)
                    let width = min(geo.size.width, geo.size.height * aspect)
                    let height = width / max(aspect, 0.001)
                    ZStack {
                        Image(nsImage: image).resizable().frame(width: width, height: height)
                        ForEach(model.currentMasks) { mask in
                            Rectangle().fill(.black)
                                .frame(width: mask.width * width, height: mask.height * height)
                                .position(x: (mask.x + mask.width / 2) * width, y: (mask.y + mask.height / 2) * height)
                        }
                        if let drag {
                            Rectangle().fill(.black.opacity(0.75))
                                .frame(width: drag.width, height: drag.height)
                                .position(x: drag.midX, y: drag.midY)
                        }
                    }
                    .frame(width: width, height: height)
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 3, coordinateSpace: .local)
                        .onChanged { value in
                            drag = model.dragPreview(from: value.startLocation, to: value.location, width: width, height: height) ?? drag
                        }.onEnded { value in
                            defer { drag = nil }
                            model.addMask(from: value.startLocation, to: value.location, width: width, height: height)
                        })
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }.background(.black.opacity(0.12))
            } else {
                ContentUnavailableView("Select a PDF", systemImage: "eye.slash", description: Text("Up to 100 pages and 80 MB. Drag across a sensitive area to mark it for destructive pixel masking."))
                    .frame(maxHeight: .infinity)
            }
            if model.busy { ProgressView("Working locally…"); Button("Cancel") { model.cancel() } }
            HStack {
                Text(model.maskSummary)
                    .foregroundStyle(.foundrySecondary)
                Spacer()
                Button("Undo last mask") { model.undoLastMask() }.disabled(!model.canEditMasks)
                Button("Clear page masks") { model.clearPageMasks() }.disabled(!model.canEditMasks)
            }
            Toggle("I have inspected all pages, checked every mask and understand the export must be reviewed again.", isOn: $model.reviewed)
                .disabled(!model.canConfirmReview)
            HStack {
                Spacer()
                Button("Export image-only PDF", systemImage: "square.and.arrow.up") { model.export() }
                    .buttonStyle(.borderedProminent)
                    .disabled(!model.canExport)
            }
        }.padding(20)
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf]) { result in
            model.importFinished(result)
        }
        .fileExporter(isPresented: $model.exporting, document: model.output, contentType: .pdf, defaultFilename: "Masked-REVIEW-REQUIRED.pdf") { result in
            model.exportFinished(result)
        }
        .alert("Visual masking", isPresented: $model.errorShown) {
            Button("OK") { model.error = nil }
        } message: { Text(model.error ?? "") }
        .onDisappear { model.cancel() }
    }
}
