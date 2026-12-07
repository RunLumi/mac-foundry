import Testing
import Foundation
@testable import FoundryCompare

/// Sanity bounds, not benchmarks: debug build, whatever machine runs the tests.
private let budget = Duration.seconds(20)

@Test func twentyThousandWordsWithFiftyEditsDiffQuickly() throws {
    let base = LongContract.paragraphs(words: 20_000)
    let original = try SyntheticContract.document(base)
    let revised = try SyntheticContract.document(LongContract.edited(base, count: 50, stride: 8))
    #expect(original.paragraphs.count == 400)
    let clock = ContinuousClock()
    var result: CompareResult?
    let elapsed = try clock.measure { result = try DocumentComparer().compare(original, revised) }
    let summary = try #require(result?.summary)
    #expect(summary.replacements == 50 && summary.totalChanges == 50)
    #expect(summary.wordsAdded == 50 && summary.wordsRemoved == 50)
    #expect(elapsed < budget, "took \(elapsed)")
}

/// No paragraph anchors at all (every paragraph boundary differs), so the bounded token path runs.
@Test func reflowedTwentyThousandWordsStillFindsEveryEdit() throws {
    let base = LongContract.paragraphs(words: 20_000)
    let edited = LongContract.edited(base, count: 50, stride: 8)
    let merged = stride(from: 0, to: edited.count, by: 20).map { edited[$0..<min($0 + 20, edited.count)].joined(separator: " ") }
    let original = try SyntheticContract.document(base)
    let revised = try SyntheticContract.document(merged)
    let clock = ContinuousClock()
    var result: CompareResult?
    let elapsed = try clock.measure { result = try DocumentComparer().compare(original, revised) }
    let summary = try #require(result?.summary)
    #expect(summary.totalChanges == 50 && summary.replacements == 50)
    #expect(elapsed < budget, "took \(elapsed)")
}

@Test func unrelatedDocumentsStayBounded() throws {
    let original = try SyntheticContract.document(LongContract.paragraphs(words: 10_000, seed: 1))
    let revised = try SyntheticContract.document(LongContract.paragraphs(words: 10_000, seed: 2))
    let clock = ContinuousClock()
    var result: CompareResult?
    let elapsed = try clock.measure { result = try DocumentComparer().compare(original, revised) }
    #expect((result?.summary.totalChanges ?? 0) > 0)
    #expect(elapsed < budget, "took \(elapsed)")
}
