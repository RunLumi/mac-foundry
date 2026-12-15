import Foundation

struct Match: Equatable, Sendable {
    let a: Int
    let b: Int
}

/// Aligns two sequences of interned IDs and returns matched index pairs in increasing order.
///
/// Small regions use Swift's `CollectionDifference` (a Myers diff), which gives a minimal edit script.
/// Its memory grows with the square of the number of edits, so larger regions are first split at
/// "unique anchors": items that occur exactly once on each side, kept in order by a longest
/// increasing subsequence (the patience-diff idea). Each piece is then aligned the same way.
/// A large region with no unique anchor at all is reported as entirely replaced rather than risk
/// unbounded memory; that over-reports change, it never hides one.
enum SequenceAligner {
    /// Combined length at or below which a region goes straight to `CollectionDifference`.
    static let directLimit = 1_500

    struct Region {
        let a: Range<Int>
        let b: Range<Int>
    }

    static func matches(_ a: [Int], _ b: [Int]) throws -> [Match] {
        var result: [Match] = []
        var stack = [Region(a: 0..<a.count, b: 0..<b.count)]
        while let region = stack.popLast() {
            try Task.checkCancellation()
            let (inner, edges) = trim(region, a, b)
            result += edges
            guard !inner.a.isEmpty, !inner.b.isEmpty else { continue }
            if inner.a.count + inner.b.count <= directLimit {
                result += myers(inner, a, b)
                continue
            }
            let anchors = uniqueAnchors(inner, a, b)
            guard !anchors.isEmpty else { continue }
            result += anchors
            stack += split(inner, by: anchors)
        }
        return result.sorted { $0.a < $1.a }
    }

    /// Strips the common prefix and suffix, returning them as matches.
    static func trim(_ region: Region, _ a: [Int], _ b: [Int]) -> (Region, [Match]) {
        var aLow = region.a.lowerBound, bLow = region.b.lowerBound
        var aHigh = region.a.upperBound, bHigh = region.b.upperBound
        var edges: [Match] = []
        while aLow < aHigh, bLow < bHigh, a[aLow] == b[bLow] {
            edges.append(Match(a: aLow, b: bLow))
            aLow += 1
            bLow += 1
        }
        while aHigh > aLow, bHigh > bLow, a[aHigh - 1] == b[bHigh - 1] {
            aHigh -= 1
            bHigh -= 1
            edges.append(Match(a: aHigh, b: bHigh))
        }
        return (Region(a: aLow..<aHigh, b: bLow..<bHigh), edges)
    }

    static func myers(_ region: Region, _ a: [Int], _ b: [Int]) -> [Match] {
        let old = Array(a[region.a]), new = Array(b[region.b])
        var removed = Set<Int>(), inserted = Set<Int>()
        for change in new.difference(from: old) {
            switch change {
            case .remove(let offset, _, _): removed.insert(offset)
            case .insert(let offset, _, _): inserted.insert(offset)
            }
        }
        var matches: [Match] = []
        var j = 0
        for i in old.indices where !removed.contains(i) {
            while inserted.contains(j) { j += 1 }
            matches.append(Match(a: region.a.lowerBound + i, b: region.b.lowerBound + j))
            j += 1
        }
        return matches
    }

    static func uniqueAnchors(_ region: Region, _ a: [Int], _ b: [Int]) -> [Match] {
        var countA: [Int: Int] = [:], positionA: [Int: Int] = [:]
        for i in region.a {
            countA[a[i], default: 0] += 1
            positionA[a[i]] = i
        }
        var countB: [Int: Int] = [:], positionB: [Int: Int] = [:]
        for j in region.b where countA[b[j]] == 1 {
            countB[b[j], default: 0] += 1
            positionB[b[j]] = j
        }
        let candidates = region.a.compactMap { i -> Match? in
            guard countA[a[i]] == 1, countB[a[i]] == 1, let j = positionB[a[i]], positionA[a[i]] == i else { return nil }
            return Match(a: i, b: j)
        }
        return longestIncreasing(candidates)
    }

    /// Longest subsequence of `items` (already ordered by `a`) whose `b` values increase.
    static func longestIncreasing(_ items: [Match]) -> [Match] {
        var tails: [Int] = []
        var previous = [Int](repeating: -1, count: items.count)
        for (index, item) in items.enumerated() {
            var low = 0, high = tails.count
            while low < high {
                let middle = (low + high) / 2
                if items[tails[middle]].b < item.b { low = middle + 1 } else { high = middle }
            }
            if low > 0 { previous[index] = tails[low - 1] }
            if low == tails.count { tails.append(index) } else { tails[low] = index }
        }
        var result: [Match] = []
        var cursor = tails.last ?? -1
        while cursor >= 0 {
            result.append(items[cursor])
            cursor = previous[cursor]
        }
        return result.reversed()
    }

    static func split(_ region: Region, by anchors: [Match]) -> [Region] {
        var regions: [Region] = []
        var aLow = region.a.lowerBound, bLow = region.b.lowerBound
        for anchor in anchors {
            regions.append(Region(a: aLow..<anchor.a, b: bLow..<anchor.b))
            aLow = anchor.a + 1
            bLow = anchor.b + 1
        }
        regions.append(Region(a: aLow..<region.a.upperBound, b: bLow..<region.b.upperBound))
        return regions.filter { !$0.a.isEmpty && !$0.b.isEmpty }
    }
}
