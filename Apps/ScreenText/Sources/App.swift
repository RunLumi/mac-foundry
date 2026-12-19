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

    /// The language name in the locale's language, such as "Japanisch" for German. The region is dropped
    /// because Vision's Vietnamese identifier uses region code VT, which names Vanuatu.
    static func displayTitle(for option: ScreenTextLanguageOption, locale: Locale) -> String {
        let parts = option.identifier.split(separator: "-")
        let language = String(parts.first ?? "")
        let script = parts.dropFirst().first { $0.count == 4 }.map { "-" + $0 } ?? ""
        for candidate in [language + script, language] {
            if let name = locale.localizedString(forIdentifier: candidate), !name.isEmpty {
                return name.capitalized(with: locale)
            }
        }
        return option.title
    }

    /// Keeps a remembered language only while Vision still offers it; "" means Auto.
    static func resolvedSelection(stored: String, available: [ScreenTextLanguageOption]) -> String {
        guard !stored.isEmpty, available.contains(where: { $0.identifier == stored }) else { return "" }
        return stored
    }
}

enum ScreenTextRecognitionError: LocalizedError, Equatable {
    case unavailable

    var errorDescription: String? {
        String(localized: "Vision could not complete local text recognition. Your source image is unchanged; try again or choose Auto.")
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
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("ScreenText for Mac") {
            OCRDesk()
                .frame(minWidth: 680, minHeight: 480)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "text.viewfinder", red: 0.199, green: 0.458, blue: 0.68))
        }
        .defaultSize(width: 860, height: 600)
        .commands { CommandMenu("ScreenText") { ScreenTextMenu() } }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

struct OCRDesk: View {
    @State private var job = UtilityJob<OCRPayload>()
    @State private var filename = ""
    @State private var text = ""
    /// The text exactly as Vision returned it; Revert restores this.
    @State private var recognizedText = ""
    /// True when the current source is a pasted screenshot rather than a file.
    @State private var sourceIsClipboard = false
    @AppStorage("ScreenText.recognitionLanguage") private var language = ""
    @State private var languageOptions: [ScreenTextLanguageOption] = []
    @State private var languageOptionsLoaded = false
    @State private var sourcePreview: NSImage?
    @State private var clipboardMessage = ""
    @State private var dropMessage = ""
    @State private var hovering = false

    private var commandState: ScreenTextCommandState {
        ScreenTextCommandState.make(
            busy: job.busy,
            hasSource: !filename.isEmpty,
            hasText: !text.isEmpty,
            isEdited: job.result != nil && text != recognizedText)
    }

