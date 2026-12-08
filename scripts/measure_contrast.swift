// Measures the WCAG contrast of each text the accessibility audit flagged, from the screenshot the audit
// test attaches. usage: swift scripts/measure_contrast.swift <audited-window.png> <xcodebuild test log> [variant]
// where variant is light-demo, dark-demo or light-empty, matching the screenshot's name.
import AppKit
let a = CommandLine.arguments
let rep = NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: a[1])))!
let log = try! String(contentsOfFile: a[2], encoding: .utf8)
func lin(_ c: CGFloat) -> CGFloat { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
func lum(_ x: Int, _ y: Int) -> CGFloat? {
    guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { return nil }
    return 0.2126 * lin(c.redComponent) + 0.7152 * lin(c.greenComponent) + 0.0722 * lin(c.blueComponent)
}
// Window screenshots (the default) are offset by the window's frame and may be at 2x.
var origin = (x: 0.0, y: 0.0), scale = 1.0
let winRe = try! NSRegularExpression(pattern: #"^AUDIT WINDOW (\{[^}]*\}) frame=\(([\d.-]+), ([\d.-]+), ([\d.]+), ([\d.]+)\)"#)
for line in log.split(separator: "\n").map(String.init) {
    let ns = line as NSString
    guard let m = winRe.firstMatch(in: line, range: NSRange(location: 0, length: ns.length)) else { continue }
    let tag = ns.substring(with: m.range(at: 1))
    if a.count > 3, tag != "{" + a[3] + "}" { continue }
    origin = (Double(ns.substring(with: m.range(at: 2)))!, Double(ns.substring(with: m.range(at: 3)))!)
    scale = Double(rep.pixelsWide) / Double(ns.substring(with: m.range(at: 4)))!
    break
}
var seen = Set<String>()
let re = try! NSRegularExpression(pattern: #"^AUDIT ISSUE .*(Contrast failed|Contrast nearly passed) \| (.*?) \| 48 .*frame=\(([\d.]+), ([\d.]+), ([\d.]+), ([\d.]+)\)"#)
let variant = a.count > 3 ? "{" + a[3] + "}" : nil
for line in log.split(separator: "\n").map(String.init) where variant.map(line.contains) ?? true {
    let ns = line as NSString
    guard let m = re.firstMatch(in: line, range: NSRange(location: 0, length: ns.length)) else { continue }
    let g = (1...6).map { ns.substring(with: m.range(at: $0)) }
    let key = g[2...5].joined(separator: ","); if !seen.insert(key).inserted { continue }
    let x = Int((Double(g[2])! - origin.x) * scale), y = Int((Double(g[3])! - origin.y) * scale)
    let w = Int(Double(g[4])! * scale), h = Int(Double(g[5])! * scale)
    var ls: [CGFloat] = []
    for yy in stride(from: max(y, 0), to: min(y + h, rep.pixelsHigh), by: 1) { for xx in stride(from: max(x, 0), to: min(x + w, rep.pixelsWide), by: 1) { if let l = lum(xx, yy) { ls.append(l) } } }
    guard !ls.isEmpty else { continue }
    let bg = ls.sorted()[ls.count / 2]
    let fg = ls.max { abs($0 - bg) < abs($1 - bg) }!
    let ratio = (max(bg, fg) + 0.05) / (min(bg, fg) + 0.05)
    let text = g[1].replacingOccurrences(of: "Contrast failed for ", with: "").replacingOccurrences(of: "Contrast is not high enough for ", with: "")
    print(String(format: "%5.2f %@ h=%d  %@", ratio, ratio < 4.5 ? "LOW " : "ok  ", h, String(text.prefix(90))))
}
