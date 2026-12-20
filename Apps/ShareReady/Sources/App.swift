import SwiftUI
import AppKit
import ImageIO
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private struct CompressedImage: Sendable {
    let data: Data
    let sourceBytes: Int
    let width: Int
    let height: Int
    let budget: Int
}
private enum ImageBudget {
    static func compress(_ url: URL, limit: Int) throws -> CompressedImage {
        let input = try BatchFiles.readBounded(url, maximum: 64 * 1024 * 1024)
        guard let source = CGImageSourceCreateWithData(input as CFData, nil),
            CGImageSourceGetCount(source) == 1,
            let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
            let w = props[kCGImagePropertyPixelWidth] as? Int,
            let h = props[kCGImagePropertyPixelHeight] as? Int,
            w > 0, h > 0, w <= 40_000_000 / h else {
            throw UtilityError.invalid("Use a supported single still image of at most 40 megapixels.")
        }
        var dimension = min(4096, max(w, h))
        while dimension >= 1 {
            try Task.checkCancellation()
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: dimension
            ]
            guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
                let canvas = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                    bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
                throw UtilityError.invalid("Cannot decode this image.")
            }
            let rect = CGRect(x: 0, y: 0, width: CGFloat(image.width), height: CGFloat(image.height))
            canvas.setFillColor(CGColor(gray: 1, alpha: 1)); canvas.fill(rect); canvas.draw(image, in: rect)
            guard let flattened = canvas.makeImage() else { throw UtilityError.invalid("Cannot render the image.") }
            var low = 0.10, high = 0.95
            var best: Data?
            for _ in 0..<9 {
                try Task.checkCancellation()
                let quality = (low + high) / 2
                let buffer = NSMutableData()
                guard let writer = CGImageDestinationCreateWithData(buffer, UTType.jpeg.identifier as CFString, 1, nil) else {
                    throw UtilityError.invalid("JPEG encoder is unavailable.")
                }
                CGImageDestinationAddImage(writer, flattened, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
                guard CGImageDestinationFinalize(writer) else { throw UtilityError.invalid("JPEG encoding failed.") }
                if buffer.length <= limit { best = buffer as Data; low = quality } else { high = quality }
            }
            if let data = best, data.count <= limit,
                let check = CGImageSourceCreateWithData(data as CFData, nil),
                CGImageSourceCreateImageAtIndex(check, 0, nil) != nil {
                return CompressedImage(data: data, sourceBytes: input.count, width: image.width, height: image.height, budget: limit)
            }
            if dimension == 1 { break }
            dimension = max(1, dimension * 3 / 4)
        }
        throw UtilityError.invalid("Could not satisfy the chosen byte budget.")
    }
}
@main struct ShareReadyApp: App {
    @State private var selectedTab: ShareReadyTab = .image
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("ShareReady for Mac") {
            ShareReadyWorkspace(selectedTab: $selectedTab)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "arrow.down.right.and.arrow.up.left", red: 0.76, green: 0.283, blue: 0.183))
        }
        .defaultSize(width: 880, height: 620)
        .commands { CommandMenu("ShareReady") { ShareReadyMenu(selectedTab: $selectedTab) } }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

private struct ShareReadyWorkspace: View {
    @Binding var selectedTab: ShareReadyTab
    @AppStorage("com.runlumi.shareready.interrupted-preview-count")
    private var interruptedPreviewCount = 0
    @State private var recoveryStarted = false

    var body: some View {
        VStack(spacing: 0) {
            if let message = ShareReadyRecoveryNotice.message(for: interruptedPreviewCount) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(.foundrySecondary)
                        .accessibilityHidden(true)
                    Text(message)
                        .font(.callout)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Button("Dismiss") { interruptedPreviewCount = 0 }
                        .buttonStyle(.borderless)
                        .accessibilityHint(String(localized: "Dismiss the interrupted-preview notice."))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color(nsColor: .controlBackgroundColor))
                .accessibilityElement(children: .contain)
            }
            TabView(selection: $selectedTab) {
                CompressionDesk()
                    .tabItem { Label(ShareReadyTab.image.title, systemImage: ShareReadyTab.image.systemImage) }
                    .tag(ShareReadyTab.image)
                PDFDesk()
                    .tabItem { Label(ShareReadyTab.pdf.title, systemImage: ShareReadyTab.pdf.systemImage) }
                    .tag(ShareReadyTab.pdf)
                VideoBudgetDesk()
                    .tabItem { Label(ShareReadyTab.video.title, systemImage: ShareReadyTab.video.systemImage) }
                    .tag(ShareReadyTab.video)
            }
            .frame(minWidth: 680, minHeight: 480)
        }
        .frame(minWidth: 680, minHeight: 480)
        .task {
            guard !recoveryStarted else { return }
            recoveryStarted = true
            let removed = await Task.detached(priority: .utility) {
                ShareReadyTempRecovery.removeStale()
            }.value
            if removed > 0 {
                interruptedPreviewCount += removed
            }
        }
    }
}

