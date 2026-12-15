import CoreGraphics
import Foundation
import ImageIO
import XCTest
@testable import ScreenText

final class ScreenTextPreviewTests: XCTestCase {
    func testPreviewIsDecodableAndBounded() throws {
        let input = try makePNG(width: 2400, height: 1200)
        let output = try ScreenshotOCR.previewJPEG(from: input)
        let source = try XCTUnwrap(CGImageSourceCreateWithData(output as CFData, nil))
        let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source, 0, nil))

        XCTAssertEqual(image.width, 1600)
        XCTAssertEqual(image.height, 800)
        XCTAssertLessThan(output.count, 2_000_000)
    }

    func testPreviewRejectsMalformedImage() {
        XCTAssertThrowsError(try ScreenshotOCR.previewJPEG(from: Data("not an image".utf8)))
    }

    private func makePNG(width: Int, height: Int) throws -> Data {
        let context = try XCTUnwrap(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(CGColor(red: 0.1, green: 0.4, blue: 0.8, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try XCTUnwrap(context.makeImage())
        let output = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(output, "public.png" as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        return output as Data
    }
}
