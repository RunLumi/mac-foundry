import SwiftUI

public extension View {
    /// Runs the Debug launch hooks (`FOUNDRY_APPEARANCE`, `FOUNDRY_SNAPSHOT_DIR`, see `DebugSnapshot`)
    /// for apps with no demo loader of their own. Does nothing in Release builds.
    func foundryDebugHooks() -> some View {
        #if DEBUG
        task { DebugSnapshot.scheduleIfRequested() }
        #else
        self
        #endif
    }
}
