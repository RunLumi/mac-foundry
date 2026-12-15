import Foundation

/// One course of a legal description: a bearing and a distance, with where it was written.
struct Call: Equatable, Sendable, Identifiable {
    enum Role: String, Sendable { case tie, boundary }

    var id: Int { range.location }
    var bearing: Bearing
    var distance: Double
    var unit: LengthUnit
    var role: Role
    /// The course is the chord of a curve: closure is exact, area omits the arc segment.
    var isChord: Bool
    /// Whole call (bearing through unit) in UTF-16 units of the source text.
    var range: NSRange
    var bearingRange: NSRange
    /// The bearing exactly as written in the source.
    var bearingSourceText: String
    var distanceNumberRange: NSRange
    var distanceText: String

    var feet: Double { distance * unit.feet }
}

struct ParseIssue: Equatable, Sendable, Identifiable {
    enum Kind: String, Sendable {
        /// Looks like a bearing but the angle is impossible (e.g. 95° or 75 minutes).
        case malformedBearing
        /// A bearing with no distance before the next call.
        case bearingWithoutDistance
        /// A curve described without a chord bearing and distance; it cannot be plotted.
        case curveNotPlotted
        /// A curve gives several distances and none is marked as the chord.
        case ambiguousChordDistance
        /// A "thence" clause with no bearing and distance Traverse can read.
        case unreadCourse
        /// A second "Beginning at" / "Commencing at": more than one tract in one description.
        case multipleStarts
    }

    var id: Int { range.location }
    var kind: Kind
    var range: NSRange

    var message: String {
        switch kind {
        case .malformedBearing: "This bearing is not a valid angle. Check the degrees, minutes and seconds."
        case .bearingWithoutDistance: "This bearing has no distance. Add the distance, or the course cannot be plotted."
        case .curveNotPlotted: "This curve has no chord bearing and distance, so it is not plotted and closure cannot be checked."
        case .ambiguousChordDistance: "This curve gives more than one distance and none is labelled as the chord. Mark the chord distance."
        case .unreadCourse: "This course has no bearing and distance Traverse can read (for example \u{201C}Southwesterly along the creek\u{201D}). Closure cannot be checked."
        case .multipleStarts: "A second point of beginning starts here. Check each tract in its own document."
        }
    }
}

struct ParsedDescription: Equatable, Sendable {
    var calls: [Call]
    var issues: [ParseIssue]

    var boundaryCalls: [Call] { calls.filter { $0.role == .boundary } }
    var tieCalls: [Call] { calls.filter { $0.role == .tie } }
}

/// Finds the calls in a metes-and-bounds description. Deterministic and local; it reads only
/// the text it is given. Anything that looks like a call but cannot be read becomes an issue,
/// never a silent guess.
enum DescriptionParser {
    enum Failure: Error, Equatable { case tooLong }

    /// About 250 pages of text: far beyond any legal description, small enough to stay responsive.
    static let maximumCharacters = 500_000

