import CoreGraphics
import CoreText
import Foundation
import ImageIO
import Vision
import XCTest
@testable import ScreenText

final class ScreenTextOCRAccuracyTests: XCTestCase {
    private let language = "en-US"
    private let expectedText = "ORDER 4821 PAID"

    func testSyntheticScreenshotRecognitionCharacterError() throws {
        let request = VNRecognizeTextRequest()
        guard try request.supportedRecognitionLanguages().contains(language) else {
            throw XCTSkip("Vision does not expose \(language) on this macOS version.")
        }

        let result = try recognizeWhenVisionModelIsAvailable(try makeScreenshot(text: expectedText), language: language)
        XCTAssertLessThanOrEqual(characterErrorRate(expectedText, result.text), 0.10,
                                  "Synthetic fixture CER exceeded 10%: got \(result.text.debugDescription).")
        XCTAssertFalse(result.previewJPEG.isEmpty)
    }

    func testExifRotatedScreenshotIsRecognizedUpright() throws {
        let request = VNRecognizeTextRequest()
        guard try request.supportedRecognitionLanguages().contains(language) else {
            throw XCTSkip("Vision does not expose \(language) on this macOS version.")
        }

        let result = try recognizeWhenVisionModelIsAvailable(
            try makeScreenshot(text: expectedText, exifOrientation: 6),
            language: language
        )
        let previewSource = try XCTUnwrap(CGImageSourceCreateWithData(result.previewJPEG as CFData, nil))
        let preview = try XCTUnwrap(CGImageSourceCreateImageAtIndex(previewSource, 0, nil))

        XCTAssertGreaterThan(preview.width, preview.height, "The preview should apply the source EXIF rotation.")
        XCTAssertLessThanOrEqual(characterErrorRate(expectedText, result.text), 0.10,
                                  "EXIF-oriented fixture CER exceeded 10%: got \(result.text.debugDescription).")
    }

    func testLanguageMenuUsesAvailableVisionIdentifiers() throws {
        let supported = try ScreenshotOCR.supportedRecognitionLanguages()
        let options = ScreenTextLanguages.available(from: supported)
        let supportedSet = Set(supported)

        XCTAssertTrue(options.contains { $0.identifier == "en-US" })
        XCTAssertTrue(options.allSatisfy { supportedSet.contains($0.identifier) })
        XCTAssertEqual(
            ScreenTextLanguages.choices.first { $0.title == "Vietnamese" }?.identifier,
            "vi-VT"
        )
        XCTAssertFalse(ScreenTextLanguages.choices.contains { $0.identifier == "vi-VN" })
        print("ScreenText menu locales available on this macOS: " + options.map(\.identifier).joined(separator: ", "))
        let unavailable = ScreenTextLanguages.choices
            .filter { !supportedSet.contains($0.identifier) }
            .map(\.identifier)
        print("ScreenText menu locales unavailable on this macOS: " + unavailable.joined(separator: ", "))
    }

    func testSyntheticScreenshotsMeetCharacterErrorBoundForAvailableMenuLocales() throws {
        let fixtures = [
            "en-US": "ORDER 4821 PAID",
            "vi-VT": "HÓA ĐƠN SỐ 4821",
            "ja-JP": "注文番号 4821 支払済",
            "zh-Hans": "订单编号 4821 已付款",
            "fr-FR": "RÉSUMÉ DE COMMANDE 4821",
            "de-DE": "BESTELLUNG NUMMER 4821",
            "es-ES": "PEDIDO PAGADO 4821"
        ]
        let supported = try ScreenshotOCR.supportedRecognitionLanguages()
        let options = ScreenTextLanguages.available(from: supported)
        XCTAssertTrue(options.contains { $0.identifier == "en-US" })
        XCTAssertTrue(options.allSatisfy { fixtures[$0.identifier] != nil })

        for option in options {
            let expected = try XCTUnwrap(fixtures[option.identifier])
            let result = try recognizeWhenVisionModelIsAvailable(
                makeScreenshot(text: expected),
                language: option.identifier
            )
            let errorRate = characterErrorRate(expected, result.text)
            print(String(format: "ScreenText OCR CER %@ %.3f: %@", option.identifier as NSString, errorRate, result.text as NSString))
            XCTAssertLessThanOrEqual(
                errorRate,
                0.10,
                "\(option.identifier) synthetic fixture CER exceeded 10%: \(result.text.debugDescription)"
            )
        }
    }

    func testUnsupportedLanguageIsRejectedBeforeRecognition() throws {
        let screenshot = try makeScreenshot(text: expectedText)
        XCTAssertThrowsError(try ScreenshotOCR.recognize(screenshot, language: "zz-ZZ")) { error in
            XCTAssertTrue(error.localizedDescription.contains("Language unavailable"), error.localizedDescription)
        }
    }

