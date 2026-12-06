# ScreenText — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Image-to-text workbench.
- Signature: Open a screenshot, recognize it locally, review editable text and copy or export.
- Icon direction (concept only, not an asset): Four crop corners around a single line of text.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: User-selected still images only; no screen recording, global hotkey or direct screen-region capture. Vision OCR, up to 64 MiB input and 40 megapixels, downsampled to at most 4096 pixels on long edge. Reading order and accuracy may vary; no layout reconstruction or translation. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: Recognize a synthetic screenshot with known text, compare character errors, test orientation, malformed and oversized images and cancellation. Verify only explicit copy/export leaves the window. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
