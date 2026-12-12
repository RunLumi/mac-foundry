#!/usr/bin/env swift
import AppKit
import Foundation

struct IconSpec {
    let app: String
    let concept: String
    let svg: String
}

func makeSVG(background: String, artwork: String) -> String {
    """
    <svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
      <rect width="1024" height="1024" fill="\(background)"/>
      \(artwork)
    </svg>
    """
}

let icons: [IconSpec] = [
    IconSpec(app: "ArchiveFlow", concept: "Sealed archive box with a zipper spine.", svg: makeSVG(background: "#203D3A", artwork: #"""
      <path d="M230 330 512 208 794 330v418H230z" fill="#F0E5D1"/>
      <path d="m230 330 282 132 282-132" fill="none" stroke="#345950" stroke-width="30" stroke-linejoin="round"/>
      <path d="M512 462v286" fill="none" stroke="#345950" stroke-width="26"/>
      <path d="M512 280v148m0 72v220" fill="none" stroke="#D98B52" stroke-width="22" stroke-linecap="round" stroke-dasharray="18 24"/>
      <rect x="454" y="423" width="116" height="82" rx="28" fill="#D98B52"/>
      <circle cx="512" cy="464" r="14" fill="#F8F1E5"/>
      <path d="M304 604h126m164 0h126" stroke="#A9B9A9" stroke-width="22" stroke-linecap="round"/>
    """#)),
    IconSpec(app: "ClipFlow", concept: "Overlapping text slips held by a single clip.", svg: makeSVG(background: "#203D5A", artwork: #"""
      <rect x="226" y="306" width="440" height="520" rx="38" fill="#73A9B7"/>
      <rect x="362" y="214" width="438" height="594" rx="38" fill="#F1E7D4"/>
      <path d="M456 370h252M456 448h252M456 526h204M456 604h236M456 682h174" stroke="#6F8A90" stroke-width="24" stroke-linecap="round"/>
      <path d="M510 258v-26q0-64 64-64t64 64v54q0 34-34 34h-38q-34 0-34-34v-28" fill="none" stroke="#E2A35D" stroke-width="25" stroke-linecap="round"/>
      <path d="M250 382v354" stroke="#D7E6DC" stroke-width="14" stroke-linecap="round" opacity=".8"/>
    """#)),
    IconSpec(app: "CutFast", concept: "Film strip with precise trim brackets and a visible cut.", svg: makeSVG(background: "#252E49", artwork: #"""
      <rect x="186" y="298" width="652" height="428" rx="36" fill="#F0E7D6"/>
      <rect x="276" y="376" width="472" height="272" rx="18" fill="#527789"/>
      <path d="M210 348h64m476 0h64M210 676h64m476 0h64" stroke="#252E49" stroke-width="30" stroke-linecap="round"/>
      <circle cx="232" cy="418" r="13" fill="#252E49"/><circle cx="232" cy="510" r="13" fill="#252E49"/><circle cx="232" cy="602" r="13" fill="#252E49"/>
      <circle cx="792" cy="418" r="13" fill="#252E49"/><circle cx="792" cy="510" r="13" fill="#252E49"/><circle cx="792" cy="602" r="13" fill="#252E49"/>
      <path d="M512 350v324" stroke="#E9864B" stroke-width="24" stroke-linecap="round" stroke-dasharray="20 22"/>
      <path d="M296 466h-62v88h62M728 466h62v88h-62" fill="none" stroke="#E9864B" stroke-width="26" stroke-linejoin="round"/>
    """#)),
    IconSpec(app: "LegalBinder", concept: "Indexed evidence folio on a restrained binder spine.", svg: makeSVG(background: "#22364A", artwork: #"""
      <rect x="292" y="176" width="498" height="672" rx="34" fill="#F0E7D6"/>
      <path d="M292 210q0-34 34-34h92v672h-92q-34 0-34-34z" fill="#6A8790"/>
      <circle cx="372" cy="330" r="25" fill="#22364A"/><circle cx="372" cy="512" r="25" fill="#22364A"/><circle cx="372" cy="694" r="25" fill="#22364A"/>
      <path d="M472 332h230M472 416h230M472 500h188M472 584h230M472 668h154" stroke="#87938E" stroke-width="21" stroke-linecap="round"/>
      <path d="M694 236h138v116H694l-30-58z" fill="#D2AA67"/>
      <path d="M694 236v116" stroke="#22364A" stroke-width="12"/>
    """#)),
    IconSpec(app: "PhotoTidy", concept: "Two image frames with a shared matching corner.", svg: makeSVG(background: "#23473B", artwork: #"""
      <rect x="174" y="234" width="452" height="356" rx="24" fill="#F1E8D8"/>
      <rect x="398" y="434" width="452" height="356" rx="24" fill="#F1E8D8"/>
      <rect x="204" y="264" width="392" height="296" rx="12" fill="#83AE9D"/>
      <rect x="428" y="464" width="392" height="296" rx="12" fill="#638F83"/>
      <circle cx="498" cy="532" r="38" fill="#E2A46B"/>
      <path d="m440 724 114-120 72 72 72-94 122 142zM216 520l98-110 70 64 66-82 158 168z" fill="#D9E1C8"/>
      <path d="M642 384h80v80M382 640h-80v-80" fill="none" stroke="#E77960" stroke-width="26" stroke-linecap="round" stroke-linejoin="round"/>
    """#)),
    IconSpec(app: "PrintPreflight", concept: "Neutral page framed by registration and bleed marks.", svg: makeSVG(background: "#19474C", artwork: #"""
      <path d="M296 196h432v632H296z" fill="none" stroke="#E47E58" stroke-width="18" stroke-dasharray="18 18"/>
      <rect x="332" y="232" width="360" height="560" rx="8" fill="#F1EBDD"/>
      <path d="M410 350h204M410 418h156M410 486h204M410 554h122" stroke="#7C928A" stroke-width="22" stroke-linecap="round"/>
      <path d="M260 232h-72v72M692 196h72v72M260 792h-72v-72M728 792h72v-72" fill="none" stroke="#79C2B0" stroke-width="22" stroke-linecap="round"/>
      <path d="M232 178v56m-28-28h56M792 178v56m-28-28h56M232 790v56m-28-28h56M792 790v56m-28-28h56" stroke="#F1EBDD" stroke-width="12" stroke-linecap="round"/>
    """#)),
    IconSpec(app: "PrivateScribe", concept: "Continuous listening line resolving into a reviewed note.", svg: makeSVG(background: "#3E5148", artwork: #"""
      <rect x="294" y="170" width="470" height="684" rx="32" fill="#F1EBDD"/>
      <path d="M368 346h48l26-82 42 164 42-126 32 44h52" fill="none" stroke="#669487" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>
      <path d="M640 346h54" stroke="#D4A96A" stroke-width="24" stroke-linecap="round"/>
      <path d="M372 500h302M372 574h302M372 648h258M372 722h302" stroke="#A6B2A3" stroke-width="21" stroke-linecap="round"/>
      <circle cx="704" cy="346" r="17" fill="#D4A96A"/>
    """#)),
    IconSpec(app: "QuietWeb", concept: "Quiet browser frame with one clear focus line.", svg: makeSVG(background: "#293F50", artwork: #"""
      <rect x="184" y="236" width="656" height="548" rx="42" fill="#E9E8DD"/>
      <path d="M184 306q0-70 70-70h516q70 0 70 70v58H184z" fill="#647F88"/>
      <circle cx="248" cy="302" r="13" fill="#E9E8DD"/><circle cx="294" cy="302" r="13" fill="#DDB16E"/><circle cx="340" cy="302" r="13" fill="#A7C2B3"/>
      <path d="M284 494h456M284 626h300" stroke="#B7C4B7" stroke-width="20" stroke-linecap="round"/>
      <path d="M284 560h456" stroke="#3C847E" stroke-width="36" stroke-linecap="round"/>
    """#)),
    IconSpec(app: "Reclaim", concept: "File-space disk with one reclaimed segment pulled clear.", svg: makeSVG(background: "#24493C", artwork: #"""
      <circle cx="504" cy="526" r="292" fill="#DCE5CF"/>
      <path d="M504 526V234a292 292 0 0 1 253 146L504 526z" fill="#E4A65C" transform="translate(20 -14)"/>
      <path d="M504 526V234M504 526l253-146M504 526l0 292M504 526 252 672" fill="none" stroke="#24493C" stroke-width="22" stroke-linecap="round"/>
      <circle cx="504" cy="526" r="82" fill="#24493C"/><circle cx="504" cy="526" r="34" fill="#AFC9A8"/>
    """#)),
    IconSpec(app: "Reference", concept: "PDF reference page with a local scan lens.", svg: makeSVG(background: "#444D52", artwork: #"""
      <path d="M274 174h340l138 138v538H274z" fill="#F0EDE2"/>
      <path d="M614 174v138h138" fill="#CBD6D2"/>
      <path d="M354 396h312M354 464h236M354 532h282" stroke="#8B9895" stroke-width="21" stroke-linecap="round"/>
      <path d="M328 634h374" stroke="#63B1A8" stroke-width="28" stroke-linecap="round"/>
      <circle cx="658" cy="662" r="112" fill="#444D52" stroke="#E3A366" stroke-width="25"/>
      <path d="m738 742 104 104" stroke="#E3A366" stroke-width="34" stroke-linecap="round"/>
      <circle cx="658" cy="662" r="45" fill="#63B1A8"/>
    """#)),
    IconSpec(app: "ScreenText", concept: "Crop corners framing one extracted text line.", svg: makeSVG(background: "#383052", artwork: #"""
      <path d="M250 408v-122q0-36 36-36h122M774 408v-122q0-36-36-36H616M250 616v122q0 36 36 36h122M774 616v122q0 36-36 36H616" fill="none" stroke="#F0E8D9" stroke-width="28" stroke-linecap="round" stroke-linejoin="round"/>
      <path d="M336 500h352" stroke="#7ED0C4" stroke-width="42" stroke-linecap="round"/>
      <path d="M382 590h260" stroke="#B4B5C5" stroke-width="20" stroke-linecap="round"/>
      <circle cx="512" cy="324" r="16" fill="#E8A96A"/>
    """#)),
    IconSpec(app: "ShareReady", concept: "Separate image derivative fitting between inward bounds.", svg: makeSVG(background: "#9D4E34", artwork: #"""
      <rect x="340" y="206" width="344" height="552" rx="28" fill="#F3E9D9"/>
      <rect x="392" y="278" width="240" height="188" rx="16" fill="#79A99D"/>
      <circle cx="566" cy="334" r="30" fill="#E8B069"/>
      <path d="m412 438 68-80 56 54 42-50 42 76z" fill="#D8E1D0"/>
      <path d="M282 500H168m0 0 58-58m-58 58 58 58M742 500h114m0 0-58-58m58 58-58 58" fill="none" stroke="#F3E9D9" stroke-width="28" stroke-linecap="round" stroke-linejoin="round"/>
      <path d="M414 558h196M414 618h144" stroke="#A28E79" stroke-width="20" stroke-linecap="round"/>
    """#)),
    IconSpec(app: "StageCue", concept: "Live-stage aperture with one measured time arc.", svg: makeSVG(background: "#342D4C", artwork: #"""
      <path d="M220 238h584v538H220z" fill="#58466B"/>
      <path d="M220 238q108 94 118 254t-118 284V238zM804 238q-108 94-118 254t118 284V238z" fill="#8A6274"/>
      <path d="M340 726q172-140 344 0" fill="none" stroke="#F1C27A" stroke-width="24" stroke-linecap="round"/>
      <path d="M512 330v216" stroke="#F1C27A" stroke-width="22" stroke-linecap="round"/>
      <circle cx="512" cy="576" r="92" fill="#F1C27A"/><circle cx="512" cy="576" r="44" fill="#342D4C"/>
      <path d="M290 802h444" stroke="#EDE4D6" stroke-width="24" stroke-linecap="round"/>
    """#)),
    IconSpec(app: "VoiceLocal", concept: "Imported speech resolving from waveform into editable lines.", svg: makeSVG(background: "#1B5156", artwork: #"""
      <path d="M218 460h42v104h-42zM284 394h42v236h-42zM350 330h42v364h-42zM416 416h42v192h-42zM482 470h42v84h-42z" fill="#8FD3C6"/>
      <path d="M590 386h218M590 486h252M590 586h202" stroke="#F0E9D8" stroke-width="26" stroke-linecap="round"/>
      <path d="M510 512h42" stroke="#E4B16B" stroke-width="28" stroke-linecap="round"/><circle cx="572" cy="512" r="14" fill="#E4B16B"/>
    """#)),
    IconSpec(app: "WorkspaceFlow", concept: "Three windows moving into an aligned workspace.", svg: makeSVG(background: "#2B3C66", artwork: #"""
      <rect x="208" y="236" width="354" height="280" rx="24" fill="#E8ECE4"/>
      <path d="M208 302h354" stroke="#8294A5" stroke-width="22"/>
      <rect x="462" y="408" width="354" height="280" rx="24" fill="#B9D2DC" stroke="#E8ECE4" stroke-width="18"/>
      <path d="M462 474h354" stroke="#5E8098" stroke-width="22"/>
      <rect x="296" y="548" width="354" height="280" rx="24" fill="#F0E8D9" stroke="#83B9D4" stroke-width="18"/>
      <path d="M296 614h354M380 706h184" stroke="#87959C" stroke-width="20" stroke-linecap="round"/>
    """#))
]

let root = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? ".", isDirectory: true).standardizedFileURL
let pointSizes = [16, 32, 128, 256, 512]
func write(_ data: Data, to url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try data.write(to: url, options: .atomic)
}
func png(_ image: NSImage, pixels: Int) throws -> Data {
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let context = NSGraphicsContext(bitmapImageRep: rep) else {
        throw NSError(domain: "AppIconRenderer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not allocate bitmap."])
    }
    rep.size = NSSize(width: pixels, height: pixels)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    image.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels),
               from: NSRect(x: 0, y: 0, width: 1024, height: 1024), operation: .copy, fraction: 1)
    context.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()
    guard let data = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "AppIconRenderer", code: 2, userInfo: [NSLocalizedDescriptionKey: "Could not encode PNG."])
    }
    return data
}

for icon in icons {
    let app = root.appendingPathComponent("Apps/\(icon.app)", isDirectory: true)
    let sourceDir = app.appendingPathComponent("DesignAssets", isDirectory: true)
    let source = sourceDir.appendingPathComponent("AppIcon.svg")
    try FileManager.default.createDirectory(at: sourceDir, withIntermediateDirectories: true)
    try write(Data(icon.svg.utf8), to: source)
    let note = "# \(icon.app) app icon\n\nSelected master: \(icon.concept)\n\nEditable vector source: `DesignAssets/AppIcon.svg`. Export catalog: `Resources/Assets.xcassets/AppIcon.appiconset`. The art is original in-repository SVG; it uses no third-party images, fonts, or logos.\n"
    try write(Data(note.utf8), to: sourceDir.appendingPathComponent("AppIcon.md"))
    guard let image = NSImage(contentsOf: source) else {
        throw NSError(domain: "AppIconRenderer", code: 3, userInfo: [NSLocalizedDescriptionKey: "Could not load SVG for \(icon.app)."])
    }
    let catalog = app.appendingPathComponent("Resources/Assets.xcassets", isDirectory: true)
    let set = catalog.appendingPathComponent("AppIcon.appiconset", isDirectory: true)
    try FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
    let catalogContents: [String: Any] = ["info": ["author": "xcode", "version": 1]]
    let catalogContentsPath = catalog.appendingPathComponent("Contents.json")
    if !FileManager.default.fileExists(atPath: catalogContentsPath.path) {
        try write(JSONSerialization.data(withJSONObject: catalogContents, options: [.prettyPrinted, .sortedKeys]), to: catalogContentsPath)
    }
    var images: [[String: String]] = []
    for points in pointSizes {
        for scale in [1, 2] {
            let pixels = points * scale
            let suffix = scale == 1 ? "" : "@2x"
            let file = "AppIcon-\(points)\(suffix).png"
            try write(try png(image, pixels: pixels), to: set.appendingPathComponent(file))
            images.append(["filename": file, "idiom": "mac", "scale": "\(scale)x", "size": "\(points)x\(points)"])
        }
    }
    let setContents: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
    try write(JSONSerialization.data(withJSONObject: setContents, options: [.prettyPrinted, .sortedKeys]), to: set.appendingPathComponent("Contents.json"))
}
print("Generated original vector app icons and macOS asset catalog renditions for \(icons.count) apps.")
