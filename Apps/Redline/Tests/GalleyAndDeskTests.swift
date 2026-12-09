import AppKit
import SwiftUI
import XCTest
import FoundryCompare
import FoundryUI
@testable import Redline

@MainActor
final class GalleyAndDeskTests: RedlineTestCase {
    private func segments(_ result: CompareResult, _ kind: SegmentKind) -> [RedlineSegment] {
        result.paragraphs.flatMap(\.segments).filter { $0.kind == kind }
    }

    private func runs(of text: AttributedString, containing needle: String) -> [AttributedString.Runs.Run] {
        text.runs.filter { String(text[$0.range].characters).contains(needle) }
    }

    func testAttributedMarksDeletionsAndInsertions() async throws {
        let model = try await comparedModel("The Client shall pay in writing.", "The Client shall promptly pay.")
        let result = try XCTUnwrap(model.result)
        let paragraph = try XCTUnwrap(result.paragraphs.first { $0.hasChanges })
        let text = GalleyText.attributed(paragraph, selected: nil)
        let deleted = try XCTUnwrap(segments(result, .deleted).first?.text)
        let inserted = try XCTUnwrap(segments(result, .inserted).first?.text)
        let deletedRun = try XCTUnwrap(runs(of: text, containing: deleted).first)
        XCTAssertEqual(deletedRun.strikethroughStyle, .single)
        XCTAssertEqual(deletedRun.foregroundColor, Desk.deletion)
        let insertedRun = try XCTUnwrap(runs(of: text, containing: inserted).first)
        XCTAssertEqual(insertedRun.underlineStyle, .single)
        XCTAssertEqual(insertedRun.foregroundColor, Desk.insertion)
        XCTAssertTrue(text.runs.allSatisfy { $0.backgroundColor == nil }, "nothing selected, nothing highlighted")
    }

    func testAttributedHighlightsOnlySelectedChange() async throws {
        let model = try await comparedModel("one two three four five six", "one TWO three four FIVE six")
        let result = try XCTUnwrap(model.result)
        XCTAssertGreaterThanOrEqual(result.changes.count, 2)
        let paragraph = try XCTUnwrap(result.paragraphs.first)
        let text = GalleyText.attributed(paragraph, selected: 1)
        let highlighted = text.runs.filter { $0.backgroundColor != nil }
        XCTAssertFalse(highlighted.isEmpty)
        let ids = Set(paragraph.segments.filter { $0.changeID == 1 }.map(\.text))
        for run in highlighted {
            XCTAssertTrue(ids.contains(String(text[run.range].characters)), "only change 1 is highlighted")
        }
        XCTAssertTrue(GalleyText.attributed(paragraph, selected: 99).runs.allSatisfy { $0.backgroundColor == nil })
    }

    func testAttributedStylesMarkersAndUnchangedText() async throws {
        let model = try await comparedModel("alpha beta gamma", "alpha delta gamma")
        let result = try XCTUnwrap(model.result)
        let paragraph = try XCTUnwrap(result.paragraphs.first)
        let marker = try XCTUnwrap(paragraph.segments.first { $0.kind == .marker })
        let text = GalleyText.attributed(paragraph, selected: nil)
        let markerRun = try XCTUnwrap(runs(of: text, containing: marker.text).first)
        XCTAssertEqual(markerRun.foregroundColor, Desk.ochre)
        XCTAssertNotNil(markerRun.font)
        let plain = try XCTUnwrap(runs(of: text, containing: "alpha").first)
        XCTAssertNil(plain.strikethroughStyle)
        XCTAssertNil(plain.underlineStyle)
        XCTAssertNil(plain.foregroundColor)
    }

    func testSpokenFormSpellsOutMarks() async throws {
        let model = try await comparedModel("alpha beta gamma", "alpha delta gamma")
        let result = try XCTUnwrap(model.result)
        let paragraph = try XCTUnwrap(result.paragraphs.first)
        let spoken = GalleyText.spoken(paragraph)
        XCTAssertTrue(spoken.contains(" change 1: "))
        XCTAssertTrue(spoken.contains(" deleted: beta. "))
        XCTAssertTrue(spoken.contains(" inserted: delta. "))
        XCTAssertTrue(spoken.contains("alpha"))
        XCTAssertFalse(spoken.contains("["), "the visual proof mark is not read aloud")
    }

    private static let movedOriginal = """
    Alpha clause one governs the delivery schedule for all goods.

    Beta clause two governs payment terms and invoicing periods.

    Gamma clause three governs confidentiality of shared material.
    """
    private static let movedRevised = """
    Beta clause two governs payment terms and invoicing periods.

    Gamma clause three governs confidentiality of shared material.

    Alpha clause one governs the delivery schedule for all goods.
    """

