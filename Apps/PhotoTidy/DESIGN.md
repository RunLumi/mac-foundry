# PhotoTidy — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Duplicate review contact sheet.
- Signature: Compare duplicate groups by estimated redundant bytes and reveal individual originals.
- Icon direction (concept only, not an asset): Two offset picture frames with a matching corner.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Cmd+O for selection, keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Exact byte SHA-256 matches only; no perceptual similarity, Apple Photos library mutation, thumbnail rendering, automatic keep decision or deletion. File names and paths remain in session memory; hidden files and package interiors excluded. User selects inputs/destination; no network, telemetry or account. Results stay in memory except explicitly exported derivatives. No silent overwrite.
- Evidence: Scan synthetic exact and near-duplicate fixtures; only identical bytes group. Symlinks excluded, no source mutation, duplicate groups and byte counts match independent hashes. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.

## Feature-completion revision
Exact byte duplicates plus separate, bounded dHash visual candidate pairs with in-memory thumbnails (up to 1,000 images, 500 displayed pairs). Similarity is heuristic, not a deletion recommendation. No Photos library changes or automated deletion.
Acceptance: Test exact and perceptual candidates on a labeled image corpus, measure false matches, skipped files and source hashes; review thumbnail orientation and accessibility.
