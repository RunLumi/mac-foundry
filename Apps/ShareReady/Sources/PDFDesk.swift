import SwiftUI
import PDFKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private struct PDFBudgetResult: Sendable {
    let data: Data
    let originalBytes: Int
    let pages: Int
    let dpi: Int
}
private enum PDFBudget {
    static func compress(_ url: URL, limit: Int) throws -> PDFBudgetResult {
        let input = try BatchFiles.readBounded(url, maximum: 64 * 1024 * 1024)
        guard let provider = CGDataProvider(data: input as CFData),
              let source = CGPDFDocument(provider), !source.isEncrypted,
              (1...30).contains(source.numberOfPages) else {
            throw UtilityError.invalid("Choose an unencrypted PDF of 1–30 pages and at most 64 MiB.")
        }
        for dpi in [144, 110, 84, 60] {
            try Task.checkCancellation()
            let buffer = NSMutableData()
            guard let consumer = CGDataConsumer(data: buffer as CFMutableData),
                  let output = CGContext(consumer: consumer, mediaBox: nil, nil) else {
                throw UtilityError.invalid("Could not start PDF export.")
            }
            var complete = true
            for i in 1...source.numberOfPages {
                if Task.isCancelled { output.closePDF(); throw CancellationError() }
                guard let page = source.page(at: i) else { complete = false; break }
                let box = page.getBoxRect(.cropBox)
                let rotation = abs(page.rotationAngle) % 180
                let width = rotation == 90 ? box.height : box.width
                let height = rotation == 90 ? box.width : box.height
                guard width.isFinite, height.isFinite, width > 0, height > 0, width <= 6000, height <= 6000 else {
                    complete = false; break
                }
                let scale = min(CGFloat(dpi) / 72, 2400 / max(width, height))
                let w = max(1, Int(width * scale)), h = max(1, Int(height * scale))
                let rect = CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h))
                guard let canvas = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
                    complete = false; break
                }
                canvas.setFillColor(CGColor(gray: 1, alpha: 1)); canvas.fill(rect)
                canvas.concatenate(page.getDrawingTransform(.cropBox, rect: rect, rotate: 0, preserveAspectRatio: true))
                canvas.drawPDFPage(page)
                guard let rendered = canvas.makeImage() else { complete = false; break }
                let jpeg = NSMutableData()
                guard let writer = CGImageDestinationCreateWithData(jpeg, UTType.jpeg.identifier as CFString, 1, nil) else {
                    complete = false; break
                }
                CGImageDestinationAddImage(writer, rendered, [kCGImageDestinationLossyCompressionQuality: 0.52] as CFDictionary)
                guard CGImageDestinationFinalize(writer),
                    let imageSource = CGImageSourceCreateWithData(jpeg as CFData, nil),
                    let image = CGImageSourceCreateImageAtIndex(imageSource, 0, nil) else { complete = false; break }
                var pageBox = CGRect(x: 0, y: 0, width: width, height: height)
                let boxData = Data(bytes: &pageBox, count: MemoryLayout<CGRect>.size)
                output.beginPDFPage([kCGPDFContextMediaBox as String: boxData] as CFDictionary)
                output.draw(image, in: pageBox)
                output.endPDFPage()
                if buffer.length > limit + 1_000_000 { complete = false; break }
            }
            output.closePDF()
            let data = buffer as Data
            if complete, data.count <= limit,
               let checkProvider = CGDataProvider(data: data as CFData), let check = CGPDFDocument(checkProvider),
               check.numberOfPages == source.numberOfPages {
                return PDFBudgetResult(data: data, originalBytes: input.count, pages: check.numberOfPages, dpi: dpi)
            }
        }
        throw UtilityError.invalid("Could not fit all pages into the chosen byte budget. Try a larger limit.")
    }
}
struct PDFDesk: View {
    @State private var job = UtilityJob<PDFBudgetResult>()
    @State private var input: URL?
    @State private var budget = 2_000_000
    @State private var consent = false
    @State private var saved: URL?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            heading
            fileAndBudgetControls
            fidelityConsent
            compressButton
            outputReadback
            Spacer()
            UtilityJobStatus(job)
        }.padding(20).onDisappear { job.cancel() }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Fit a PDF to a byte limit").font(.title2.weight(.semibold))
            ProductNotice("Creates a lossy image-only PDF. Text selection, links, forms, signatures, annotations and accessibility structure may be lost. Not redaction, not suitable for records requiring original fidelity.")
        }
    }

    private var fileAndBudgetControls: some View {
        HStack {
            Button("Choose PDF", systemImage: "doc", action: choosePDF).disabled(job.busy)
            Text(input?.lastPathComponent ?? "No PDF selected").textSelection(.enabled)
            Spacer()
            budgetPicker
        }
    }

    private var budgetPicker: some View {
        Picker("Limit", selection: $budget) {
            Text("500 KB").tag(500_000)
            Text("2 MB").tag(2_000_000)
            Text("5 MB").tag(5_000_000)
            Text("10 MB").tag(10_000_000)
        }
        .fixedSize()
        .disabled(job.busy)
        .onChange(of: budget) { _, _ in invalidateOutput() }
    }

    private var fidelityConsent: some View {
        Toggle("I accept an image-only derivative and will check every page.", isOn: $consent)
            .disabled(job.busy)
    }

    private var compressButton: some View {
        Button("Compress PDF", action: startCompression)
            .buttonStyle(.borderedProminent)
            .disabled(input == nil || !consent || job.busy)
    }

    @ViewBuilder private var outputReadback: some View {
        if let result = job.result {
            PDFReadback(result: result, saved: saved, canSave: consent,
                        onSave: { save(result) }, onReveal: revealSavedPDF)
        }
    }

    private func choosePDF() {
        guard let url = UtilityPicker.files([.pdf]).first else { return }
        input = url
        invalidateOutput()
        consent = false
    }

    private func startCompression() {
        guard let input else { return }
        let selectedBudget = budget
        saved = nil
        job.run("Rendering and encoding each page…") {
            try PDFBudget.compress(input, limit: selectedBudget)
        }
    }

    private func invalidateOutput() {
        job.reset()
        saved = nil
    }

    private func save(_ result: PDFBudgetResult) {
        guard let destination = UtilityPicker.destination("ShareReady-raster.pdf", type: .pdf) else { return }
        do { try LocalFiles.exportNew(result.data, to: destination); saved = destination }
        catch { job.error = error.localizedDescription }
    }

    private func revealSavedPDF() {
        guard let saved else { return }
        UtilityPicker.reveal(saved)
    }
}

private struct PDFReadback: View {
    let result: PDFBudgetResult
    let saved: URL?
    let canSave: Bool
    let onSave: () -> Void
    let onReveal: () -> Void

    var body: some View {
        GroupBox("Output readback") {
            VStack(alignment: .leading, spacing: 8) {
                Text(Int64(result.data.count), format: .byteCount(style: .file)).font(.largeTitle).monospacedDigit()
                Text("\(result.pages) pages · render target \(result.dpi) dpi (large pages capped)")
                Text("Original: \(result.originalBytes.formatted(.byteCount(style: .file))) · within selected byte limit")
                Button("Save image-only PDF…", action: onSave).disabled(!canSave)
                if saved != nil { Button("Reveal PDF for review", action: onReveal) }
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
