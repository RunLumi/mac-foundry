import FoundryCore
import AppKit
import SwiftUI
import UniformTypeIdentifiers
import FoundryDocuments
import FoundryUI

struct MaskWorkspace: View {
    @State private var engine = RasterMaskEngine()
    @State private var pageCount = 0
    @State private var index = 0
    @State private var image: NSImage?
    @State private var masks: [Int: [MaskRegion]] = [:]
    @State private var importing = false
    @State private var exporting = false
    @State private var output: ExportDocument?
    @State private var busy = false
    @State private var reviewed = false
    @State private var error: String?
    @State private var task: Task<Void, Never>?
    @State private var visited: Set<Int> = []
    @State private var drag: CGRect?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Visual masking lab").font(.largeTitle.bold())
            ProductNotice("Experimental image-only PDF. Manually mark all sensitive pixels; no guarantee all sensitive content was found. Text, forms, links and signatures are lost. Inspect the exported file independently before disclosure.")
            HStack {
                Button("Open source PDF", systemImage: "folder") { importing = true }.disabled(busy)
                Spacer()
                Button("Previous", systemImage: "chevron.left") { show(index - 1) }.disabled(busy || index <= 0)
                Text(pageCount == 0 ? "No document" : "Page \(index + 1) of \(pageCount)").monospacedDigit()
                Button("Next", systemImage: "chevron.right") { show(index + 1) }.disabled(busy || index + 1 >= pageCount)
            }
            if let image {
                GeometryReader { geo in
                    let aspect = image.size.width / max(image.size.height, 1)
                    let width = min(geo.size.width, geo.size.height * aspect)
                    let height = width / max(aspect, 0.001)
                    ZStack {
                        Image(nsImage: image).resizable().frame(width: width, height: height)
                        ForEach(masks[index] ?? []) { mask in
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
                            guard !busy else { return }
                            drag = clipped(value.startLocation, value.location, width, height)
                        }.onEnded { value in
                            defer { drag = nil }
                            guard !busy, width > 0, height > 0 else { return }
                            let rect = clipped(value.startLocation, value.location, width, height)
                            guard rect.width >= 3, rect.height >= 3 else { return }
                            let region = MaskRegion(x: rect.minX / width, y: rect.minY / height, width: rect.width / width, height: rect.height / height)
                            guard region.valid else { return }
                            masks[index, default: []].append(region); reviewed = false
                        })
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }.background(.black.opacity(0.12))
            } else {
                ContentUnavailableView("Select a PDF", systemImage: "eye.slash", description: Text("Up to 100 pages and 80 MB. Drag across a sensitive area to mark it for destructive pixel masking."))
                    .frame(maxHeight: .infinity)
            }
            if busy { ProgressView("Working locally…"); Button("Cancel") { task?.cancel() } }
            HStack {
                Text("\(counted(masks[index]?.count ?? 0, "mask")) on page • \(visited.count)/\(pageCount) pages viewed")
                    .foregroundStyle(.foundrySecondary)
                Spacer()
                Button("Undo last mask") {
                    if var current = masks[index], !current.isEmpty { current.removeLast(); masks[index] = current; reviewed = false }
                }.disabled(busy || (masks[index]?.isEmpty ?? true))
                Button("Clear page masks") { masks[index] = []; reviewed = false }.disabled(busy || (masks[index]?.isEmpty ?? true))
            }
            Toggle("I have inspected all pages, checked every mask and understand the export must be reviewed again.", isOn: $reviewed)
                .disabled(busy || pageCount == 0 || visited.count != pageCount)
            HStack {
                Spacer()
                Button("Export image-only PDF", systemImage: "square.and.arrow.up") { export() }
                    .buttonStyle(.borderedProminent)
                    .disabled(busy || !reviewed || visited.count != pageCount || masks.values.allSatisfy(\.isEmpty))
            }
        }.padding(20)
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf]) { result in
            do { load(try result.get()) } catch { self.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $exporting, document: output, contentType: .pdf, defaultFilename: "Masked-REVIEW-REQUIRED") { result in
            if case .failure(let failure) = result { error = failure.localizedDescription }
            output = nil
        }
        .alert("Visual masking", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
        .onDisappear { task?.cancel() }
    }

    private func clipped(_ a: CGPoint, _ b: CGPoint, _ w: CGFloat, _ h: CGFloat) -> CGRect {
        let x0 = max(0, min(w, min(a.x, b.x))), x1 = max(0, min(w, max(a.x, b.x)))
        let y0 = max(0, min(h, min(a.y, b.y))), y1 = max(0, min(h, max(a.y, b.y)))
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }
    private func load(_ url: URL) {
        guard !busy else { return }
        image = nil; pageCount = 0; masks = [:]; visited = []; index = 0; reviewed = false; busy = true
        task = Task {
            defer { busy = false }
            do {
                let count = try await engine.open(url)
                let data = try await engine.preview(page: 0)
                try Task.checkCancellation()
                guard let preview = NSImage(data: data) else { throw ReportError.cannotCreate }
                image = preview; pageCount = count; visited.insert(0)
            } catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
    private func show(_ next: Int) {
        guard !busy, (0..<pageCount).contains(next) else { return }
        busy = true
        task = Task {
            defer { busy = false }
            do {
                let data = try await engine.preview(page: next)
                try Task.checkCancellation()
                guard let preview = NSImage(data: data) else { throw ReportError.cannotCreate }
                index = next; image = preview; visited.insert(next)
            } catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
    private func export() {
        busy = true
        let selected = masks
        task = Task {
            defer { busy = false }
            do {
                let data = try await engine.export(masks: selected)
                try Task.checkCancellation()
                output = ExportDocument(data: data); exporting = true
            } catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
}
