import CoreGraphics
import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

// This proof opens only the synthetic files it creates.
enum Finding: String, Equatable {
    case missingCaption = "Missing caption"
    case missingCredit = "Missing credit line"
    case differentCredit = "Credit line differs from the delivery brief"
    case missingCopyright = "Missing copyright notice"
    case unreadable = "JPEG could not be checked"
}

struct Fixture {
    let name: String
    let iptc: [String: String]?
    let expected: [Finding]
}

struct DemoFailure: LocalizedError {
    let message: String
    var errorDescription: String? { message }

    init(_ message: String) { self.message = message }
}

func writeFixture(_ fixture: Fixture, to url: URL) throws {
    guard let iptc = fixture.iptc else {
        try Data("This fixture contains no JPEG data.\n".utf8).write(to: url, options: .withoutOverwriting)
        return
    }

    guard let context = CGContext(
        data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    ) else { throw DemoFailure("Could not render \(fixture.name).") }
    context.setFillColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: 16, height: 16))

    guard let image = context.makeImage(),
          let output = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil)
    else { throw DemoFailure("Could not create \(fixture.name).") }

    let properties = [kCGImagePropertyIPTCDictionary as String: iptc]
    CGImageDestinationAddImage(output, image, properties as CFDictionary)
    guard CGImageDestinationFinalize(output) else {
        throw DemoFailure("Could not finish writing \(fixture.name).")
    }
}

func check(_ url: URL, expectedCredit: String) -> [Finding] {
    let options = [kCGImageSourceShouldCache as String: false] as CFDictionary
    guard let source = CGImageSourceCreateWithURL(url as CFURL, options),
          CGImageSourceGetType(source) as String? == UTType.jpeg.identifier,
          let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, options) as? [String: Any],
          CGImageSourceGetStatusAtIndex(source, 0) == .statusComplete
    else { return [.unreadable] }

    let metadata = properties[kCGImagePropertyIPTCDictionary as String] as? [String: Any] ?? [:]
    func value(_ key: CFString) -> String {
        (metadata[key as String] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var findings: [Finding] = []
    if value(kCGImagePropertyIPTCCaptionAbstract).isEmpty { findings.append(.missingCaption) }
    let credit = value(kCGImagePropertyIPTCCredit)
    if credit.isEmpty {
        findings.append(.missingCredit)
    } else if credit != expectedCredit {
        findings.append(.differentCredit)
    }
    if value(kCGImagePropertyIPTCCopyrightNotice).isEmpty { findings.append(.missingCopyright) }
    return findings
}

func demonstrate() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("photo-credit-demo-\(UUID())")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false,
                                            attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: directory) }

    let captionKey = kCGImagePropertyIPTCCaptionAbstract as String
    let creditKey = kCGImagePropertyIPTCCredit as String
    let copyrightKey = kCGImagePropertyIPTCCopyrightNotice as String
    let expectedCredit = "Sample Press / Studio"
    let complete = [captionKey: "A generated test image", creditKey: expectedCredit,
                    copyrightKey: "Copyright Sample Press"]
    let fixtures = [
        Fixture(name: "01-ready.jpg", iptc: complete, expected: []),
        Fixture(name: "02-no-caption.jpg", iptc: complete.filter { $0.key != captionKey },
                expected: [.missingCaption]),
        Fixture(name: "03-wrong-credit.jpg", iptc: complete.merging([creditKey: "Other Studio"]) { _, new in new },
                expected: [.differentCredit]),
        Fixture(name: "04-no-credit-or-copyright.jpg", iptc: [captionKey: "A generated test image"],
                expected: [.missingCredit, .missingCopyright]),
        Fixture(name: "05-no-iptc.jpg", iptc: [:],
                expected: [.missingCaption, .missingCredit, .missingCopyright]),
        Fixture(name: "06-unreadable.jpg", iptc: nil, expected: [.unreadable]),
    ]

    var report: [String] = []
    for fixture in fixtures {
        let url = directory.appendingPathComponent(fixture.name)
        try writeFixture(fixture, to: url)
        let before = SHA256.hash(data: try Data(contentsOf: url))
        let findings = check(url, expectedCredit: expectedCredit)
        guard findings == fixture.expected else {
            throw DemoFailure("Unexpected result for \(fixture.name): \(findings.map(\.rawValue)).")
        }
        guard SHA256.hash(data: try Data(contentsOf: url)) == before else {
            throw DemoFailure("Synthetic source changed during the check: \(fixture.name).")
        }
        let summary = findings.isEmpty ? "All three checks passed" : findings.map(\.rawValue).joined(separator: ", ")
        report.append("\(fixture.name)\t\(summary)")
    }

    print("File\tDelivery check")
    for row in report { print(row) }
    print("\(fixtures.count)/\(fixtures.count) synthetic cases matched. All fixture SHA-256 hashes stayed the same.")
}

do {
    try demonstrate()
} catch {
    FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
    exit(EXIT_FAILURE)
}
