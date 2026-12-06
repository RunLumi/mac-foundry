import SwiftUI
import AppKit
import ImageIO
import Vision
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private enum ScreenshotOCR {
    static func recognize(_ url: URL) throws -> String {
        let bytes = try BatchFiles.readBounded(url, maximum: 64 * 1024 * 1024)
        guard let source = CGImageSourceCreateWithData(bytes as CFData, nil),
              CGImageSourceGetCount(source) == 1,
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let w = props[kCGImagePropertyPixelWidth] as? Int,
              let h = props[kCGImagePropertyPixelHeight] as? Int,
              w > 0, h > 0, w <= 40_000_000 / h,
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 4096
              ] as CFDictionary) else {
            throw UtilityError.invalid("Select a supported still image of at most 40 megapixels.")
        }
        try Task.checkCancellation()
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true
        try VNImageRequestHandler(cgImage: image).perform([request])
        try Task.checkCancellation()
        return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
    }
}
@main struct ScreenTextApp: App {
    var body: some Scene { WindowGroup { OCRDesk().frame(minWidth: 680, minHeight: 480) }.defaultSize(width: 860, height: 600) }
}
struct OCRDesk: View {
    @State private var job = UtilityJob<String>()
    @State private var filename = ""
    @State private var text = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Image → text").font(.title2.weight(.semibold))
                    Text(filename.isEmpty ? "Open a screenshot or image." : filename).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Open image", systemImage: "photo") {
                    guard let file = UtilityPicker.files([.image]).first else { return }
                    filename = file.lastPathComponent; text = ""
                    job.run("Recognizing text locally…") { try ScreenshotOCR.recognize(file) }
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(job.busy)
            }
            ProductNotice("Use macOS screenshot shortcuts to capture a region, then choose the saved image. OCR can make mistakes; review the output. Nothing is uploaded.")
            if job.busy {
                ContentUnavailableView("Reading image", systemImage: "text.viewfinder", description: Text("Cancellation takes effect after the current Vision operation."))
            } else if job.result != nil {
                if text.isEmpty { Text("No text recognized, or the editor is empty.").foregroundStyle(.secondary) }
                TextEditor(text: $text).font(.system(size: 15)).border(.quaternary).accessibilityLabel("Editable recognized text")
                HStack {
                    Button("Copy text", systemImage: "doc.on.doc") { UtilityPicker.copy(text) }.buttonStyle(.borderedProminent)
                    Button("Save text…") {
                        guard let url = UtilityPicker.destination("ScreenText.txt", type: .plainText) else { return }
                        do { try LocalFiles.exportNew(Data(text.utf8), to: url) } catch { job.error = error.localizedDescription }
                    }
                    Spacer()
                    Text("\(text.count) characters").foregroundStyle(.secondary)
                }.disabled(text.isEmpty)
            } else { ContentUnavailableView("Copy the words in any image", systemImage: "text.viewfinder", description: Text("Choose a screenshot to begin.")) }
            UtilityJobStatus(job)
        }.padding(20).onChange(of: job.result) { _, value in if let value { text = value } }
            .onDisappear { job.cancel() }
    }
}