    func testVisionFailureCopyIsLocalAndActionable() {
        XCTAssertEqual(
            ScreenTextRecognitionError.unavailable.localizedDescription,
            "Vision could not complete local text recognition. Your source image is unchanged; try again or choose Auto."
        )
    }

    func testMalformedInputIsRejectedByRecognition() {
        XCTAssertThrowsError(try ScreenshotOCR.recognize(Data("not an image".utf8), language: language))
    }

    func testCharacterErrorRateCountsWordBoundariesButCollapsesWhitespaceRuns() {
        XCTAssertEqual(characterErrorRate("AB CD", "ABCD"), 0.2, accuracy: 0.0001)
        XCTAssertEqual(characterErrorRate(" AB   CD\n", "AB CD"), 0, accuracy: 0.0001)
    }

    private func recognizeWhenVisionModelIsAvailable(_ bytes: Data, language: String) throws -> OCRPayload {
        do {
            return try ScreenshotOCR.recognize(bytes, language: language)
        } catch let error as ScreenTextRecognitionError {
            #if SCREEN_TEXT_ALLOW_VISION_MODEL_SKIP
            throw XCTSkip("Vision's local recognition model is unavailable on this host; OCR accuracy is unverified.")
            #else
            throw error
            #endif
        }
    }

    private func makeScreenshot(text: String, exifOrientation: Int? = nil) throws -> Data {
        let uprightWidth = 1400
        let uprightHeight = 320
        let storageWidth = exifOrientation == 6 ? uprightHeight : uprightWidth
        let storageHeight = exifOrientation == 6 ? uprightWidth : uprightHeight
        let context = try XCTUnwrap(CGContext(
            data: nil,
            width: storageWidth,
            height: storageHeight,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(CGColor(gray: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: storageWidth, height: storageHeight))

        if exifOrientation == 6 {
            context.translateBy(x: 0, y: CGFloat(storageHeight))
            context.rotate(by: -.pi / 2)
        }

        let font = CTFontCreateWithName("Helvetica-Bold" as CFString, 72, nil)
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(rawValue: kCTFontAttributeName as String): font,
            NSAttributedString.Key(rawValue: kCTForegroundColorAttributeName as String): CGColor(gray: 0.02, alpha: 1)
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
        let bounds = CTLineGetBoundsWithOptions(line, [])
        context.textPosition = CGPoint(
            x: (CGFloat(uprightWidth) - bounds.width) / 2 - bounds.minX,
            y: (CGFloat(uprightHeight) - bounds.height) / 2 - bounds.minY
        )
        CTLineDraw(line, context)

        let image = try XCTUnwrap(context.makeImage())
        let output = NSMutableData()
        let outputType = exifOrientation == nil ? "public.png" : "public.jpeg"
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(output, outputType as CFString, 1, nil))
        var properties: [CFString: Any] = [:]
        if let exifOrientation {
            properties[kCGImagePropertyOrientation] = exifOrientation
            properties[kCGImageDestinationLossyCompressionQuality] = 0.98
        }
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw NSError(domain: "ScreenTextOCRAccuracyTests", code: 1)
        }
        return output as Data
    }

    private func characterErrorRate(_ expected: String, _ actual: String) -> Double {
        let reference = normalized(expected)
        let recognized = normalized(actual)
        guard !reference.isEmpty else { return 1 }
        return Double(levenshteinDistance(reference, recognized)) / Double(reference.count)
    }

    private func normalized(_ text: String) -> [Character] {
        var output: [Character] = []
        var pendingSpace = false
        for character in text.uppercased() {
            if character.isWhitespace {
                pendingSpace = !output.isEmpty
                continue
            }
            if pendingSpace { output.append(" ") }
            output.append(character)
            pendingSpace = false
        }
        return output
    }

    private func levenshteinDistance(_ source: [Character], _ target: [Character]) -> Int {
        var previous = Array(0...target.count)
        for (sourceIndex, sourceCharacter) in source.enumerated() {
            var current = Array(repeating: 0, count: target.count + 1)
            current[0] = sourceIndex + 1
            for (targetIndex, targetCharacter) in target.enumerated() {
                let substitutionCost = sourceCharacter == targetCharacter ? 0 : 1
                current[targetIndex + 1] = min(
                    current[targetIndex] + 1,
                    min(previous[targetIndex + 1] + 1, previous[targetIndex] + substitutionCost)
                )
            }
            previous = current
        }
        return previous[target.count]
    }
}
