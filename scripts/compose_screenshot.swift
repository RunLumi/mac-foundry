// Frames a real window capture on a 2880×1800 canvas, a Mac App Store screenshot size.
// Capture with ⌘⇧4, then Space, then click the window (macOS adds the shadow and corners).
// Usage: swift scripts/compose_screenshot.swift <capture.png> <out.png>
import AppKit

let args = CommandLine.arguments
guard args.count == 3, let capture = NSImage(contentsOfFile: args[1]),
      let source = capture.representations.first else {
    FileHandle.standardError.write(Data("usage: compose_screenshot <capture.png> <out.png>\n".utf8)); exit(2)
}
let canvas = NSSize(width: 2880, height: 1800)
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2880, pixelsHigh: 1800, bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = canvas
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGradient(starting: NSColor(srgbRed: 0.93, green: 0.92, blue: 0.89, alpha: 1),
           ending: NSColor(srgbRed: 0.82, green: 0.80, blue: 0.76, alpha: 1))!
    .draw(in: NSRect(origin: .zero, size: canvas), angle: -90)
// Fit with a margin, keeping the aspect ratio; never upscale beyond 1:1 pixels.
let pixels = NSSize(width: source.pixelsWide, height: source.pixelsHigh)
let scale = min(1, (canvas.width - 160) / pixels.width, (canvas.height - 120) / pixels.height)
let size = NSSize(width: pixels.width * scale, height: pixels.height * scale)
capture.draw(in: NSRect(x: (canvas.width - size.width) / 2, y: (canvas.height - size.height) / 2,
                        width: size.width, height: size.height),
             from: .zero, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()
try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[2]))
