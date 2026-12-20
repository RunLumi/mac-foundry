import AppKit
import SwiftUI
import XCTest
@testable import ShareReady

@MainActor
final class ImageStationPartsTests: XCTestCase {
    // MARK: - Size choice

    func testDefaultChoiceIsTheSmallestPreset() {
        let choice = ImageBudgetChoice()
        XCTAssertEqual(choice.tag, 500_000)
        XCTAssertEqual(choice.effectiveLimit, 500_000)
    }

    func testSelectingAPresetSetsTheLimit() {
        let choice = ImageBudgetChoice().selecting(2_000_000)
        XCTAssertFalse(choice.useCustom)
        XCTAssertEqual(choice.tag, 2_000_000)
        XCTAssertEqual(choice.effectiveLimit, 2_000_000)
    }

    func testSelectingCustomUsesTheTypedValueAndUnit() {
        var choice = ImageBudgetChoice().selecting(ImageBudgetChoice.customTag)
        XCTAssertEqual(choice.tag, ImageBudgetChoice.customTag)
        XCTAssertEqual(choice.effectiveLimit, 750_000)
        choice.customValue = 25
        choice.customUnit = .megabytes
        XCTAssertEqual(choice.effectiveLimit, 25_000_000)
    }

    func testInvalidCustomValueHasNoLimit() {
        var choice = ImageBudgetChoice().selecting(ImageBudgetChoice.customTag)
        choice.customValue = 5
        XCTAssertNil(choice.effectiveLimit)
        choice.customValue = 101
        choice.customUnit = .megabytes
        XCTAssertNil(choice.effectiveLimit)
    }

    func testReturningToAPresetKeepsTheCustomValueForLater() {
        var custom = ImageBudgetChoice().selecting(ImageBudgetChoice.customTag)
        custom.customValue = 900
        let preset = custom.selecting(1_000_000)
        XCTAssertEqual(preset.effectiveLimit, 1_000_000)
        XCTAssertEqual(preset.selecting(ImageBudgetChoice.customTag).effectiveLimit, 900_000)
    }

    func testUnknownTagIsIgnored() {
        let choice = ImageBudgetChoice().selecting(1_000_000)
        XCTAssertEqual(choice.selecting(123), choice)
    }

    // MARK: - Views render

    private func render<V: View>(_ view: V) -> NSHostingView<V> {
        let host = NSHostingView(rootView: view)
        host.frame = NSRect(x: 0, y: 0, width: 420, height: 160)
        host.layoutSubtreeIfNeeded()
        return host
    }

    func testByteChangeRowRendersWithAndWithoutSavings() {
        XCTAssertGreaterThan(render(ByteChangeRow(sourceBytes: 1_000_000, outputBytes: 380_000)).fittingSize.width, 0)
        XCTAssertGreaterThan(render(ByteChangeRow(sourceBytes: 0, outputBytes: 10)).fittingSize.width, 0)
    }

    func testCustomSizeControlsRenderValidAndInvalid() {
        for valid in [true, false] {
            let view = CustomSizeControls(value: .constant(750), unit: .constant(.kilobytes), isValid: valid)
            XCTAssertGreaterThan(render(view).fittingSize.height, 0)
        }
    }

    func testDropHighlightRenders() {
        XCTAssertGreaterThan(render(ImageDropHighlight()).fittingSize.width, 0)
    }
}
