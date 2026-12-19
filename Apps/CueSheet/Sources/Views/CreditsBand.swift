import SwiftUI

/// Composer and publisher share meters above the ledger, with the button that opens the credits editor.
struct CreditsBand: View {
    let store: SheetStore
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 24) {
            ShareMeter(
                label: String(localized: "Composer shares"),
                text: store.meterText(for: .composer),
                total: store.shareTotal(for: .composer),
                identifier: "composerMeter"
            )
            ShareMeter(
                label: String(localized: "Publisher shares"),
                text: store.meterText(for: .publisher),
                total: store.shareTotal(for: .publisher),
                identifier: "publisherMeter"
            )
            Button("Edit Credits…", action: onEdit)
                .help("Edit composers and publishers")
                .accessibilityIdentifier("editCredits")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
