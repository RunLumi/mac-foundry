# ShareReady — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Before-and-after compression station.
- Signature: Choose a byte budget, inspect the derivative and its actual size, then save a separate file. The current image tab previews its JPEG; the PDF and video tabs show metadata only and still need an in-app preview.
- Icon direction (concept only, not an asset): Document squeezed between two inward arrows.
- Layout: Three task tabs (Image, PDF, Video) share one compression station. The selected source and byte budget stay near the action; image output uses a side-by-side preview. PDF/video currently lack output previews. Visible import/action, scope and status; no dashboard or account wall. Cmd+O for selection, keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Image-to-JPEG (lossy; input capped at 64 MiB/40 MP), image-only PDF (1–30 pages), and lossy MP4 (source capped at 512 MiB/5 minutes). PDF page appearance and geometry are not checked; PDF text and interactive structures are lost. Video checks file size, duration and a video track, but not audio or playback. Temporary video files are cleaned on normal completion only; force-quit cleanup is unverified. No batch processing or metadata-stripping assurance. User selects inputs/destination; no network, telemetry or account. Results stay in memory except explicitly exported derivatives. No silent overwrite.
- Evidence: Use synthetic image, PDF and video fixtures. Independently check image decoding/orientation, every PDF page's render and geometry, video playback/audio/duration, exact byte budgets and source hashes. Test alpha, corrupt and oversized inputs, cancellation, crash recovery and existing-destination refusal. Test light/dark, VoiceOver, keyboard, window resize, focus and actual memory/latency on a real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.

## Feature-completion revision
Image-to-JPEG, image-only PDF (up to 30 pages) and lossy short MP4 (up to 5 minutes) compression with actual output byte limit and basic readback. PDF loses interactive/text structures; not redaction. Video presets may fail to meet limit; no partial video accepted based on duration check. Temporary files removed on normal completion, abrupt recovery pending.
Acceptance: Verify image quality/orientation, PDF page appearance/geometry and video playback/audio/duration independently; exact byte budget and unchanged source for each; test permission, disk and cancellation.