enum ShareReadyRecoveryNotice {
    static func message(for removedCount: Int) -> String? {
        guard removedCount > 0 else { return nil }
        if removedCount == 1 {
            return String(localized: "A temporary video preview from a previous session was removed. Your original video is unchanged; compress again to create a new preview.")
        }
        return String(
            format: String(localized: "%lld temporary video previews from previous sessions were removed. Your originals are unchanged; compress again to create new previews."),
            Int64(removedCount))
    }
}

struct CompressionDesk: View {
    @State private var job = UtilityJob<CompressedImage>()
    @State private var input: URL?
    @State private var choice = ImageBudgetChoice()
    @State private var output: URL?
    @State private var dropTargeted = false

    private var effectiveLimit: Int? { choice.effectiveLimit }

    var body: some View {
        HSplitView {
            VStack(alignment: .leading, spacing: 16) {
                WorkspaceTitle(String(localized: "Make it fit"), subtitle: String(localized: "Image to a byte limit"))
                ProductNotice(String(localized: "Creates a lossy JPEG. Transparency becomes white. Original is unchanged."))
                Button("Choose image", systemImage: "photo") {
                    if let file = UtilityPicker.files([.image]).first { input = file; job.reset(); output = nil }
                }.keyboardShortcut("o", modifiers: .command).disabled(job.busy)
                Text(input?.lastPathComponent ?? String(localized: "No image selected")).textSelection(.enabled)
                Picker("Maximum file size", selection: sizeSelection) {
                    Text("500 KB").tag(500_000); Text("1 MB").tag(1_000_000)
                    Text("2 MB").tag(2_000_000); Text("10 MB").tag(10_000_000)
                    Text(String(localized: "Custom…")).tag(ImageBudgetChoice.customTag)
                }.disabled(job.busy)
                if choice.useCustom {
                    CustomSizeControls(value: $choice.customValue, unit: $choice.customUnit, isValid: effectiveLimit != nil)
                        .disabled(job.busy)
                        .onChange(of: choice) { _, _ in job.reset(); output = nil }
                }
                Button("Fit to budget") {
                    guard let input, let limit = effectiveLimit else { return }
                    output = nil
                    job.run(String(localized: "Encoding and checking JPEG…")) { try ImageBudget.compress(input, limit: limit) }
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(input == nil || job.busy || effectiveLimit == nil)
                Spacer()
                UtilityJobStatus(job)
            }
            .padding(20)
            .frame(minWidth: 260, idealWidth: 300)
            .overlay {
                if dropTargeted && !job.busy { ImageDropHighlight() }
            }
            .dropDestination(for: URL.self) { urls, _ in
                guard !job.busy, let file = ShareReadyInput.droppedImage(from: urls) else { return false }
                input = file; job.reset(); output = nil
                return true
            } isTargeted: { dropTargeted = $0 }
            VStack(alignment: .leading, spacing: 12) {
                if let result = job.result, let image = NSImage(data: result.data) {
                    Image(nsImage: image).resizable().scaledToFit().accessibilityLabel(String(localized: "Compressed image preview"))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Text(ShareReadyText.imageDimensions(width: result.width, height: result.height)).foregroundStyle(.foundrySecondary)
                    ByteChangeRow(sourceBytes: result.sourceBytes, outputBytes: result.data.count)
                    Text(ShareReadyText.meetsLimit(bytes: result.budget))
                    Button("Save new JPEG…") {
                        guard let url = UtilityPicker.destination(ShareReadyNaming.outputName(for: input, ext: "jpg"), type: .jpeg) else { return }
                        do { try LocalFiles.exportNew(result.data, to: url); output = url }
                        catch { job.error = error.localizedDescription }
                    }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut("s", modifiers: .command)
                    if let output { Button("Reveal saved image") { UtilityPicker.reveal(output) } }
                } else {
                    WorkspaceEmptyState(
                        String(localized: "Output preview"),
                        systemImage: "arrow.down.right.and.arrow.up.left",
                        detail: String(localized: "Choose an image and a target size."))
                }
            }.padding(20).frame(minWidth: 320)
        }.onDisappear { job.cancel() }
    }

    /// Presets and "Custom…" share one picker; choosing either resets the result, as changing a preset always has.
    private var sizeSelection: Binding<Int> {
        Binding(
            get: { choice.tag },
            set: { newValue in
                choice = choice.selecting(newValue)
                job.reset(); output = nil
            })
    }
}
