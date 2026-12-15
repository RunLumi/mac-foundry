import SwiftUI

/// ShareReady menu: switch between the three compression stations without reaching for the tab strip.
struct ShareReadyMenu: View {
    @Binding var selectedTab: ShareReadyTab

    var body: some View {
        ForEach(ShareReadyTab.allCases) { tab in
            Button(tab.title) { selectedTab = tab }
                .keyboardShortcut(tab.shortcut, modifiers: .command)
        }
    }
}