    private var actions: ScreenTextActions {
        ScreenTextActions(
            state: commandState,
            open: { openImage() },
            paste: { pasteScreenshot() },
            clear: { clearWorkspace() },
            copy: { copyText() },
            save: { saveText() },
            cancel: { job.cancel() },
            joinLines: { joinLines() },
            revert: { revertText() })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle(
                    String(localized: "Image → text"),
                    subtitle: filename.isEmpty ? String(localized: "Open a screenshot or image.") : filename)
                Spacer()
                Button("Open image", systemImage: "photo") { openImage() }
                    .buttonStyle(.borderedProminent)
                    .disabled(!commandState.canOpen)
                Button("Paste screenshot", systemImage: "clipboard") { pasteScreenshot() }
                    .disabled(!commandState.canPaste)
                Button("Clear") { clearWorkspace() }
                    .disabled(!commandState.canClear)
            }
            Picker("Recognition language", selection: $language) {
                Text("Auto").tag("")
                ForEach(languageOptions) { option in
                    Text(ScreenTextLanguages.displayTitle(for: option, locale: .current)).tag(option.identifier)
                }
            }.frame(maxWidth: 280).disabled(job.busy)
                .accessibilityLabel(String(localized: "Recognition language"))
            ProductNotice(String(localized: "Control–Shift–Command–4 copies a macOS screen region. Then choose Paste screenshot. No background capture. Language applies to the next recognition. Review OCR before using it."))
            if !dropMessage.isEmpty {
                Label(dropMessage, systemImage: "exclamationmark.circle")
                    .font(.callout)
                    .foregroundStyle(.foundrySecondary)
            }
            if job.busy {
                WorkspaceEmptyState(
                    String(localized: "Reading image"),
                    systemImage: "text.viewfinder",
                    detail: String(localized: "Cancellation takes effect after the current Vision operation."))
            } else if job.result != nil {
                resultWorkspace
            } else {
                WorkspaceEmptyState(
                    String(localized: "Copy the words in any image"),
                    systemImage: "text.viewfinder",
                    detail: String(localized: "Choose a screenshot to begin."))
            }
            UtilityJobStatus(job)
        }
        .foundryWorkspace()
        .dropDestination(for: URL.self) { urls, _ in acceptDrop(urls) } isTargeted: { hovering = $0 && !job.busy }
        .overlay { if hovering { dropOutline } }
        .focusedSceneValue(\.screenTextActions, actions)
        .onChange(of: job.result) { _, value in
            if let value {
                text = value.text
                recognizedText = value.text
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
            // Keep the remembered language only when the list loaded; an empty list means Vision was unavailable.
            if !languageOptions.isEmpty {
                language = ScreenTextLanguages.resolvedSelection(stored: language, available: languageOptions)
            }
        }
        .onAppear { loadDemoIfRequested() }
        .onDisappear { clearWorkspace() }
    }

    private var dropOutline: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            .allowsHitTesting(false)
    }

    private func openImage() {
        guard commandState.canOpen, let file = UtilityPicker.files([.image]).first else { return }
        startRecognition(file)
    }

    private func pasteScreenshot() {
        guard commandState.canPaste else { return }
        let board = NSPasteboard.general, count = NSPasteboard.general.changeCount
        guard let data = board.data(forType: .png) ?? board.data(forType: .tiff),
              data.count <= 64 * 1024 * 1024, board.changeCount == count else {
            job.error = ScreenTextText.clipboardError
            return
        }
        filename = String(localized: "Clipboard image")
        sourceIsClipboard = true
        text = ""
        recognizedText = ""
        sourcePreview = nil
        clipboardMessage = ""
        dropMessage = ""
        job.error = nil
        let locale = language
        job.run(String(localized: "Recognizing pasted screenshot…")) {
            try ScreenshotOCR.recognize(data, language: locale)
        }
    }

    private func startRecognition(_ file: URL) {
        filename = file.lastPathComponent
        sourceIsClipboard = false
        text = ""
        recognizedText = ""
        sourcePreview = nil
        clipboardMessage = ""
        dropMessage = ""
        job.error = nil
        let locale = language
        job.run(String(localized: "Recognizing text locally…")) {
            try ScreenshotOCR.recognize(file, language: locale)
        }
    }

    private func copyText() {
        guard commandState.canCopy else { return }
        clipboardMessage = UtilityPicker.copy(text)
            ? ScreenTextText.copySuccess()
            : ScreenTextText.copyFailure()
    }

    private func saveText() {
        guard commandState.canSave else { return }
        let name = ScreenTextText.suggestedTextFileName(source: filename, isClipboard: sourceIsClipboard)
        guard let url = UtilityPicker.destination(name, type: .plainText) else { return }
        do { try LocalFiles.exportNew(Data(text.utf8), to: url) }
        catch { job.error = error.localizedDescription }
    }

    private func joinLines() {
        guard commandState.canJoinLines else { return }
        text = OCRTextCleanup.joinedLines(text)
        clipboardMessage = ""
    }

    private func revertText() {
        guard commandState.canRevert else { return }
        text = recognizedText
        clipboardMessage = ""
    }

    private func acceptDrop(_ urls: [URL]) -> Bool {
        guard !job.busy else { return false }
        switch ImageDrop.liveRoute(urls) {
        case .image(let file):
            startRecognition(file)
            return true
        case .refused(let message):
            dropMessage = message
            return false
        }
    }

    /// `FOUNDRY_DEMO_INPUT=<image>` recognizes a synthetic image at launch for snapshots and store screenshots (Debug only).
    private func loadDemoIfRequested() {
        #if DEBUG
        guard job.result == nil, !job.busy,
              let path = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_INPUT"] else { return }
        startRecognition(URL(fileURLWithPath: path))
        #endif
    }

    private func clearWorkspace() {
        job.cancel()
        filename = ""
        sourceIsClipboard = false
        text = ""
        recognizedText = ""
        sourcePreview = nil
        clipboardMessage = ""
        dropMessage = ""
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
                        .accessibilityLabel(String(localized: "Source image used for OCR"))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    WorkspaceEmptyState(
                        String(localized: "Preview unavailable"),
                        systemImage: "photo",
                        detail: String(localized: "The OCR text is still available for review."))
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
            if text.isEmpty {
                Text("No text recognized, or the editor is empty.").foregroundStyle(.foundrySecondary)
            }
            TextEditor(text: $text)
                .font(.system(size: 15))
                .border(.quaternary)
                .accessibilityLabel(String(localized: "Editable recognized text"))
                .onChange(of: text) { clipboardMessage = "" }
            HStack {
                Button("Copy text", systemImage: "doc.on.doc") { copyText() }
                    .buttonStyle(.borderedProminent)
                    .disabled(!commandState.canCopy)
                Button("Save text…") { saveText() }
                    .disabled(!commandState.canSave)
                Button("Join Lines", systemImage: "text.justify.left") { joinLines() }
                    .help("Join wrapped lines into paragraphs")
                    .disabled(!commandState.canJoinLines)
                Button("Revert", systemImage: "arrow.uturn.backward") { revertText() }
                    .help("Restore the text exactly as recognized")
                    .disabled(!commandState.canRevert)
                Spacer()
                Text(ScreenTextText.statsSummary(OCRTextStats.make(text)))
                    .foregroundStyle(.foundrySecondary)
                    .monospacedDigit()
            }
            if !clipboardMessage.isEmpty {
                Text(clipboardMessage)
                    .font(.caption)
                    .foregroundStyle(.foundrySecondary)
                    .accessibilityLabel(String(format: String(localized: "Status message: %@"), clipboardMessage))
            }
        }
        .padding(12)
        .frame(minWidth: 340)
    }
}
