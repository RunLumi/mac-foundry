# ScreenText — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Image-to-text workbench.
- Signature: Open or paste a screenshot, recognize it locally, compare the source preview with editable text, then copy or export.
- App icon: the selected Paper crop silhouette places four crop corners around one text line. See [brand/ICON.md](brand/ICON.md); system appearance and Finder/Dock review remain open.
- Layout: A native split workbench puts the source preview beside the editable OCR result. Preserve the source orientation; keep the preview bounded to 1600 px on its long edge. The image and text pane remain independently resizable. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: User-selected still images or pasted screenshots; no screen recording, global hotkey or direct screen-region capture. Vision OCR, up to 64 MiB input and 40 megapixels, downsampled to at most 4096 px for recognition. The language picker offers Auto and filters configured languages through the installed Vision request’s supported identifiers. A separately downsampled 1600 px JPEG preview stays in memory with the result and is cleared with the job/window. Reading order and accuracy may vary; no layout reconstruction or translation. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: Recognize a synthetic screenshot with known text, compare character errors, verify preview orientation and its pixel cap, test malformed and oversized images and cancellation. Verify only explicit copy/export leaves the window. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

The editable icon source, concept board, size review and AppIcon catalog are present. The packaged icon was visually inspected at 256 px and 32 px; Finder/Dock/system appearance and independent design review remain open. Localized String Catalogs and captured runtime UI review remain outstanding. No app UI visual acceptance claimed.
