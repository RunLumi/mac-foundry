import Foundation

/// One single-call change that would make an open description close. A suggestion is a
/// hypothesis for a person to check against the source document, never an automatic fix.
struct TypoSuggestion: Equatable, Sendable, Identifiable {
    enum Kind: String, Sendable {
        case flipNorthSouth, flipEastWest, flipBoth
        case transposeDistanceDigits, transposeDegreeDigits, swapMinutesSeconds

        var title: String {
            switch self {
            case .flipNorthSouth: "North and south swapped"
            case .flipEastWest: "East and west swapped"
            case .flipBoth: "Opposite quadrant"
            case .transposeDistanceDigits: "Distance digits transposed"
            case .transposeDegreeDigits: "Degree digits transposed"
            case .swapMinutesSeconds: "Minutes and seconds swapped"
            }
        }
    }

    var id: String { "\(callIndex)-\(kind.rawValue)-\(replacementText)" }
    /// 1-based number among boundary calls, as shown in the window and report.
    var callIndex: Int
    var kind: Kind
    /// Exact source text to replace and its replacement.
    var replaceRange: NSRange
    var originalText: String
    var replacementText: String
    var errorFeet: Double
    var precision: Double?

    func applied(to text: String) -> String {
        let ns = text as NSString
        guard replaceRange.upperBound <= ns.length, ns.substring(with: replaceRange) == originalText else { return text }
        return ns.replacingCharacters(in: replaceRange, with: replacementText)
    }
}

/// Tries every common single-call typo and keeps the ones that bring the description within
/// the precision threshold. Reports all of them: when two changes both close, it does not pick.
enum TypoSearch {
    /// Results beyond this are noise; the window shows the best few.
    static let maximumSuggestions = 8

    static func suggestions(for check: DescriptionCheck) async throws -> [TypoSuggestion] {
        try Task.checkCancellation()
        guard check.verdict == .open, let closure = check.closure else { return [] }
        let calls = check.parsed.boundaryCalls
        let end = closure.points[closure.points.count - 1]
        var found: [TypoSuggestion] = []

        for (offset, call) in calls.enumerated() {
            if offset % 16 == 0 {
                try Task.checkCancellation()
                await Task.yield()
            }
            // Moving one call changes only its own vector: new end = end - old vector + new vector.
            let old = Closure.step(from: PlanePoint(northing: 0, easting: 0), call: call)
            for variant in variants(of: call) {
                let new = Closure.step(from: PlanePoint(northing: 0, easting: 0), call: variant.call)
                let errorN = end.northing - old.northing + new.northing
                let errorE = end.easting - old.easting + new.easting
                let error = (errorN * errorN + errorE * errorE).squareRoot()
                let perimeter = closure.perimeterFeet - call.feet + variant.call.feet
                let precision: Double? = error < 0.001 ? nil : perimeter / error
                guard precision.map({ $0 >= check.threshold }) ?? true else { continue }
                found.append(TypoSuggestion(callIndex: offset + 1, kind: variant.kind, replaceRange: variant.range,
                                            originalText: variant.original, replacementText: variant.replacement,
                                            errorFeet: error, precision: precision))
            }
        }
        try Task.checkCancellation()
        found.sort { ($0.errorFeet, $0.callIndex) < ($1.errorFeet, $1.callIndex) }
        return Array(found.prefix(maximumSuggestions))
    }

    private struct Variant {
        var kind: TypoSuggestion.Kind
        var call: Call
        var range: NSRange
        var original: String
        var replacement: String
    }

    private static func variants(of call: Call) -> [Variant] {
        var result: [Variant] = []

        func bearingVariant(_ kind: TypoSuggestion.Kind, _ bearing: Bearing) {
            guard bearing != call.bearing, Bearing.isValid(degrees: bearing.degrees, minutes: bearing.minutes, seconds: bearing.seconds) else { return }
            var changed = call
            changed.bearing = bearing
            result.append(Variant(kind: kind, call: changed, range: call.bearingRange, original: call.bearingSourceText, replacement: bearing.text))
        }

        var b = call.bearing
        b.north.toggle(); bearingVariant(.flipNorthSouth, b)
        b = call.bearing; b.east.toggle(); bearingVariant(.flipEastWest, b)
        b = call.bearing; b.north.toggle(); b.east.toggle(); bearingVariant(.flipBoth, b)
        for degrees in transpositions(of: String(format: "%02d", call.bearing.degrees)).compactMap({ Int($0) }) {
            b = call.bearing; b.degrees = degrees; bearingVariant(.transposeDegreeDigits, b)
        }
        if call.bearing.seconds == call.bearing.seconds.rounded() {
            b = call.bearing
            b.minutes = Int(call.bearing.seconds); b.seconds = Double(call.bearing.minutes)
            bearingVariant(.swapMinutesSeconds, b)
        }

        for digits in transpositions(of: call.distanceText) {
            guard let distance = Double(digits.replacingOccurrences(of: ",", with: "")), distance > 0 else { continue }
            var changed = call
            changed.distance = distance
            changed.distanceText = digits
            result.append(Variant(kind: .transposeDistanceDigits, call: changed, range: call.distanceNumberRange,
                                  original: call.distanceText, replacement: digits))
        }
        return result
    }

    /// Every string made by swapping two adjacent, different digits.
    static func transpositions(of text: String) -> [String] {
        let characters = Array(text)
        var result: [String] = []
        for index in 0..<max(0, characters.count - 1) {
            let a = characters[index], b = characters[index + 1]
            guard a.isNumber, b.isNumber, a != b else { continue }
            var swapped = characters
            swapped.swapAt(index, index + 1)
            result.append(String(swapped))
        }
        return result
    }
}
