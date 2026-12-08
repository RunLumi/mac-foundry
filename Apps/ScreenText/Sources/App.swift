import SwiftUI
import AppKit
import ImageIO
import Vision
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

struct ScreenTextLanguageOption: Identifiable, Sendable, Equatable {
    let title: String
    let identifier: String
    var id: String { identifier }
}

enum ScreenTextLanguages {
    static let choices = [
        ScreenTextLanguageOption(title: "English", identifier: "en-US"),
        ScreenTextLanguageOption(title: "Vietnamese", identifier: "vi-VT"),
        ScreenTextLanguageOption(title: "Japanese", identifier: "ja-JP"),
        ScreenTextLanguageOption(title: "Simplified Chinese", identifier: "zh-Hans"),
        ScreenTextLanguageOption(title: "French", identifier: "fr-FR"),
        ScreenTextLanguageOption(title: "German", identifier: "de-DE"),
        ScreenTextLanguageOption(title: "Spanish", identifier: "es-ES")
    ]

    static func available(from supportedIdentifiers: [String]) -> [ScreenTextLanguageOption] {
        let supported = Set(supportedIdentifiers)
        return choices.filter { supported.contains($0.identifier) }
    }
}

enum ScreenTextRecognitionError: LocalizedError, Equatable {
    case unavailable

    var errorDescription: String? {
        "Vision could not complete local text recognition. Your source image is unchanged; try again or choose Auto."
    }
}

struct OCRPayload: Sendable, Equatable {
    let text: String
    let previewJPEG: Data
}

