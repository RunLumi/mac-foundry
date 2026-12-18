import SwiftUI
import XCTest
import FoundryDocuments
@testable import PrintPreflight

/// Renders the inspector views off-screen (no window is shown) so their bodies and the diagram run.
@MainActor
final class GeometryViewTests: XCTestCase {
    private func render<V: View>(_ view: V, width: CGFloat = 280, height: CGFloat = 520) throws -> CGImage {
        let renderer = ImageRenderer(content: view.frame(width: width, height: height))
        renderer.scale = 1
        return try XCTUnwrap(renderer.cgImage, "the view rendered nothing")
    }

    private func geometry(topBleedMM: Double, explicit: Bool = true) -> PageGeometry {
        let three = 3 * 72 / 25.4
        let trim = CGRect(x: 20, y: 20, width: 595, height: 842)
        let bleed = CGRect(x: trim.minX - three, y: trim.minY - three,
                           width: trim.width + 2 * three, height: trim.height + three + topBleedMM * 72 / 25.4)
        return PageGeometry(page: 2, media: CGRect(x: 0, y: 0, width: 635, height: 882), bleed: bleed, trim: trim,
                            trimExplicit: explicit, bleedExplicit: explicit)
    }

    func testDetailsRenderWithAShortEdge() throws {
        let image = try render(GeometryDetails(geometry: geometry(topBleedMM: 0), requiredMM: 3))
        XCTAssertEqual(image.width, 280)
    }

    func testDetailsRenderWithFallbackBoxesNote() throws {
        let image = try render(GeometryDetails(geometry: geometry(topBleedMM: 5, explicit: false), requiredMM: 3))
        XCTAssertGreaterThan(image.height, 0)
    }

    func testInspectorEmptyStateRenders() throws {
        let image = try render(GeometryInspector(finding: nil, url: nil, requiredMM: 3))
        XCTAssertEqual(image.height, 520)
    }

    func testInspectorWithAFileFindingAndNoURLStaysEmpty() throws {
        let finding = PreflightFinding(level: .review, file: "Flyer.pdf", page: nil, message: "NOT CHECKED")
        let image = try render(GeometryInspector(finding: finding, url: nil, requiredMM: 3))
        XCTAssertGreaterThan(image.width, 0)
    }

    func testSentenceNamesTheShortEdgeAndRequirement() {
        let sentence = GeometryText.sentence(geometry(topBleedMM: 0), requiredMM: 3)
        XCTAssertTrue(sentence.contains("(short)"), sentence)
        XCTAssertTrue(sentence.hasPrefix("Page 2."), sentence)
    }
}
