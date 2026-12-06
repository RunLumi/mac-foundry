# PhotoTidy — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Two photo-review benches: byte-identical groups and visual-candidate pairs.
- Signature: Inspect two bounded thumbnails side by side, compare their source paths and fingerprint distance, then reveal the originals. Similarity never chooses a file to delete.
- Icon direction: two offset photo frames with a mint matching-corner bracket in each image, on a muted violet field. Three silhouettes and selection rationale are recorded in [brand/ICON.md](brand/ICON.md); editable source and 1024 px master are in `brand/`. The macOS AppIcon asset set is integrated. Finder, Dock, app-switcher, system-mask, dark/tinted and App Store render checks remain open.
- Layout: Separate Exact duplicates and Similar photos tabs. Exact mode groups identical bytes and shows candidate paths; Similar mode places a ranked pair list beside two source thumbnails. Keep both originals equally accessible. Visible scan scope/counts and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Exact duplicates use SHA-256; visual candidates use a 9×8 grayscale dHash with Strict/Normal/Broad thresholds 3/6/10, up to 1,000 still images and 500 displayed pairs. dHash misses some resized and rotated variants and can include false matches; no deletion is automated. Thumbnails, paths and file names stay in session memory; hidden files, package interiors and symlinks are excluded. No Photos library mutation, network, telemetry or account.
- Evidence: Synthetic tests cover exact copies, JPEG re-encoding, a 2× resize, EXIF-restored orientation, a raw quarter-turn, a distinct stripe pattern, corrupt input, pair truncation and unchanged file hashes. The resize only paired at Broad in this fixture; rotation did not pair. These checks do not establish real-world precision or recall. Test a representative labeled corpus plus keyboard, accessibility, appearance, window and cancellation behavior before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
