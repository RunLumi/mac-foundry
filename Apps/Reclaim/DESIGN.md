# Reclaim — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Storage evidence table.
- Signature: Rank files by logical size with proportional bars, search and Finder reveal.
- Icon direction (concept only, not an asset): Segmented disk with one highlighted slice.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Cmd+O for selection, keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Logical sizes, not allocated/reclaimable disk bytes. No Full Disk Access, system-data analysis, cache removal, package interiors or deletion. Scan refuses partial/oversized scope; results are a snapshot. User selects inputs/destination; no network, telemetry or account. Results stay in memory except explicitly exported derivatives. No silent overwrite.
- Evidence: Compare ranked sizes to synthetic fixtures including hidden files and links; check ordering, cancellation and source hashes; do not present summed bytes as recoverable disk space. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.

## Feature-completion revision
Selected-folder logical-size analysis with file-extension summary, size/type filters and explicit CSV export. No automatic deletion, allocated-space or recoverable-space claim. Paths in CSV are sensitive; export only on request.
Acceptance: Compare counts, byte sums and filtering to independent synthetic fixtures; inspect CSV escaping and formula-injection handling; test large scopes.
