# Reclaim — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Storage evidence table.
- Signature: Rank files by logical size with proportional bars, show file-system-reported allocated blocks when available, then search and reveal in Finder.
- Icon direction: a four-segment storage platter with one amber slice highlighted in place on a deep-sage field. Three concepts and selection rationale are recorded in [brand/ICON.md](brand/ICON.md); renderer and 1024 px master are in `brand/`. The macOS AppIcon asset set is integrated. Finder, Dock, app-switcher, system-mask, dark/tinted and App Store render checks remain open.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Cmd+O for selection, keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Show logical bytes separately from file-system-reported allocated blocks. Allocation may be unavailable; APFS clones may share blocks, so per-file values can overlap and do not estimate recoverable bytes. The scan announces its 20,000-item bound and skips hidden items, package interiors and symbolic links; unreadable or oversized scopes abort without partial totals. No Full Disk Access, system-data analysis, cache removal or deletion. Results are a snapshot. CSV keeps full absolute paths unchanged and is user-exported only. No network, telemetry or account.
- Evidence: Synthetic tests cover hidden/package/link exclusions, scan limits, case-insensitive name/type filtering, logical-size totals, sparse-file allocation, missing allocation metadata and RFC 4180 CSV quoting for unusual/formula-like basenames. They do not establish full-volume accuracy, unique APFS storage or reclaimable space. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon artwork and target AppIcon assets are present. Localized String Catalogs and captured runtime design review remain outstanding; Finder/Dock/App Store appearance and dark/clear/tinted checks are still open. No visual acceptance is claimed.

## Feature-completion revision
Selected-folder logical-size analysis with file-extension summary, size/type filters and explicit CSV export. No automatic deletion, allocated-space or recoverable-space claim. Paths in CSV are sensitive; export only on request.
Acceptance: Compare counts, byte sums and filtering to independent synthetic fixtures; inspect CSV escaping and formula-injection handling; test large scopes.
