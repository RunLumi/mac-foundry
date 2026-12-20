import SwiftUI
import PDFKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

struct PDFBudgetResult: Sendable {
    let data: Data
    let originalBytes: Int
    let pages: Int
    let dpi: Int
}
enum PDFBudget {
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
                // getDrawingTransform only ever scales down, so fit the page into its own size in points and
                // scale the canvas up to the render resolution first; otherwise the page lands at 72 dpi size
                // in the middle of a larger white page.
                canvas.scaleBy(x: CGFloat(w) / width, y: CGFloat(h) / height)
                canvas.concatenate(page.getDrawingTransform(.cropBox, rect: CGRect(x: 0, y: 0, width: width, height: height),
                                                            rotate: 0, preserveAspectRatio: true))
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
    @State private var reviewedOutput = false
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
        }.foundryWorkspace().onDisappear { job.cancel() }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 8) {
            WorkspaceTitle(String(localized: "Fit a PDF to a byte limit"))
            ProductNotice(String(localized: "Creates a lossy image-only PDF. Text, links, forms, signatures, annotations, metadata and accessibility structure are not preserved. Not redaction or a fidelity copy. Inspect every page before saving."))
        }
    }

    private var fileAndBudgetControls: some View {
        HStack {
            Button("Choose PDF", systemImage: "doc", action: choosePDF).disabled(job.busy)
            Text(input?.lastPathComponent ?? String(localized: "No PDF selected")).textSelection(.enabled)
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
            PDFReadback(result: result, saved: saved, canSave: consent, reviewed: $reviewedOutput,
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
        reviewedOutput = false
        job.run(String(localized: "Rendering and encoding each page…")) {
            try PDFBudget.compress(input, limit: selectedBudget)
        }
    }

    private func invalidateOutput() {
        job.reset()
        saved = nil
        reviewedOutput = false
    }

    private func save(_ result: PDFBudgetResult) {
        guard let destination = UtilityPicker.destination(ShareReadyNaming.outputName(for: input, ext: "pdf"), type: .pdf) else { return }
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
    @Binding var reviewed: Bool
    let onSave: () -> Void
    let onReveal: () -> Void

    var body: some View {
        GroupBox(String(localized: "Output readback and page review")) {
            HStack(alignment: .top, spacing: 14) {
                outputDetails
                Divider()
                pagePreview
            }
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var outputDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Int64(result.data.count), format: .byteCount(style: .file))
                .font(.largeTitle).monospacedDigit()
            Text(ShareReadyText.pdfReadback(pages: result.pages, dpi: result.dpi))
            Text(ShareReadyText.pdfOriginal(bytes: result.originalBytes))
            Toggle("I reviewed every page.", isOn: $reviewed)
                .disabled(!canSave)
                .help(String(localized: "Scroll through the full preview before saving."))
            Button("Save image-only PDF…", action: onSave)
                .buttonStyle(.borderedProminent)
                .disabled(!canSave || !reviewed)
            if saved != nil { Button("Reveal saved PDF", action: onReveal) }
        }
        .frame(width: 230, alignment: .leading)
    }

    private var pagePreview: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Read-only page preview").font(.headline)
            Text("Scroll through all pages. Visual review does not verify text, accessibility, or original fidelity.")
                .font(.callout).foregroundStyle(.foundrySecondary)
            PDFOutputPreview(data: result.data)
                .accessibilityLabel(String(localized: "Read-only page preview"))
                .frame(minWidth: 280, minHeight: 180, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
