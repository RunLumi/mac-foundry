import XCTest
@testable import PrintPreflight

final class GeometryDiagramTests: XCTestCase {
    private let media = CGRect(x: 0, y: 0, width: 200, height: 300)
    private let bleed = CGRect(x: 10, y: 10, width: 180, height: 280)
    private let trim = CGRect(x: 20, y: 20, width: 160, height: 260)

    func testLayoutKeepsAspectRatioAndCentres() throws {
        let layout = try XCTUnwrap(GeometryDiagram.layout(media: media, bleed: bleed, trim: trim,
                                                          in: CGSize(width: 228, height: 328), padding: 14))
        // Scale 1: the canvas minus padding fits the media exactly.
        XCTAssertEqual(layout.media, CGRect(x: 14, y: 14, width: 200, height: 300))
        XCTAssertEqual(layout.trim.width / layout.trim.height, trim.width / trim.height, accuracy: 0.0001)
    }

    func testLayoutFlipsToTopLeftOrigin() throws {
        let layout = try XCTUnwrap(GeometryDiagram.layout(media: media, bleed: bleed, trim: trim,
                                                          in: CGSize(width: 228, height: 328), padding: 14))
        // Trim top edge (PDF maxY 280) sits 20 pt below the media top (PDF maxY 300).
        XCTAssertEqual(layout.trim.minY, 14 + 20, accuracy: 0.0001)
        XCTAssertEqual(layout.bleed.minX, 14 + 10, accuracy: 0.0001)
    }

    func testWideCanvasLimitsByHeight() throws {
        let layout = try XCTUnwrap(GeometryDiagram.layout(media: media, bleed: bleed, trim: trim,
                                                          in: CGSize(width: 1000, height: 160), padding: 5))
        XCTAssertEqual(layout.media.height, 150, accuracy: 0.0001)
        XCTAssertEqual(layout.media.midX, 500, accuracy: 0.0001)
    }

    func testEmptyGeometryOrTinyCanvasHasNoLayout() {
        XCTAssertNil(GeometryDiagram.layout(media: .zero, bleed: .zero, trim: .zero, in: CGSize(width: 200, height: 200)))
        XCTAssertNil(GeometryDiagram.layout(media: media, bleed: bleed, trim: trim, in: CGSize(width: 20, height: 20)))
    }

    func testBleedOutsideMediaStillFits() throws {
        let wide = CGRect(x: -10, y: -10, width: 220, height: 320)
        let layout = try XCTUnwrap(GeometryDiagram.layout(media: media, bleed: wide, trim: trim,
                                                          in: CGSize(width: 248, height: 348), padding: 14))
        XCTAssertEqual(layout.bleed, CGRect(x: 14, y: 14, width: 220, height: 320))
    }

    func testShortEdgeSegments() {
        let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
        XCTAssertEqual(GeometryDiagram.segment(.top, of: rect).0, CGPoint(x: 10, y: 20))
        XCTAssertEqual(GeometryDiagram.segment(.top, of: rect).1, CGPoint(x: 40, y: 20))
        XCTAssertEqual(GeometryDiagram.segment(.bottom, of: rect).0.y, 60)
        XCTAssertEqual(GeometryDiagram.segment(.left, of: rect).1, CGPoint(x: 10, y: 60))
        XCTAssertEqual(GeometryDiagram.segment(.right, of: rect).0.x, 40)
    }

    func testShortValueNeverRoundsUpToTheRequirement() {
        XCTAssertEqual(GeometryText.mm(2.9999, short: true), (2.99).formatted(.number.precision(.fractionLength(1...2))))
        XCTAssertEqual(GeometryText.mm(3.0, short: false), (3.0).formatted(.number.precision(.fractionLength(1))))
    }
}
