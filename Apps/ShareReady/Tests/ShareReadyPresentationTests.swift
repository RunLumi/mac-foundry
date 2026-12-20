import SwiftUI
import XCTest
@testable import ShareReady

final class ShareReadyPresentationTests: XCTestCase {
    func testTabsHaveStableTitlesSymbolsAndShortcuts() {
        XCTAssertEqual(ShareReadyTab.allCases, [.image, .pdf, .video])
        XCTAssertEqual(ShareReadyTab.image.title, "Image")
        XCTAssertEqual(ShareReadyTab.pdf.title, "PDF")
        XCTAssertEqual(ShareReadyTab.video.title, "Video")
        XCTAssertEqual(ShareReadyTab.image.systemImage, "photo")
        XCTAssertEqual(ShareReadyTab.pdf.systemImage, "doc")
        XCTAssertEqual(ShareReadyTab.video.systemImage, "film")
        XCTAssertEqual(ShareReadyTab.allCases.map(\.shortcut), ["1", "2", "3"])
        XCTAssertEqual(Set(ShareReadyTab.allCases.map(\.id)).count, 3)
    }

    func testReadbackTextBuildsEnglishSummariesWithMeasuredValues() {
        XCTAssertEqual(ShareReadyText.imageDimensions(width: 1200, height: 800), "1200 × 800 pixels")
        XCTAssertEqual(ShareReadyText.meetsLimit(bytes: 500_000), "Meets selected 500000 byte limit.")
        XCTAssertEqual(ShareReadyText.pdfReadback(pages: 4, dpi: 110), "4 pages · render target 110 dpi")
        XCTAssertTrue(ShareReadyText.pdfOriginal(bytes: 2_000_000).hasPrefix("Original: "))
        XCTAssertTrue(ShareReadyText.pdfOriginal(bytes: 2_000_000).contains("within selected byte limit"))
        XCTAssertTrue(ShareReadyText.videoReadback(duration: 1.25, preset: "720p").hasPrefix("1.25 seconds · "))
        XCTAssertTrue(ShareReadyText.videoReadback(duration: 1.25, preset: "720p").hasSuffix("preset"))
        XCTAssertTrue(ShareReadyText.videoOriginal(bytes: 2_000_000).hasPrefix("Original: "))
    }

    func testSavingsReportsWholePercentRoundedDown() {
        XCTAssertEqual(ShareReadyText.savings(sourceBytes: 1_000_000, outputBytes: 380_000), "62% smaller")
        XCTAssertEqual(ShareReadyText.savings(sourceBytes: 1_000_000, outputBytes: 0), "100% smaller")
        // 1/3 saved is 33.33…%, which must read as 33% rather than rounding up to 34%.
        XCTAssertEqual(ShareReadyText.savings(sourceBytes: 3_000, outputBytes: 2_000), "33% smaller")
    }

    func testSavingsBelowOnePercentIsNotReportedAsZero() {
        XCTAssertEqual(ShareReadyText.savings(sourceBytes: 1000, outputBytes: 999), "Less than 1% smaller")
    }

    func testSavingsNoSmallerWhenOutputIsEqualOrLarger() {
        XCTAssertEqual(ShareReadyText.savings(sourceBytes: 1000, outputBytes: 1000), "No smaller than the original")
        XCTAssertEqual(ShareReadyText.savings(sourceBytes: 1000, outputBytes: 1500), "No smaller than the original")
    }

    func testSavingsIsNilWithoutAPositiveSource() {
        XCTAssertNil(ShareReadyText.savings(sourceBytes: 0, outputBytes: 0))
        XCTAssertNil(ShareReadyText.savings(sourceBytes: 0, outputBytes: 500))
        XCTAssertNil(ShareReadyText.savings(sourceBytes: 1000, outputBytes: -1))
    }

    func testSizeChangeReadsAsOneSentenceWithAndWithoutSavings() {
        XCTAssertEqual(
            ShareReadyText.sizeChange(source: "1.2 MB", output: "450 KB", savings: "62% smaller"),
            "From 1.2 MB to 450 KB, 62% smaller")
        XCTAssertEqual(
            ShareReadyText.sizeChange(source: "1.2 MB", output: "450 KB", savings: nil),
            "From 1.2 MB to 450 KB")
    }

    func testRecoveryNoticeKeepsSingularAndPluralWording() {
        XCTAssertNil(ShareReadyRecoveryNotice.message(for: 0))
        XCTAssertEqual(
            ShareReadyRecoveryNotice.message(for: 1),
            "A temporary video preview from a previous session was removed. Your original video is unchanged; compress again to create a new preview."
        )
        XCTAssertEqual(
            ShareReadyRecoveryNotice.message(for: 3),
            "3 temporary video previews from previous sessions were removed. Your originals are unchanged; compress again to create new previews."
        )
    }
}