    // N 45°30'15" E · North 45 degrees 30 minutes 15 seconds East · S29-58-14E · N 45° W
    // Whitespace runs are never adjacent to another whitespace quantifier, so matching stays
    // linear on hostile input (a bearing prefix followed by a very long run of spaces).
    private static let bearingPattern = try! NSRegularExpression(pattern: #"""
    (?<![A-Za-z0-9])(north|south|n|s)\.?[\ \t\u00A0]*
    (\d{1,3}(?:\.\d+)?)[\ \t\u00A0]*(?:(?:°|º|˚|degrees?|deg\.?|-)[\ \t\u00A0]*)?
    (?:(\d{1,3}(?:\.\d+)?)[\ \t\u00A0]*(?:(?:'|’|′|minutes?|mins?\.?|-)[\ \t\u00A0]*)?)?
    (?:(\d{1,3}(?:\.\d+)?)[\ \t\u00A0]*(?:(?:"|”|″|''|’’|seconds?|secs?\.?)[\ \t\u00A0]*)?)?
    (east|west|e|w)(?![A-Za-z])
    """#, options: [.caseInsensitive, .allowCommentsAndWhitespace])

    private static let distancePattern = try! NSRegularExpression(pattern: #"""
    (?<![A-Za-z0-9.,])(\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:\.\d+)?)\s*
    (feet|foot|ft\.?|'|’|meters?|metres?|m(?![A-Za-z])|chains?|ch\.?|rods?|poles?|perches|perch|varas?|vrs\.?)
    """#, options: [.caseInsensitive, .allowCommentsAndWhitespace])

    private static let pointOfBeginning = try! NSRegularExpression(
        pattern: #"(?:true\s+)?(?:point|place)\s+of\s+beginning|(?<![A-Za-z])P\.?O\.?B\.?(?![A-Za-z])"#,
        options: [.caseInsensitive])
    private static let curveWord = try! NSRegularExpression(pattern: #"\b(?:curve|arc)\b"#, options: [.caseInsensitive])
    private static let chordWord = try! NSRegularExpression(pattern: #"\bchord\b"#, options: [.caseInsensitive])
    private static let dueCardinal = try! NSRegularExpression(
        pattern: #"(?<![A-Za-z])due[\ \t\u00A0]+(north|south|east|west)(?![A-Za-z])"#, options: [.caseInsensitive])
    private static let thenceWord = try! NSRegularExpression(pattern: #"\bthence\b"#, options: [.caseInsensitive])
    private static let startPhrase = try! NSRegularExpression(
        pattern: #"(?<!of )\b(?:commencing|beginning)[\ \t\u00A0]+(?:at|on)\b"#, options: [.caseInsensitive])
    private static let commencementWord = try! NSRegularExpression(pattern: #"\bcommenc"#, options: [.caseInsensitive])

    /// Furthest a distance may sit after its bearing.
    private static let distanceWindow = 160

    static func parse(_ text: String) throws -> ParsedDescription {
        let ns = text as NSString
        guard ns.length <= maximumCharacters else { throw Failure.tooLong }
        let whole = NSRange(location: 0, length: ns.length)

        var calls: [Call] = []
        var issues: [ParseIssue] = []
        var candidates: [[NSTextCheckingResult]] = []
        let hits = bearingHits(in: text, ns: ns)

        for (index, hit) in hits.enumerated() {
            let nextStart = index + 1 < hits.count ? hits[index + 1].range.location : ns.length
            guard let bearing = hit.bearing else {
                issues.append(ParseIssue(kind: .malformedBearing, range: hit.range))
                continue
            }
            let searchEnd = min(nextStart, hit.range.upperBound + distanceWindow)
            let window = NSRange(location: hit.range.upperBound, length: max(0, searchEnd - hit.range.upperBound))
            let stop = ns.range(of: ";", range: window)
            let bounded = stop.location == NSNotFound ? window
                : NSRange(location: window.location, length: stop.location - window.location)
            let distances = distancePattern.matches(in: text, range: bounded).filter {
                unit(ns.substring(with: $0.range(at: 2))) != nil
            }
            guard let first = distances.first, let call = makeCall(bearing: bearing, bearingRange: hit.range,
                                                                    distance: first, ns: ns) else {
                issues.append(ParseIssue(kind: .bearingWithoutDistance, range: hit.range))
                continue
            }
            calls.append(call)
            candidates.append(distances)
        }

        markCurves(in: text, calls: &calls, candidates: candidates, issues: &issues)
        markUnreadCourses(in: text, calls: calls, issues: &issues)
        markStarts(in: text, issues: &issues)
        markTies(in: text, calls: &calls)
        issues.sort { $0.range.location < $1.range.location }
        return ParsedDescription(calls: calls, issues: issues)
    }

    private struct BearingHit { var range: NSRange; var bearing: Bearing? }

    /// Quadrant bearings and "due North/East/South/West", in text order.
    private static func bearingHits(in text: String, ns: NSString) -> [BearingHit] {
        let whole = NSRange(location: 0, length: ns.length)
        let quadrant = bearingPattern.matches(in: text, range: whole).map { BearingHit(range: $0.range, bearing: bearing(from: $0, in: ns)) }
        var hits = quadrant
        var cursor = 0
        for match in dueCardinal.matches(in: text, range: whole) {
            // Both lists are in text order: one forward pass finds any overlap.
            while cursor < quadrant.count, quadrant[cursor].range.upperBound <= match.range.location { cursor += 1 }
            if cursor < quadrant.count, quadrant[cursor].range.location < match.range.upperBound { continue }
            let word = ns.substring(with: match.range(at: 1)).lowercased()
            let bearing: Bearing = switch word {
            case "north": Bearing(north: true, degrees: 0, minutes: 0, seconds: 0, east: true)
            case "south": Bearing(north: false, degrees: 0, minutes: 0, seconds: 0, east: true)
            case "east": Bearing(north: true, degrees: 90, minutes: 0, seconds: 0, east: true)
            default: Bearing(north: false, degrees: 90, minutes: 0, seconds: 0, east: false)
            }
            hits.append(BearingHit(range: match.range, bearing: bearing))
        }
        return hits.sorted { $0.range.location < $1.range.location }
    }

    private static func makeCall(bearing: Bearing, bearingRange: NSRange, distance match: NSTextCheckingResult,
                                 ns: NSString) -> Call? {
        let numberRange = match.range(at: 1)
        let numberText = ns.substring(with: numberRange)
        guard let unit = unit(ns.substring(with: match.range(at: 2))),
              let distance = Double(numberText.replacingOccurrences(of: ",", with: "")), distance > 0 else { return nil }
        return Call(bearing: bearing, distance: distance, unit: unit, role: .boundary, isChord: false,
                    range: NSRange(location: bearingRange.location, length: match.range.upperBound - bearingRange.location),
                    bearingRange: bearingRange, bearingSourceText: ns.substring(with: bearingRange),
                    distanceNumberRange: numberRange, distanceText: numberText)
    }

    private static func bearing(from match: NSTextCheckingResult, in ns: NSString) -> Bearing? {
        func number(_ group: Int) -> Double? {
            let range = match.range(at: group)
            return range.location == NSNotFound ? nil : Double(ns.substring(with: range))
        }
        let first = ns.substring(with: match.range(at: 1)).lowercased()
        let last = ns.substring(with: match.range(at: 5)).lowercased()
        guard let degreeValue = number(2) else { return nil }
        // Decimal degrees ("N 45.5° E") are converted; decimal minutes are not a convention we accept.
        var degrees = Int(degreeValue)
        var minutes = Int(number(3) ?? 0)
        var seconds = number(4) ?? 0
        if degreeValue != degreeValue.rounded() {
            guard number(3) == nil, number(4) == nil else { return nil }
            let total = (degreeValue * 36_000).rounded()
            degrees = Int(total / 36_000)
            minutes = Int(total.truncatingRemainder(dividingBy: 36_000) / 600)
            seconds = total.truncatingRemainder(dividingBy: 600) / 10
        } else if let rawMinutes = number(3), rawMinutes != rawMinutes.rounded() {
            return nil
        }
        guard Bearing.isValid(degrees: degrees, minutes: minutes, seconds: seconds) else { return nil }
        return Bearing(north: first.hasPrefix("n"), degrees: degrees, minutes: minutes, seconds: seconds,
                       east: last.hasPrefix("e"))
    }

    private static func unit(_ raw: String) -> LengthUnit? {
        let token = raw.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        switch token {
        case "feet", "foot", "ft", "'", "’": return .feet
        case "meter", "meters", "metre", "metres", "m": return .meters
        case "chain", "chains", "ch": return .chains
        case "rod", "rods", "pole", "poles", "perch", "perches": return .rods
        case "vara", "varas", "vrs", "vr": return .varas
        default: return nil
        }
    }

    /// A curve mentioned between two calls is either given as a chord (plotted, marked) or
    /// cannot be plotted (reported, so closure is never claimed over a gap). A chord with several
    /// distances uses the one labelled "chord", or is reported.
    private static func markCurves(in text: String, calls: inout [Call], candidates: [[NSTextCheckingResult]],
                                   issues: inout [ParseIssue]) {
        let ns = text as NSString
        var previousEnd = 0
        for index in calls.indices {
            let gap = NSRange(location: previousEnd, length: calls[index].range.location - previousEnd)
            if let curve = curveWord.firstMatch(in: text, range: gap) {
                if chordWord.firstMatch(in: text, range: NSRange(location: curve.range.location,
                                                                  length: calls[index].range.location - curve.range.location)) != nil {
                    calls[index].isChord = true
                    let options = candidates[index]
                    if options.count > 1 {
                        var start = calls[index].bearingRange.upperBound
                        var labelled: NSTextCheckingResult?
                        for option in options {
                            let before = NSRange(location: start, length: option.range.location - start)
                            if chordWord.firstMatch(in: text, range: before) != nil { labelled = option }
                            start = option.range.upperBound
                        }
                        if let labelled, let chord = makeCall(bearing: calls[index].bearing, bearingRange: calls[index].bearingRange,
                                                              distance: labelled, ns: ns) {
                            calls[index] = Call(bearing: chord.bearing, distance: chord.distance, unit: chord.unit,
                                                role: .boundary, isChord: true, range: chord.range,
                                                bearingRange: chord.bearingRange, bearingSourceText: chord.bearingSourceText,
                                                distanceNumberRange: chord.distanceNumberRange, distanceText: chord.distanceText)
                        } else {
                            issues.append(ParseIssue(kind: .ambiguousChordDistance, range: calls[index].bearingRange))
                        }
                    }
                } else {
                    issues.append(ParseIssue(kind: .curveNotPlotted, range: curve.range))
                }
            }
            previousEnd = max(previousEnd, calls[index].range.upperBound)
        }
        let tail = NSRange(location: previousEnd, length: ns.length - previousEnd)
        if !calls.isEmpty, let curve = curveWord.firstMatch(in: text, range: tail) {
            issues.append(ParseIssue(kind: .curveNotPlotted, range: curve.range))
        }
    }

    /// Every "thence" clause must contain a call or an already-reported issue; otherwise a course
    /// was written in a form Traverse cannot read, and closure must not be claimed.
    private static func markUnreadCourses(in text: String, calls: [Call], issues: inout [ParseIssue]) {
        let ns = text as NSString
        let marks = thenceWord.matches(in: text, range: NSRange(location: 0, length: ns.length))
        let covered = (calls.map(\.range) + issues.map(\.range)).sorted { $0.location < $1.location }
        var cursor = 0
        for (index, mark) in marks.enumerated() {
            let end = index + 1 < marks.count ? marks[index + 1].range.location : ns.length
            let clause = NSRange(location: mark.range.location, length: end - mark.range.location)
            while cursor < covered.count, covered[cursor].upperBound <= clause.location { cursor += 1 }
            let hasCall = cursor < covered.count && covered[cursor].location < clause.upperBound
            if !hasCall { issues.append(ParseIssue(kind: .unreadCourse, range: mark.range)) }
        }
    }

    /// A second "Beginning at" or "Commencing at" means a second tract or a restart.
    private static func markStarts(in text: String, issues: inout [ParseIssue]) {
        let ns = text as NSString
        let starts = startPhrase.matches(in: text, range: NSRange(location: 0, length: ns.length))
        for start in starts.dropFirst().prefix(20) {
            issues.append(ParseIssue(kind: .multipleStarts, range: start.range))
        }
    }

    /// Calls before the first "point of beginning" that has calls on both sides are commencement
    /// (tie) courses: plotted dashed, excluded from closure and area.
    /// Only when the description commences somewhere before the first call ("Commencing at…").
    private static func markTies(in text: String, calls: inout [Call]) {
        let ns = text as NSString
        guard let first = calls.first,
              commencementWord.firstMatch(in: text, range: NSRange(location: 0, length: first.range.location)) != nil else { return }
        let marks = pointOfBeginning.matches(in: text, range: NSRange(location: 0, length: ns.length))
        // Calls are in text order, so one forward pass counts the calls before each mark.
        var before = 0
        for mark in marks {
            while before < calls.count, calls[before].range.upperBound <= mark.range.location { before += 1 }
            if before == calls.count { return }
            if before > 0 {
                for index in 0..<before { calls[index].role = .tie }
                return
            }
        }
    }
}
