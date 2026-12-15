// Draws the App Store icons for the top-five apps into each app's Assets.xcassets/AppIcon.appiconset.
// Run from the repo root: swift scripts/make_app_icons.swift
// The art is deliberately simple and reproducible; replace it with designed icons when available.
import AppKit

struct Palette { let top: NSColor; let bottom: NSColor; let ink: NSColor }

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}

/// macOS icon grid: an 824-pt rounded square centred in a 1024 canvas, with a soft drop shadow.
func drawBase(_ ctx: CGContext, _ p: Palette) -> CGRect {
    let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
    let path = CGPath(roundedRect: tile, cornerWidth: 185, cornerHeight: 185, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: rgb(0x000000, 0.35).cgColor)
    ctx.addPath(path); ctx.setFillColor(p.bottom.cgColor); ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(path); ctx.clip()
    let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                              colors: [p.top.cgColor, p.bottom.cgColor] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 100), options: [])
    ctx.restoreGState()
    return tile
}

func page(_ ctx: CGContext, _ rect: CGRect, fill: NSColor = rgb(0xFBF8F1), shadow: Bool = true) {
    ctx.saveGState()
    if shadow { ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 18, color: rgb(0x000000, 0.28).cgColor) }
    ctx.addPath(CGPath(roundedRect: rect, cornerWidth: 18, cornerHeight: 18, transform: nil))
    ctx.setFillColor(fill.cgColor); ctx.fillPath()
    ctx.restoreGState()
}

func bar(_ ctx: CGContext, _ rect: CGRect, _ color: NSColor) {
    ctx.addPath(CGPath(roundedRect: rect, cornerWidth: rect.height / 2, cornerHeight: rect.height / 2, transform: nil))
    ctx.setFillColor(color.cgColor); ctx.fillPath()
}

func text(_ s: String, font: NSFont, color: NSColor, at point: CGPoint, centered: Bool = true) {
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
    let size = (s as NSString).size(withAttributes: attrs)
    let origin = centered ? CGPoint(x: point.x - size.width / 2, y: point.y - size.height / 2) : point
    (s as NSString).draw(at: origin, withAttributes: attrs)
}

let gray = rgb(0x9A9488)

