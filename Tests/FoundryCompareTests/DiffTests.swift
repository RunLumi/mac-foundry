import Testing
import Foundation
@testable import FoundryCompare

private func compare(_ old: [String], _ new: [String], options: CompareOptions = .init()) throws -> CompareResult {
    try DocumentComparer(options: options).compare(SyntheticContract.document(old, name: "v1.txt", options: options),
                                                    SyntheticContract.document(new, name: "v2.txt", options: options))
}

private func text(_ result: CompareResult, _ kind: SegmentKind) -> [String] {
    result.paragraphs.flatMap(\.segments).filter { $0.kind == kind }.map(\.text)
}

@Test func identicalDocumentsProduceZeroChanges() throws {
    let result = try compare(SyntheticContract.original, SyntheticContract.original)
    #expect(result.isIdentical)
    #expect(result.summary.totalChanges == 0 && result.summary.wordsAdded == 0 && result.summary.wordsRemoved == 0)
    #expect(result.paragraphs.count == SyntheticContract.original.count)
    #expect(result.paragraphs.allSatisfy { !$0.hasChanges })
}

@Test func insertionHunk() throws {
    let result = try compare(["The Client shall pay each invoice."], ["The Client shall promptly pay each invoice."])
    let change = try #require(result.changes.first)
    #expect(result.changes.count == 1)
    #expect(change.kind == .insertion && change.insertedText == "promptly" && change.deletedText.isEmpty)
    #expect(change.contextBefore == "The Client shall" && change.contextAfter == "pay each invoice.")
    #expect(change.original == nil && change.revised == DocumentLocation(paragraph: 1, page: nil))
    #expect(result.summary.wordsAdded == 1 && result.summary.insertions == 1)
}

@Test func deletionHunk() throws {
    let result = try compare(["Notice must be given in writing by post."], ["Notice must be given by post."])
    let change = try #require(result.changes.first)
    #expect(result.changes.count == 1)
    #expect(change.kind == .deletion && change.deletedText == "in writing" && change.wordsRemoved == 2)
    #expect(change.revised == nil && change.original?.paragraph == 1)
    #expect(text(result, .deleted) == ["in writing"])
}

@Test func replacementAcrossPunctuationIsOneHunk() throws {
    let result = try compare(["Pay within thirty (30) days."], ["Pay within forty-five (45) days."])
    let change = try #require(result.changes.first)
    #expect(result.changes.count == 1)
    #expect(change.kind == .replacement)
    #expect(change.deletedText == "thirty (30" && change.insertedText == "forty-five (45")
    #expect(change.wordsRemoved == 2 && change.wordsAdded == 2)
    let segments = try #require(result.paragraphs.first?.segments)
    #expect(segments.map(\.kind) == [.unchanged, .marker, .unchanged, .deleted, .unchanged, .inserted, .unchanged])
    #expect(segments.map(\.text).joined() == "Pay within [1] thirty (30 forty-five (45) days.")
}

@Test func contractRevisionReportsEachChangeWithLocation() throws {
    let result = try compare(SyntheticContract.original, SyntheticContract.revised)
    #expect(result.changes.map(\.kind) == [.replacement, .deletion, .insertion, .move])
    #expect(result.changes.map(\.id) == [1, 2, 3, 4])
    let summary = result.summary
    let counts: [Int] = [summary.insertions, summary.deletions, summary.replacements, summary.moves]
    #expect(counts == [1, 1, 1, 1])
    #expect(summary.wordsRemoved == 2 + 7 && summary.wordsAdded == 2 + 12)
    #expect(result.changes[0].original == DocumentLocation(paragraph: 4, page: nil))
    #expect(result.changes[1].deletedText == "and use it only for this Agreement")
    #expect(result.changes[2].insertedText.hasPrefix("5A. Insurance."))
    #expect(result.changes[2].revised == DocumentLocation(paragraph: 8, page: nil))
    let move = result.changes[3]
    #expect(move.movedText.hasPrefix("6. Termination") || move.movedText.hasPrefix("7. Governing"))
    #expect(move.wordsAdded == 0 && move.wordsRemoved == 0)
    #expect(summary.countsLabel == "4 changes: 1 insertions, 1 deletions, 1 replacements, 1 moves")
}

@Test func movedParagraphIsOneChangeNotDeletionPlusInsertion() throws {
    let result = try compare(SyntheticContract.original, SyntheticContract.revised)
    let move = try #require(result.changes.first { $0.kind == .move })
    #expect(text(result, .moved).count == 1)
    let notes = text(result, .note)
    #expect(notes.count == 2 && notes.contains { $0.hasPrefix("Moved from original ¶") }
            && notes.contains { $0.hasPrefix("Moved to revised ¶") })
    #expect(!text(result, .deleted).contains { $0.contains("Termination") || $0.contains("Governing") })
    #expect(result.paragraphs[move.redlineParagraph].changeIDs == [move.id])
}

@Test func movedAndEditedParagraphIsNotAMove() throws {
    let old = ["Alpha clause stays here.", "Bravo clause about payment terms.", "Charlie clause closes."]
    let new = ["Alpha clause stays here.", "Charlie clause closes.", "Bravo clause about revised payment terms."]
    let result = try compare(old, new)
    #expect(!result.changes.contains { $0.kind == .move })
    #expect(result.summary.wordsAdded > 0 && result.summary.wordsRemoved > 0)
}

@Test func paragraphBreaksAndWhitespaceAreNotChanges() throws {
    let old = ["1. Fees. The Client shall pay   each invoice", "within thirty (30) days of receipt."]
    let new = ["1. Fees. The Client shall pay each invoice within thirty (30) days of receipt."]
    #expect(try compare(old, new).isIdentical)
}

@Test func quoteStylesCompareEqualUnlessFoldingIsOff() throws {
    let old = ["The \u{201C}Supplier\u{201D} isn\u{2019}t liable."], new = ["The \"Supplier\" isn't liable."]
    #expect(try compare(old, new).isIdentical)
    let strict = CompareOptions(normalization: NormalizationOptions(foldQuotes: false))
    #expect(try compare(old, new, options: strict).changes.count == 2)
}

@Test func wholeParagraphRewriteShowsDeletionThenInsertion() throws {
    let result = try compare(["Keep.", "Old wording entirely.", "End."], ["Keep.", "Fresh text instead.", "End."])
    #expect(result.changes.count == 1 && result.changes[0].kind == .replacement)
    let segments = result.paragraphs[1].segments.filter { $0.kind == .deleted || $0.kind == .inserted }
    #expect(segments.map(\.kind) == [.deleted, .inserted])
    #expect(result.paragraphs.count == 3)
}

@Test func compareChecksCancellation() async throws {
    let doc = try SyntheticContract.document(LongContract.paragraphs(words: 4_000))
    let task = Task { () throws -> CompareResult in
        while !Task.isCancelled { await Task.yield() }
        return try DocumentComparer().compare(doc, doc)
    }
    task.cancel()
    await #expect(throws: CancellationError.self) { _ = try await task.value }
}
