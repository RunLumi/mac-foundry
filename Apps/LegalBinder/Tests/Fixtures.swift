import AppKit
import CoreText
import CryptoKit
import XCTest
@testable import LegalBinder

/// Synthetic PDFs only: every name and number is invented. Files live in a per-test temp folder.
enum Fixtures {
    static let ssn = "123-45-6789"

    /// One page per entry: a string draws a text layer, `nil` draws graphics only (a "scanned" page).
    static func pdf(_ pages: [String?], size: CGSize = CGSize(width: 612, height: 792)) -> Data {
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: size)
        let consumer = CGDataConsumer(data: data as CFMutableData)!
        let context = CGContext(consumer: consumer, mediaBox: &box, nil)!
        for text in pages {
            context.beginPDFPage(nil)
            if let text {
                let attributed = NSAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: 14)])
                context.textPosition = CGPoint(x: 48, y: size.height - 80)
                CTLineDraw(CTLineCreateWithAttributedString(attributed), context)
            } else {
                context.setFillColor(gray: 0.5, alpha: 1)
                context.fill(CGRect(x: 80, y: 120, width: 300, height: 300))
            }
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }

    static func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("legalbinder-tests-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @discardableResult
    static func write(_ pages: [String?], named name: String, in folder: URL) throws -> URL {
        let url = folder.appendingPathComponent(name)
        try pdf(pages).write(to: url)
        return url
    }

    static func sha256(_ url: URL) throws -> String {
        SHA256.hash(data: try Data(contentsOf: url)).map { String(format: "%02x", $0) }.joined()
    }
}

extension XCTestCase {
    /// A temp folder removed when the test ends.
    func makeFolder() throws -> URL {
        let url = try Fixtures.folder()
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }
}

@MainActor
func settle(_ isBusy: @MainActor () -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
    let deadline = Date().addingTimeInterval(60)
    while isBusy() {
        if Date() > deadline { XCTFail("job never finished", file: file, line: line); return }
        try? await Task.sleep(for: .milliseconds(10))
    }
}
