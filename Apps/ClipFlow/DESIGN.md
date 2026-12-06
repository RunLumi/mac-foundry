# ClipFlow — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Clipboard index and reading pane.
- Signature: Search recent copies, inspect the selected text, then copy it back with one action.
- Icon direction (concept only, not an asset): Two overlapping clipped text slips.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Opt-in window-session text capture, at most 100 entries of 32,768 characters each. In-memory only; no launch agent, cloud, images, files, persistence, global shortcut or reliable password detection. Known concealed/transient markers are skipped; other secrets may still be captured. Pause or clear at any time. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: With synthetic clipboard strings, test opt-in, deduplication, secret-marker exclusion, search, copy-back, pause and clear. Confirm no history files or network traffic and no capture after window closes. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