let icons: [String: (CGContext) -> Void] = [
    "IssueSheet": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0x2B6496), bottom: rgb(0x123555), ink: .white))
        // The office issue sheet: a ruled grid of revision columns, the next issue inked in.
        page(ctx, CGRect(x: 210, y: 220, width: 604, height: 584), fill: rgb(0xF6F3EA))
        let line = rgb(0xB9B3A5)
        ctx.setStrokeColor(line.cgColor); ctx.setLineWidth(4)
        for r in 0...6 { let y = 250 + CGFloat(r) * 88; ctx.move(to: CGPoint(x: 240, y: y)); ctx.addLine(to: CGPoint(x: 784, y: y)) }
        for c in 0...5 { let x = 240 + CGFloat(c) * 108.8; ctx.move(to: CGPoint(x: x, y: 250)); ctx.addLine(to: CGPoint(x: x, y: 778)) }
        ctx.strokePath()
        let faded = rgb(0x8A8476)
        for (c, letters) in [["A", "A", "A", "A", "", ""], ["B", "A", "B", "A", "A", ""], ["B", "B", "C", "A", "B", "A"]].enumerated() {
            for (r, letter) in letters.enumerated() where !letter.isEmpty {
                text(letter, font: .monospacedSystemFont(ofSize: 54, weight: .semibold), color: faded,
                     at: CGPoint(x: 294 + CGFloat(c) * 108.8, y: 734 - CGFloat(r) * 88))
            }
        }
        let next = CGRect(x: 240 + 3 * 108.8, y: 250, width: 217.6, height: 528)
        ctx.addPath(CGPath(roundedRect: next.insetBy(dx: 6, dy: 6), cornerWidth: 14, cornerHeight: 14, transform: nil))
        ctx.setFillColor(rgb(0x1F4E79).cgColor); ctx.fillPath()
        for (r, letter) in ["C", "B", "D", "B", "C", "A"].enumerated() {
            text(letter, font: .monospacedSystemFont(ofSize: 60, weight: .bold), color: .white,
                 at: CGPoint(x: next.midX, y: 734 - CGFloat(r) * 88))
        }
    },
    "LegalBinder": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0x23395D), bottom: rgb(0x111D33), ink: .white))
        page(ctx, CGRect(x: 300, y: 230, width: 400, height: 520), fill: rgb(0xE9E3D6))
        page(ctx, CGRect(x: 270, y: 210, width: 400, height: 520))
        for i in 0..<6 { bar(ctx, CGRect(x: 320, y: 610 - CGFloat(i) * 56, width: i % 3 == 2 ? 200 : 300, height: 18), gray) }
        // Exhibit tab sticking out on the right.
        ctx.addPath(CGPath(roundedRect: CGRect(x: 610, y: 560, width: 150, height: 120), cornerWidth: 16, cornerHeight: 16, transform: nil))
        ctx.setFillColor(rgb(0xD9A441).cgColor); ctx.fillPath()
        text("A", font: .systemFont(ofSize: 92, weight: .heavy), color: rgb(0x111D33), at: CGPoint(x: 700, y: 620))
        text("SMITH 000001", font: .monospacedSystemFont(ofSize: 30, weight: .bold), color: rgb(0x23395D), at: CGPoint(x: 470, y: 250))
    },
    "Redline": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0xF4F1EA), bottom: rgb(0xDCD6C8), ink: .black))
        page(ctx, CGRect(x: 262, y: 190, width: 500, height: 640), fill: .white)
        let red = rgb(0xC62828), green = rgb(0x2E7D32)
        let rows: [(CGFloat, NSColor?, Bool)] = [(700, nil, false), (640, red, true), (580, green, false),
                                                  (520, nil, false), (460, red, true), (400, nil, false), (340, green, false), (280, nil, false)]
        for (y, color, strike) in rows {
            let width: CGFloat = y == 400 || y == 280 ? 280 : 400
            bar(ctx, CGRect(x: 312, y: y, width: width, height: 22), color?.withAlphaComponent(strike ? 0.35 : 0.9) ?? rgb(0xBDB7AA))
            if strike { bar(ctx, CGRect(x: 300, y: y + 8, width: width + 24, height: 8), red) }
        }
        bar(ctx, CGRect(x: 280, y: 330, width: 10, height: 290), red)
    },
    "FormMerge": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0x1F8A84), bottom: rgb(0x0E4F4C), ink: .white))
        for (i, offset) in [CGFloat(60), 30, 0].enumerated() {
            let r = CGRect(x: 250 + offset, y: 200 + offset, width: 440, height: 560)
            page(ctx, r, fill: i == 2 ? rgb(0xFBF8F1) : rgb(0xE5EFEE))
        }
        let base = CGPoint(x: 250, y: 200)
        for i in 0..<4 {
            let y = base.y + 450 - CGFloat(i) * 105
            bar(ctx, CGRect(x: base.x + 40, y: y + 38, width: 120, height: 14), gray)
            ctx.addPath(CGPath(roundedRect: CGRect(x: base.x + 40, y: y - 20, width: 360, height: 48), cornerWidth: 8, cornerHeight: 8, transform: nil))
            ctx.setStrokeColor(rgb(0x1F8A84).cgColor); ctx.setLineWidth(5); ctx.strokePath()
            bar(ctx, CGRect(x: base.x + 58, y: y - 4, width: CGFloat([220, 160, 260, 120][i]), height: 16), rgb(0x0E4F4C))
        }
    },
    "Billable": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0x2F6B3F), bottom: rgb(0x173A22), ink: .white))
        page(ctx, CGRect(x: 280, y: 180, width: 420, height: 600))
        text("INVOICE", font: .systemFont(ofSize: 44, weight: .black), color: rgb(0x173A22), at: CGPoint(x: 330, y: 680), centered: false)
        for i in 0..<4 {
            let y = 600 - CGFloat(i) * 70
            bar(ctx, CGRect(x: 330, y: y, width: 190, height: 18), gray)
            bar(ctx, CGRect(x: 570, y: y, width: 80, height: 18), rgb(0x173A22))
        }
        bar(ctx, CGRect(x: 330, y: 300, width: 320, height: 6), rgb(0x173A22))
        // Clock badge.
        let c = CGPoint(x: 680, y: 270), r: CGFloat = 120
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -6), blur: 16, color: rgb(0x000000, 0.3).cgColor)
        ctx.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
        ctx.setFillColor(rgb(0xE7B84B).cgColor); ctx.fillPath()
        ctx.restoreGState()
        ctx.setStrokeColor(rgb(0x173A22).cgColor); ctx.setLineWidth(16); ctx.setLineCap(.round)
        ctx.move(to: c); ctx.addLine(to: CGPoint(x: c.x, y: c.y + 72))
        ctx.move(to: c); ctx.addLine(to: CGPoint(x: c.x + 54, y: c.y - 30)); ctx.strokePath()
    },
    "Draw": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0x2E8A63), bottom: rgb(0x0F3D2B), ink: .white))
        // A paper tape torn from a roll: three billing bars (before, this period, left to go) and the total ruled off.
        let tape = CGRect(x: 262, y: 190, width: 500, height: 644)
        page(ctx, tape, fill: rgb(0xFBF8F0))
        ctx.setFillColor(rgb(0xD8D2C2).cgColor)
        for i in 0..<9 { ctx.fillEllipse(in: CGRect(x: 290 + CGFloat(i) * 52.5, y: 204, width: 18, height: 18)) }
        let rows: [(y: CGFloat, before: CGFloat, now: CGFloat)] = [(700, 270, 110), (596, 150, 190), (492, 60, 90)]
        for row in rows {
            bar(ctx, CGRect(x: 310, y: row.y, width: 404, height: 42), rgb(0xE4DFD1))
            bar(ctx, CGRect(x: 310, y: row.y, width: row.before + row.now, height: 42), rgb(0x1B6B4B))
            ctx.saveGState()
            ctx.addPath(CGPath(roundedRect: CGRect(x: 310, y: row.y, width: row.before + row.now, height: 42), cornerWidth: 21, cornerHeight: 21, transform: nil))
            ctx.clip()
            ctx.setFillColor(rgb(0x6FD0A4).cgColor)
            ctx.fill(CGRect(x: 310 + row.before, y: row.y, width: row.now, height: 42))
            ctx.restoreGState()
        }
        ctx.setStrokeColor(rgb(0x2B2B28).cgColor); ctx.setLineWidth(8); ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: 310, y: 420)); ctx.addLine(to: CGPoint(x: 714, y: 420)); ctx.strokePath()
        bar(ctx, CGRect(x: 310, y: 330, width: 300, height: 54), rgb(0x2B2B28))
        bar(ctx, CGRect(x: 640, y: 344, width: 74, height: 26), rgb(0xB9B3A5))
    },
    "Parity": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0x3358C4), bottom: rgb(0x14246B), ink: .white))
        // Two galley strips, source over target. Matching words are tied by proof lines; the one that
        // does not match is circled in red.
        let source = CGRect(x: 196, y: 560, width: 632, height: 190), target = CGRect(x: 196, y: 274, width: 632, height: 190)
        page(ctx, source, fill: rgb(0xF7F5EE))
        page(ctx, target, fill: rgb(0xF7F5EE))
        let words: [(x: CGFloat, w: CGFloat)] = [(240, 120), (392, 150), (574, 96), (702, 82)]
        let shifted: [(x: CGFloat, w: CGFloat)] = [(240, 150), (422, 110), (564, 112), (708, 76)]
        for word in words { bar(ctx, CGRect(x: word.x, y: 638, width: word.w, height: 34), rgb(0x1F2F7A)) }
        for (index, word) in shifted.enumerated() {
            bar(ctx, CGRect(x: word.x, y: 352, width: word.w, height: 34), index == 2 ? rgb(0xD23B2F) : rgb(0x1F2F7A))
        }
        ctx.setStrokeColor(rgb(0x9DB2F5).cgColor); ctx.setLineWidth(10); ctx.setLineCap(.round)
        for index in [0, 1, 3] {
            ctx.move(to: CGPoint(x: words[index].x + words[index].w / 2, y: 560))
            ctx.addLine(to: CGPoint(x: shifted[index].x + shifted[index].w / 2, y: 464))
        }
        ctx.strokePath()
        ctx.setStrokeColor(rgb(0xD23B2F).cgColor); ctx.setLineWidth(16)
        ctx.strokeEllipse(in: CGRect(x: 538, y: 316, width: 164, height: 106))
    },
    "Traverse": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0x2A7270), bottom: rgb(0x123B3B), ink: .white))
        // Drafting film with a five-sided parcel in ink; a short red gap at the point of beginning.
        page(ctx, CGRect(x: 214, y: 214, width: 596, height: 596), fill: rgb(0xF3F1E8))
        ctx.setStrokeColor(rgb(0xDAD6C8).cgColor); ctx.setLineWidth(3)
        for i in 1...5 {
            let v = 214 + CGFloat(i) * 99.3
            ctx.move(to: CGPoint(x: v, y: 232)); ctx.addLine(to: CGPoint(x: v, y: 792))
            ctx.move(to: CGPoint(x: 232, y: v)); ctx.addLine(to: CGPoint(x: 792, y: v))
        }
        ctx.strokePath()
        let corners = [CGPoint(x: 330, y: 330), CGPoint(x: 352, y: 668), CGPoint(x: 590, y: 718),
                       CGPoint(x: 712, y: 470), CGPoint(x: 568, y: 296), CGPoint(x: 470, y: 304)]
        ctx.setStrokeColor(rgb(0x163F3F).cgColor); ctx.setLineWidth(30); ctx.setLineJoin(.round); ctx.setLineCap(.round)
        ctx.addLines(between: corners); ctx.strokePath()
        ctx.setStrokeColor(rgb(0xD23B2F).cgColor); ctx.setLineWidth(20); ctx.setLineDash(phase: 0, lengths: [22, 20])
        ctx.move(to: CGPoint(x: 470, y: 304)); ctx.addLine(to: CGPoint(x: 352, y: 322)); ctx.strokePath()
        ctx.setLineDash(phase: 0, lengths: [])
        ctx.setFillColor(rgb(0x163F3F).cgColor)
        ctx.fillEllipse(in: CGRect(x: 302, y: 302, width: 56, height: 56))
    },
    "Typecase": { ctx in
        _ = drawBase(ctx, Palette(top: rgb(0xC9853A), bottom: rgb(0x7A4A1C), ink: .white))
        let cells = [CGRect(x: 190, y: 560, width: 300, height: 260), CGRect(x: 534, y: 560, width: 300, height: 260),
                     CGRect(x: 190, y: 204, width: 644, height: 320)]
        for cell in cells {
            ctx.addPath(CGPath(roundedRect: cell, cornerWidth: 24, cornerHeight: 24, transform: nil))
            ctx.setFillColor(rgb(0x5A3412, 0.55).cgColor); ctx.fillPath()
        }
        text("A", font: NSFont(name: "Didot-Bold", size: 210) ?? .systemFont(ofSize: 210, weight: .bold), color: rgb(0xFBF1E1), at: CGPoint(x: 340, y: 690))
        text("g", font: NSFont(name: "Futura-Medium", size: 230) ?? .systemFont(ofSize: 230), color: rgb(0xFBF1E1), at: CGPoint(x: 684, y: 710))
        text("Aa", font: NSFont(name: "Georgia-Bold", size: 250) ?? .systemFont(ofSize: 250, weight: .bold), color: rgb(0xFFFFFF), at: CGPoint(x: 512, y: 364))
    },
]

let sizes: [(points: Int, scale: Int)] = [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2), (256, 1), (256, 2), (512, 1), (512, 2)]

func render(_ draw: (CGContext) -> Void, pixels: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    let gc = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = gc
    let ctx = gc.cgContext
    ctx.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
    draw(ctx)
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for (app, draw) in icons.sorted(by: { $0.key < $1.key }) {
    let catalog = URL(fileURLWithPath: "Apps/\(app)/Resources/Assets.xcassets")
    let set = catalog.appendingPathComponent("AppIcon.appiconset")
    try FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
    try Data(#"{"info":{"author":"xcode","version":1}}"#.utf8).write(to: catalog.appendingPathComponent("Contents.json"))
    var images: [String] = []
    for (points, scale) in sizes {
        let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
        try render(draw, pixels: points * scale).write(to: set.appendingPathComponent(name))
        images.append(#"{"filename":"\#(name)","idiom":"mac","scale":"\#(scale)x","size":"\#(points)x\#(points)"}"#)
    }
    let json = #"{"images":[\#(images.joined(separator: ","))],"info":{"author":"xcode","version":1}}"#
    try Data(json.utf8).write(to: set.appendingPathComponent("Contents.json"))
    print("wrote \(set.path)")
}
