import SwiftUI

/// The live check for one window. Recomputes off the main actor shortly after each edit; a newer
/// edit cancels the older computation (including its typo search). `isCurrent(for:)` tells the
/// window whether what is on screen belongs to the text being edited, so a stale verdict is
/// never presented or exported as current.
@MainActor @Observable
final class CheckSession {
    private(set) var check: DescriptionCheck?
    private(set) var suggestions: [TypoSuggestion] = []
    private(set) var failure: String?
    private(set) var isComputing = false
    /// Index into `check.parsed.calls`.
    var selectedCall: Int?

    private var work: Task<Void, Never>?
    private var generation = 0
    /// Short pause so a burst of keystrokes costs one computation.
    private let debounce: Duration = .milliseconds(120)

    func update(text: String, threshold: Double) {
        work?.cancel()
        generation += 1
        let current = generation
        isComputing = true
        work = Task { [weak self, debounce] in
            try? await Task.sleep(for: debounce)
            guard !Task.isCancelled else { return }
            let inner = Task.detached(priority: .userInitiated) { () -> Result<(DescriptionCheck, [TypoSuggestion]), Error> in
                do {
                    let check = try DescriptionCheck.run(text, threshold: threshold)
                    let suggestions = try await TypoSearch.suggestions(for: check)
                    return .success((check, suggestions))
                } catch {
                    return .failure(error)
                }
            }
            let outcome = await withTaskCancellationHandler { await inner.value } onCancel: { inner.cancel() }
            guard let self, !Task.isCancelled, current == self.generation else { return }
            self.isComputing = false
            switch outcome {
            case .success(let (check, suggestions)):
                self.check = check
                self.suggestions = suggestions
                self.failure = nil
                if let selected = self.selectedCall, selected >= check.parsed.calls.count { self.selectedCall = nil }
            case .failure(is CancellationError):
                break
            case .failure(let error):
                // Never leave an older verdict on screen for text it does not describe.
                self.check = nil
                self.suggestions = []
                self.selectedCall = nil
                self.failure = (error as? DescriptionParser.Failure) == .tooLong
                    ? DescriptionImport.Failure.tooLong.errorDescription : error.localizedDescription
            }
        }
    }

    func cancel() { work?.cancel() }

    /// True when the result on screen was computed from exactly this text and threshold.
    func isCurrent(text: String, threshold: Double) -> Bool {
        guard let check else { return false }
        return check.source == text && check.threshold == threshold
    }

    var calls: [Call] { check?.parsed.calls ?? [] }

    func selectNext() {
        guard !calls.isEmpty else { return }
        selectedCall = selectedCall.map { min($0 + 1, calls.count - 1) } ?? 0
    }

    func selectPrevious() {
        guard !calls.isEmpty else { return }
        selectedCall = selectedCall.map { max($0 - 1, 0) } ?? calls.count - 1
    }

    /// "T1" for ties, "1"… for boundary calls, matching the report.
    func label(for index: Int) -> String {
        guard index < calls.count else { return "" }
        let call = calls[index]
        let sameRole = calls[..<index].filter { $0.role == call.role }.count + 1
        return call.role == .tie ? "T\(sameRole)" : "\(sameRole)"
    }

    func callIndex(containing location: Int) -> Int? {
        calls.firstIndex { NSLocationInRange(location, $0.range) || $0.range.upperBound == location }
    }

    func spokenDescription(of index: Int) -> String {
        let call = calls[index]
        let kind = call.role == .tie ? "Commencement call" : "Call"
        return "\(kind) \(label(for: index)), \(call.bearing.text), \(call.distanceText) \(call.unit.rawValue)"
            + (call.isChord ? ", curve chord" : "")
    }
}
