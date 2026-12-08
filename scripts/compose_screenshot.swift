// Frames a real window capture on a Mac App Store screenshot canvas, with an optional caption.
// Captures come from the Debug snapshot hook (FOUNDRY_SNAPSHOT_DIR, see docs/APP-STORE-SUBMISSION.md)
// or from ⌘⇧4, Space, click. Accepted Mac sizes: 1280×800, 1440×900, 2560×1600, 2880×1800.
// Usage: swift scripts/compose_screenshot.swift <capture.png> <out.png> [WIDTHxHEIGHT] [caption]
import AppKit

let args = CommandLine.arguments
func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8)); exit(2)
}
guard (3...5).contains(args.count), let capture = NSImage(contentsOfFile: args[1]),
      let source = capture.representations.first else {
    fail("usage: compose_screenshot <capture.png> <out.png> [WIDTHxHEIGHT] [caption]")
}
let accepted: Set<String> = ["1280x800", "1440x900", "2560x1600", "2880x1800"]
let sizeSpec = args.count >= 4 ? args[3] : "2880x1800"
guard accepted.contains(sizeSpec) else { fail("size must be one of \(accepted.sorted())") }
let dims = sizeSpec.split(separator: "x").compactMap { Double($0) }
let canvas = NSSize(width: dims[0], height: dims[1])
let caption = args.count == 5 ? args[4] : ""
let unit = canvas.width / 1440   // layout is designed at 1440 wide and scaled

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(canvas.width), pixelsHigh: Int(canvas.height),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = canvas
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGradient(starting: NSColor(srgbRed: 0.95, green: 0.94, blue: 0.91, alpha: 1),
           ending: NSColor(srgbRed: 0.84, green: 0.82, blue: 0.78, alpha: 1))!
    .draw(in: NSRect(origin: .zero, size: canvas), angle: -90)

var top = 30 * unit
if !caption.isEmpty {
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 40 * unit, weight: .semibold),
        .foregroundColor: NSColor(srgbRed: 0.13, green: 0.13, blue: 0.15, alpha: 1),
        .paragraphStyle: style
    ]
    let height = 56 * unit
    (caption as NSString).draw(in: NSRect(x: 40 * unit, y: canvas.height - 34 * unit - height,
                                          width: canvas.width - 80 * unit, height: height), withAttributes: attrs)
    top = 34 * unit + height + 20 * unit
}
// Fit below the caption, keeping the aspect ratio; never upscale beyond 1:1 pixels.
let pixels = NSSize(width: source.pixelsWide, height: source.pixelsHigh)
let room = NSSize(width: canvas.width - 60 * unit, height: canvas.height - top - 10 * unit)
let scale = min(1, room.width / pixels.width, room.height / pixels.height)
let size = NSSize(width: pixels.width * scale, height: pixels.height * scale)
let originY = (canvas.height - top - size.height) / 2
capture.draw(in: NSRect(x: (canvas.width - size.width) / 2, y: max(0, originY), width: size.width, height: size.height),
             from: .zero, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()
// Flatten to opaque RGB: App Store Connect rejects screenshots with an alpha channel.
guard let drawn = rep.cgImage,
      let flat = CGContext(data: nil, width: drawn.width, height: drawn.height, bitsPerComponent: 8, bytesPerRow: 0,
                           space: CGColorSpace(name: CGColorSpace.sRGB)!,
                           bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fail("could not flatten the image") }
flat.draw(drawn, in: CGRect(x: 0, y: 0, width: drawn.width, height: drawn.height))
guard let opaque = flat.makeImage(),
      let png = NSBitmapImageRep(cgImage: opaque).representation(using: .png, properties: [:]) else { fail("could not encode PNG") }
try png.write(to: URL(fileURLWithPath: args[2]))
