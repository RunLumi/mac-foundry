import Foundation
import XCTest
@testable import ShareReady

final class ShareReadyInputTests: XCTestCase {
    // MARK: Drop acceptance

    func testDroppedSingleImageFileIsAccepted() {
        for name in ["photo.jpg", "scan.PNG", "holiday.heic"] {
            let url = URL(fileURLWithPath: "/Users/tester/Pictures/\(name)")
            XCTAssertEqual(ShareReadyInput.droppedImage(from: [url]), url, name)
        }
    }

    func testDropRejectsZeroOrSeveralURLs() {
        let first = URL(fileURLWithPath: "/Users/tester/a.jpg")
        let second = URL(fileURLWithPath: "/Users/tester/b.jpg")
        XCTAssertNil(ShareReadyInput.droppedImage(from: []))
        XCTAssertNil(ShareReadyInput.droppedImage(from: [first, second]))
    }

    func testDropRejectsFolders() {
        let folder = URL(fileURLWithPath: "/Users/tester/Pictures", isDirectory: true)
        XCTAssertNil(ShareReadyInput.droppedImage(from: [folder]))
    }

    func testDropRejectsNonFileURLs() {
        let web = URL(string: "https://example.com/photo.jpg")!
        XCTAssertNil(ShareReadyInput.droppedImage(from: [web]))
    }

    func testDropRejectsNonImageFiles() {
        XCTAssertNil(ShareReadyInput.droppedImage(from: [URL(fileURLWithPath: "/Users/tester/notes.txt")]))
    }

    func testDropRejectsFilesWithoutExtension() {
        XCTAssertNil(ShareReadyInput.droppedImage(from: [URL(fileURLWithPath: "/Users/tester/photo")]))
    }

    // MARK: Output names

    func testOutputNameAppendsShareReadySuffixToStem() {
        XCTAssertEqual(
            ShareReadyNaming.outputName(for: URL(fileURLWithPath: "/Users/tester/Holiday.heic"), ext: "jpg"),
            "Holiday-shareready.jpg")
    }

    func testOutputNameFallsBackWithoutSource() {
        XCTAssertEqual(ShareReadyNaming.outputName(for: nil, ext: "jpg"), "ShareReady.jpg")
        XCTAssertEqual(ShareReadyNaming.outputName(for: nil, ext: "pdf"), "ShareReady.pdf")
    }

    func testOutputNameFallsBackForWhitespaceOnlyStem() {
        XCTAssertEqual(
            ShareReadyNaming.outputName(for: URL(fileURLWithPath: "/Users/tester/   .jpg"), ext: "jpg"),
            "ShareReady.jpg")
    }

    func testOutputNameTrimsStemWhitespace() {
        XCTAssertEqual(
            ShareReadyNaming.outputName(for: URL(fileURLWithPath: "/Users/tester/  Trip  .png"), ext: "jpg"),
            "Trip-shareready.jpg")
    }

    func testOutputNameCapsLongStemAt120Characters() {
        let stem = String(repeating: "a", count: 150)
        let name = ShareReadyNaming.outputName(for: URL(fileURLWithPath: "/Users/tester/\(stem).jpg"), ext: "jpg")
        XCTAssertEqual(name, String(repeating: "a", count: 120) + "-shareready.jpg")
    }

    func testOutputNameNeverEqualsAlreadySuffixedSource() {
        let source = URL(fileURLWithPath: "/Users/tester/x-shareready.jpg")
        XCTAssertEqual(ShareReadyNaming.outputName(for: source, ext: "jpg"), "x-shareready-2.jpg")
        XCTAssertNotEqual(ShareReadyNaming.outputName(for: source, ext: "jpg"), source.lastPathComponent)
    }

    func testOutputNameDoesNotStackSuffixesCaseInsensitively() {
        XCTAssertEqual(
            ShareReadyNaming.outputName(for: URL(fileURLWithPath: "/Users/tester/X-ShareReady.jpg"), ext: "jpg"),
            "X-shareready-2.jpg")
    }

    func testOutputNameLowercasesExtension() {
        XCTAssertEqual(
            ShareReadyNaming.outputName(for: URL(fileURLWithPath: "/Users/tester/clip.mov"), ext: "MP4"),
            "clip-shareready.mp4")
    }

    // MARK: Custom budget

    func testBudgetConvertsKilobytesAndMegabytesDecimally() {
        XCTAssertEqual(ShareReadyBudget.bytes(value: 750, unit: .kilobytes), 750_000)
        XCTAssertEqual(ShareReadyBudget.bytes(value: 25, unit: .megabytes), 25_000_000)
        XCTAssertEqual(ShareReadyBudget.bytes(value: 1.5, unit: .megabytes), 1_500_000)
        XCTAssertEqual(ShareReadyBudget.bytes(value: 2.3, unit: .megabytes), 2_300_000)
    }

    func testBudgetAcceptsBothBounds() {
        XCTAssertEqual(ShareReadyBudget.bytes(value: 20, unit: .kilobytes), 20_000)
        XCTAssertEqual(ShareReadyBudget.bytes(value: 100, unit: .megabytes), 100_000_000)
    }

    func testBudgetRejectsValuesOutsideRange() {
        XCTAssertNil(ShareReadyBudget.bytes(value: 19.9, unit: .kilobytes))
        XCTAssertNil(ShareReadyBudget.bytes(value: 100.1, unit: .megabytes))
    }

    func testBudgetRejectsZeroNegativeAndNonFiniteValues() {
        XCTAssertNil(ShareReadyBudget.bytes(value: 0, unit: .megabytes))
        XCTAssertNil(ShareReadyBudget.bytes(value: -5, unit: .megabytes))
        XCTAssertNil(ShareReadyBudget.bytes(value: .infinity, unit: .megabytes))
        XCTAssertNil(ShareReadyBudget.bytes(value: .nan, unit: .kilobytes))
    }

    func testBudgetUnitsHaveStableRawValues() {
        XCTAssertEqual(ShareReadyBudget.Unit.allCases, [.kilobytes, .megabytes])
    }
}
