# WorkspaceFlow — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Workspace snapshot and restore review.
- Signature: Capture a session snapshot, inspect eligible windows, then restore uniquely matched windows with per-window outcomes.
- Icon direction (concept only, not an asset): Three aligned window rectangles.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Session-only snapshots, current running regular apps, same display geometry, maximum 20 apps and 60 windows. Requires macOS Accessibility authorization. Only titled, uniquely matched, non-minimized windows; app processes must still be running. Does not launch apps, move Spaces, restore fullscreen windows, persist snapshots or create layouts. Some apps reject positioning. Direct-distribution preview without App Sandbox for cross-app AX operations; Mac App Store eligibility not established. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: On a signed development Mac, explicitly allow Accessibility; capture two regular app windows, move them, restore and independently measure frames. Deny/revoke permission, change display geometry, close/reopen windows, use duplicate titles, and test unsupported apps. Report partial outcomes without claiming all restored. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