enum ScreenshotOCR {
    static func supportedRecognitionLanguages() throws -> [String] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        return try request.supportedRecognitionLanguages()
    }

    static func recognize(_ url: URL, language: String) throws -> OCRPayload {
        try recognize(try BatchFiles.readBounded(url, maximum: 64 * 1024 * 1024), language: language)
    }
    static func recognize(_ bytes: Data, language: String) throws -> OCRPayload {
        guard bytes.count <= 64 * 1024 * 1024 else { throw UtilityError.invalid("Image exceeds 64 MiB.") }
        guard let source = CGImageSourceCreateWithData(bytes as CFData, nil),
              CGImageSourceGetCount(source) == 1,
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let w = props[kCGImagePropertyPixelWidth] as? Int,
              let h = props[kCGImagePropertyPixelHeight] as? Int,
              w > 0, h > 0, w <= 40_000_000 / h else {
            throw UtilityError.invalid("Select a supported still image of at most 40 megapixels.")
        }
        let text = try recognizeText(source, language: language)
        try Task.checkCancellation()
        let previewData = try previewJPEG(from: source)
        try Task.checkCancellation()
        return OCRPayload(text: text, previewJPEG: previewData)
    }

    static func previewJPEG(from bytes: Data) throws -> Data {
        guard bytes.count <= 64 * 1024 * 1024,
              let source = CGImageSourceCreateWithData(bytes as CFData, nil),
              CGImageSourceGetCount(source) == 1,
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = props[kCGImagePropertyPixelWidth] as? Int,
              let height = props[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0, width <= 40_000_000 / height else {
            throw UtilityError.invalid("Select a supported still image of at most 40 megapixels.")
        }
        return try previewJPEG(from: source)
    }

    private static func previewJPEG(from source: CGImageSource) throws -> Data {
        guard let preview = CGImageSourceCreateThumbnailAtIndex(source, 0, [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 1600
        ] as CFDictionary) else { throw UtilityError.invalid("Could not prepare the source preview.") }
        let previewData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(previewData, UTType.jpeg.identifier as CFString, 1, nil) else {
            throw UtilityError.invalid("Could not encode the source preview.")
        }
        CGImageDestinationAddImage(destination, preview, [kCGImageDestinationLossyCompressionQuality: 0.78] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { throw UtilityError.invalid("Could not encode the source preview.") }
        return previewData as Data
    }

    private static func recognizeText(_ source: CGImageSource, language: String) throws -> String {
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 4096
        ] as CFDictionary) else { throw UtilityError.invalid("Could not decode the source image.") }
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
        do {
            try VNImageRequestHandler(cgImage: image).perform([request])
        } catch {
            try Task.checkCancellation()
            throw ScreenTextRecognitionError.unavailable
        }
        try Task.checkCancellation()
        return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
    }
}
@main struct ScreenTextApp: App {
    var body: some Scene { WindowGroup { OCRDesk().frame(minWidth: 680, minHeight: 480).foundryDebugHooks() }.defaultSize(width: 860, height: 600) }
}
struct OCRDesk: View {
    @State private var job = UtilityJob<OCRPayload>()
    @State private var filename = ""
    @State private var text = ""
    @State private var language = ""
    @State private var languageOptions: [ScreenTextLanguageOption] = []
    @State private var languageOptionsLoaded = false
    @State private var sourcePreview: NSImage?
    @State private var clipboardMessage = ""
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
                    filename = file.lastPathComponent; text = ""; sourcePreview = nil; clipboardMessage = ""
                    let locale = language
                    job.run("Recognizing text locally…") { try ScreenshotOCR.recognize(file, language: locale) }
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(job.busy)
                Button("Paste screenshot", systemImage: "clipboard") {
                    let board = NSPasteboard.general, count = NSPasteboard.general.changeCount
                    guard let data = board.data(forType: .png) ?? board.data(forType: .tiff),
                          data.count <= 64 * 1024 * 1024, board.changeCount == count else {
                        job.error = "No stable PNG or TIFF image under 64 MiB in clipboard."; return
                    }
                    filename = "Clipboard image"; text = ""; sourcePreview = nil; clipboardMessage = ""
                    let locale = language
                    job.run("Recognizing pasted screenshot…") { try ScreenshotOCR.recognize(data, language: locale) }
                }.keyboardShortcut("v", modifiers: [.command, .shift]).disabled(job.busy)
                Button("Clear") { filename = ""; text = ""; sourcePreview = nil; clipboardMessage = ""; job.reset() }.disabled(job.busy)
            }
            Picker("Recognition language", selection: $language) {
                Text("Auto").tag("")
                ForEach(languageOptions) { option in
                    Text(option.title).tag(option.identifier)
                }
            }.frame(maxWidth: 280).disabled(job.busy)
            ProductNotice("Control–Shift–Command–4 copies a macOS screen region. Then choose Paste screenshot. No background capture. Language applies to the next recognition. Review OCR before using it.")
            if job.busy {
                ContentUnavailableView("Reading image", systemImage: "text.viewfinder", description: Text("Cancellation takes effect after the current Vision operation."))
            } else if job.result != nil {
                resultWorkspace
            } else { ContentUnavailableView("Copy the words in any image", systemImage: "text.viewfinder", description: Text("Choose a screenshot to begin.")) }
            UtilityJobStatus(job)
        }.padding(20).onChange(of: job.result) { _, value in
            if let value {
                text = value.text
                sourcePreview = NSImage(data: value.previewJPEG)
            } else {
                sourcePreview = nil
            }
        }
        .task {
            guard !languageOptionsLoaded else { return }
            languageOptionsLoaded = true
            let supported = await Task.detached(priority: .utility) {
                (try? ScreenshotOCR.supportedRecognitionLanguages()) ?? []
            }.value
            languageOptions = ScreenTextLanguages.available(from: supported)
        }
        .onDisappear { clearWorkspace() }
    }

    private func clearWorkspace() {
        job.cancel()
        filename = ""
        text = ""
        sourcePreview = nil
        clipboardMessage = ""
        job.reset()
    }

    private var resultWorkspace: some View {
        HSplitView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Source image").font(.headline)
                if let sourcePreview {
                    Image(nsImage: sourcePreview)
                        .resizable()
                        .scaledToFit()
                        .accessibilityLabel("Source image used for OCR")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ContentUnavailableView("Preview unavailable", systemImage: "photo", description: Text("The OCR text is still available for review."))
                }
            }
            .padding(12)
            .frame(minWidth: 220, idealWidth: 300)
            textWorkspace
        }
    }

    private var textWorkspace: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recognized text").font(.headline)
            if text.isEmpty { Text("No text recognized, or the editor is empty.").foregroundStyle(.secondary) }
            TextEditor(text: $text).font(.system(size: 15)).border(.quaternary).accessibilityLabel("Editable recognized text")
                .onChange(of: text) { clipboardMessage = "" }
            HStack {
                Button("Copy text", systemImage: "doc.on.doc") {
                    clipboardMessage = UtilityPicker.copy(text)
                        ? "Copied recognized text."
                        : "Copy failed; recognized text remains available here."
                }.buttonStyle(.borderedProminent)
                Button("Save text…") {
                    guard let url = UtilityPicker.destination("ScreenText.txt", type: .plainText) else { return }
                    do { try LocalFiles.exportNew(Data(text.utf8), to: url) } catch { job.error = error.localizedDescription }
                }
                Spacer()
                Text("\(text.count) characters").foregroundStyle(.secondary)
            }.disabled(text.isEmpty)
            if !clipboardMessage.isEmpty {
                Text(clipboardMessage).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(minWidth: 340)
    }
}
