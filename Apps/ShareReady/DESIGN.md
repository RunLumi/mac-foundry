# ShareReady — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Before-and-after compression station.
- Signature: Choose a byte budget, see the actual resulting file size and preview, then save a separate derivative.
- Icon direction (concept only, not an asset): Document squeezed between two inward arrows.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Cmd+O for selection, keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Still image to JPEG only (lossy); max input 64 MiB, 40 megapixels; output downsampled as needed, transparency not preserved. PDF/video conversion, bulk processing and metadata stripping assurance not implemented. Not a lossless transform. User selects inputs/destination; no network, telemetry or account. Results stay in memory except explicitly exported derivatives. No silent overwrite.
- Evidence: Use synthetic PNG/JPEG/HEIC fixtures, check output decoding, exact byte budget and source hashes. Test alpha, orientation, corrupted and oversized inputs, and existing destination refusal. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.

## Feature-completion revision
Image-to-JPEG, image-only PDF (up to 30 pages) and lossy short MP4 (up to 5 minutes) compression with actual output byte limit and basic readback. PDF loses interactive/text structures; not redaction. Video presets may fail to meet limit; no partial video accepted based on duration check. Temporary files removed on normal completion, abrupt recovery pending.
Acceptance: Verify image quality/orientation, PDF page appearance/geometry and video playback/audio/duration independently; exact byte budget and unchanged source for each; test permission, disk and cancellation.
