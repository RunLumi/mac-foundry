import SwiftUI

/// One line under the ledger: the issue count or readiness, as a symbol and a sentence.
struct StatusBar: View {
    let store: SheetStore

    var body: some View {
        let hasCues = !store.sheet.cues.isEmpty
        let hasIssues = hasCues && store.issueCount > 0
        HStack(spacing: 8) {
            Image(systemName: symbolName(hasCues: hasCues, hasIssues: hasIssues))
                .foregroundStyle(hasIssues ? Color.orange : Color.secondary)
                .accessibilityHidden(true)
            Text(store.statusText)
            Spacer(minLength: 0)
        }
        .font(.callout)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(.bar)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("statusBar")
    }

    private func symbolName(hasCues: Bool, hasIssues: Bool) -> String {
        guard hasCues else { return "tray" }
        return hasIssues ? "exclamationmark.triangle.fill" : "checkmark.seal"
    }
}
