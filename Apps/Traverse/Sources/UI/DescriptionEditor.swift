import AppKit
import SwiftUI

/// Lets the window rewrite text through the text view, so changes join its undo stack.
@MainActor
final class EditorController {
    weak var textView: NSTextView?

    /// Replaces `range` only if it still holds `expected`. Returns whether the edit happened.
    @discardableResult
    func replace(_ range: NSRange, expected: String, with replacement: String, actionName: String) -> Bool {
        guard let textView, range.upperBound <= (textView.string as NSString).length,
              (textView.string as NSString).substring(with: range) == expected,
              textView.shouldChangeText(in: range, replacementString: replacement) else { return false }
        textView.textStorage?.replaceCharacters(in: range, with: replacement)
        textView.didChangeText()
        textView.undoManager?.setActionName(actionName)
        textView.setSelectedRange(NSRange(location: range.location, length: (replacement as NSString).length))
        textView.scrollRangeToVisible(textView.selectedRange())
        return true
    }

    func replaceAll(with text: String, actionName: String) {
        guard let textView else { return }
        let all = NSRange(location: 0, length: (textView.string as NSString).length)
        guard textView.shouldChangeText(in: all, replacementString: text) else { return }
        textView.textStorage?.replaceCharacters(in: all, with: text)
        textView.didChangeText()
        textView.undoManager?.setActionName(actionName)
    }

    func focus() { textView?.window?.makeFirstResponder(textView) }
}

/// The deed as written. A native NSTextView (undo, find, spelling off, VoiceOver) with calls
/// underlined using temporary attributes, which never enter the document or its undo stack.
struct DescriptionEditor: NSViewRepresentable {
    @Binding var text: String
    var calls: [Call]
    var issues: [ParseIssue]
    var selectedCall: Int?
    var controller: EditorController
    var onCaretMove: (Int) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        guard let textView = scroll.documentView as? NSTextView else { return scroll }
        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.smartInsertDeleteEnabled = false
        textView.usesFindBar = true
        textView.isIncrementalSearchingEnabled = true
        textView.font = TraverseStyle.descriptionFont
        textView.textColor = .textColor
        textView.drawsBackground = false
        textView.textContainerInset = NSSize(width: 18, height: 16)
        textView.textContainer?.lineFragmentPadding = 0
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 5
        textView.defaultParagraphStyle = paragraph
        textView.typingAttributes = [.font: TraverseStyle.descriptionFont, .foregroundColor: NSColor.textColor,
                                     .paragraphStyle: paragraph]
        textView.string = text
        textView.setAccessibilityLabel("Legal description")
        textView.setAccessibilityIdentifier("description-editor")
        textView.setAccessibilityHelp("Type or paste a metes and bounds description. Calls are found as you type.")
        controller.textView = textView
        context.coordinator.applyHighlights(to: textView)
        // Typing and pasting work as soon as a window opens, with no click first.
        DispatchQueue.main.async { [weak textView] in
            guard let textView, let window = textView.window, window.firstResponder === window else { return }
            window.makeFirstResponder(textView)
        }
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scroll.documentView as? NSTextView else { return }
        controller.textView = textView
        if textView.string != text {
            // External change (import, revert): replace wholesale, preserving nothing stale.
            textView.string = text
        }
        context.coordinator.applyHighlights(to: textView)
        if context.coordinator.lastScrolledSelection != selectedCall, let selectedCall, selectedCall < calls.count {
            context.coordinator.lastScrolledSelection = selectedCall
            if !context.coordinator.selectionCameFromCaret {
                textView.scrollRangeToVisible(calls[selectedCall].range)
                textView.showFindIndicator(for: calls[selectedCall].bearingRange)
            }
        }
        context.coordinator.selectionCameFromCaret = false
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: DescriptionEditor
        var lastScrolledSelection: Int?
        var selectionCameFromCaret = false

        init(_ parent: DescriptionEditor) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            selectionCameFromCaret = true
            parent.onCaretMove(textView.selectedRange().location)
        }

        func applyHighlights(to textView: NSTextView) {
            guard let layout = textView.layoutManager else { return }
            let length = (textView.string as NSString).length
            let all = NSRange(location: 0, length: length)
            layout.removeTemporaryAttribute(.backgroundColor, forCharacterRange: all)
            layout.removeTemporaryAttribute(.underlineStyle, forCharacterRange: all)
            layout.removeTemporaryAttribute(.underlineColor, forCharacterRange: all)
            for (index, call) in parent.calls.enumerated() where call.range.upperBound <= length {
                let selected = index == parent.selectedCall
                let color = call.role == .tie ? NSColor.secondaryLabelColor : TraverseStyle.accentNS
                layout.addTemporaryAttributes([
                    .underlineStyle: NSUnderlineStyle.thick.rawValue,
                    .underlineColor: color.withAlphaComponent(selected ? 1 : 0.55),
                ], forCharacterRange: call.range)
                if selected {
                    layout.addTemporaryAttribute(.backgroundColor, value: TraverseStyle.accentNS.withAlphaComponent(0.18),
                                                 forCharacterRange: call.range)
                }
            }
            for issue in parent.issues where issue.range.upperBound <= length {
                layout.addTemporaryAttributes([
                    .underlineStyle: NSUnderlineStyle.thick.rawValue | NSUnderlineStyle.patternDot.rawValue,
                    .underlineColor: NSColor.systemOrange,
                    .backgroundColor: NSColor.systemOrange.withAlphaComponent(0.14),
                ], forCharacterRange: issue.range)
            }
        }
    }
}
