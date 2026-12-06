import SwiftUI
import AppKit
import ImageIO
import Vision
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private enum ScreenshotOCR {
    static func recognize(_ url: URL, language: String) throws -> String {
        try recognize(try BatchFiles.readBounded(url, maximum: 64 * 1024 * 1024), language: language)
    }
    static func recognize(_ bytes: Data, language: String) throws -> String {
        guard bytes.count <= 64 * 1024 * 1024 else { throw UtilityError.invalid("Image exceeds 64 MiB.") }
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
        if language.isEmpty { request.automaticallyDetectsLanguage = true }
        else {
            guard try request.supportedRecognitionLanguages().contains(language) else {
                throw UtilityError.invalid("Language unavailable on this macOS version. Try Auto.")
            }
            request.recognitionLanguages = [language]
        }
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
    @State private var language = ""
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
                    let locale = language
                    job.run("Recognizing text locally…") { try ScreenshotOCR.recognize(file, language: locale) }
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(job.busy)
                Button("Paste screenshot", systemImage: "clipboard") {
                    let board = NSPasteboard.general, count = NSPasteboard.general.changeCount
                    guard let data = board.data(forType: .png) ?? board.data(forType: .tiff),
                          data.count <= 64 * 1024 * 1024, board.changeCount == count else {
                        job.error = "No stable PNG or TIFF image under 64 MiB in clipboard."; return
                    }
                    filename = "Clipboard image"; text = ""
                    let locale = language
                    job.run("Recognizing pasted screenshot…") { try ScreenshotOCR.recognize(data, language: locale) }
                }.keyboardShortcut("v", modifiers: [.command, .shift]).disabled(job.busy)
                Button("Clear") { filename = ""; text = ""; job.reset() }.disabled(job.busy)
            }
            Picker("Recognition language", selection: $language) {
                Text("Auto").tag(""); Text("English").tag("en-US"); Text("Vietnamese").tag("vi-VN")
                Text("Japanese").tag("ja-JP"); Text("Simplified Chinese").tag("zh-Hans")
                Text("French").tag("fr-FR"); Text("German").tag("de-DE"); Text("Spanish").tag("es-ES")
            }.frame(maxWidth: 280).disabled(job.busy)
            ProductNotice("Control–Shift–Command–4 copies a macOS screen region. Then choose Paste screenshot. No background capture. Language applies to the next recognition. Review OCR before using it.")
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