    func testMovedParagraphsAndNotesAreStyledAndSpoken() async throws {
        let model = try await comparedModel(Self.movedOriginal, Self.movedRevised)
        let result = try XCTUnwrap(model.result)
        XCTAssertTrue(result.changes.contains { $0.kind == .move })
        let note = try XCTUnwrap(segments(result, .note).first)
        let moved = try XCTUnwrap(segments(result, .moved).first)
        let paragraph = try XCTUnwrap(result.paragraphs.first { $0.segments.contains(note) })
        let text = GalleyText.attributed(paragraph, selected: nil)
        let noteRun = try XCTUnwrap(runs(of: text, containing: note.text).first)
        // Notes use the legible secondary grey, not system .secondary (3.1:1 on white in light mode).
        XCTAssertEqual(noteRun.foregroundColor, Color(nsColor: FoundrySecondaryStyle.nsColor))
        XCTAssertNotNil(noteRun.font)
        let movedParagraph = try XCTUnwrap(result.paragraphs.first { $0.segments.contains(moved) })
        XCTAssertTrue(GalleyText.spoken(movedParagraph).contains(moved.text))
        XCTAssertTrue(GalleyText.spoken(paragraph).contains(note.text))
    }

    func testSpokenMarkerWithoutChangeIDHasEmptyNumber() async throws {
        let model = try await comparedModel("a b", "a c")
        let paragraph = try XCTUnwrap(model.result?.paragraphs.first)
        XCTAssertFalse(GalleyText.spoken(paragraph).contains("Optional"))
    }

    func testDeskVocabulary() {
        XCTAssertTrue(Desk.notice.hasPrefix("Text comparison only."))
        XCTAssertTrue(Desk.acceptedTypes.count >= 5, "pdf, docx, doc, rtf and text types resolve to UTTypes")
        XCTAssertTrue(Desk.acceptedTypes.contains(.pdf))
        XCTAssertTrue(Desk.acceptedTypes.contains(.plainText) || Desk.acceptedTypes.contains(.text))
        for appearance in [NSAppearance.Name.aqua, .darkAqua] {
            let resolved = resolve(Desk.ochre, appearance)
            XCTAssertNotNil(resolved)
        }
        XCTAssertNotEqual(resolve(Desk.ochre, .aqua), resolve(Desk.ochre, .darkAqua),
                          "ochre adapts to light and dark appearance")
    }

    private func resolve(_ color: Color, _ name: NSAppearance.Name) -> [CGFloat]? {
        var components: [CGFloat]?
        NSAppearance(named: name)?.performAsCurrentDrawingAppearance {
            if let rgb = NSColor(color).usingColorSpace(.sRGB) {
                components = [rgb.redComponent, rgb.greenComponent, rgb.blueComponent]
            }
        }
        return components
    }

    // MARK: Rendering smoke tests: bodies are evaluated through a real hosting view.

    private func render<V: View>(_ view: V, width: CGFloat = 900, height: CGFloat = 600) -> NSHostingView<V> {
        let host = NSHostingView(rootView: view)
        host.frame = NSRect(x: 0, y: 0, width: width, height: height)
        let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.15))
        host.layoutSubtreeIfNeeded()
        return host
    }

    private func width<V: View>(of host: NSHostingView<V>) -> CGFloat { host.fittingSize.width }

    func testSlotBarRendersEmptyAndFilled() throws {
        let model = CompareModel()
        _ = render(SlotBar(model: model), height: 120)
        model.place(try write("a.txt", "x"), in: .original)
        model.place(try write("b.docx", "x"), in: .revised)
        let host = render(SlotBar(model: model), height: 120)
        XCTAssertGreaterThan(width(of: host), 0)
        model.importing = .original
        XCTAssertEqual(model.importing, .original)
    }

    func testNotesAndGalleyRenderChanges() async throws {
        let model = try await comparedModel(Self.movedOriginal + "\n\nPay in writing.", Self.movedRevised + "\n\nPay promptly.")
        let result = try XCTUnwrap(model.result)
        _ = render(MarginNotes(result: result, selected: .constant(1)), width: 340, height: 500)
        _ = render(RedlineGalley(result: result, selected: 1))
        _ = render(RedlineGalley(result: result, selected: nil))
        for change in result.changes { _ = render(NoteRow(change: change), width: 320, height: 160) }
    }

    func testNotesAndGalleyRenderIdenticalResult() async throws {
        let model = try await comparedModel("same", "same")
        let result = try XCTUnwrap(model.result)
        _ = render(MarginNotes(result: result, selected: .constant(nil)), width: 340, height: 400)
        _ = render(RedlineGalley(result: result, selected: nil))
    }

    func testNoteRowRendersLongExcerptsAndLocationlessChange() async throws {
        let long = String(repeating: "lengthy ", count: 40)
        let model = try await comparedModel("start \(long) end", "start end \(long) extra")
        let result = try XCTUnwrap(model.result)
        for change in result.changes { _ = render(NoteRow(change: change), width: 320, height: 200) }
        XCTAssertFalse(result.changes.isEmpty)
    }

    func testDeskPiecesRender() async throws {
        let model = CompareModel()
        _ = render(EmptyDesk(ready: false) {}, height: 400)
        _ = render(EmptyDesk(ready: true) {}, height: 400)
        _ = render(StatusLine(model: model), height: 120)
        model.slotMessage = "Not a supported file"
        _ = render(StatusLine(model: model), height: 120)
        _ = render(BusyDesk(model: model), height: 200)

        let compared = try await comparedModel("a b c", "a x c")
        _ = render(StatusLine(model: compared), height: 120)
        compared.export()
        _ = render(BusyDesk(model: compared), height: 200)
        compared.cancel()
        await waitUntilIdle(compared)
    }

    func testBenchViewRendersEmptyDesk() {
        _ = render(BenchView(), width: 1180, height: 760)
    }
}
