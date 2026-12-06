# ArchiveFlow — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Archive workbench.
- Signature: A file list turns into an explicit archive manifest, then a new ZIP.
- Icon direction (concept only, not an asset): Sealed archive with a zipper line.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Cmd+O for selection, keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: ZIP32 only; STORE (no compression) creation for 1–500 regular files, 64 MiB input. UTF-8 names; no folder archive, extraction, encryption, RAR/7z, ZIP64, or payload validation. Central-directory preview is not proof that archived bytes are safe. User selects inputs/destination; no network, telemetry or account. Results stay in memory except explicitly exported derivatives. No silent overwrite.
- Evidence: Create a ZIP from two synthetic files; independently run unzip -t and compare extracted bytes. Reject duplicate names, malformed directory and oversized input; confirm originals and existing destinations unchanged. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.

## Feature-completion revision
Bounded ZIP32 STORE/DEFLATE creation, central directory preview and CRC-checked extraction of flat regular files into a new folder. Rejects path traversal, nested paths, special files, duplicate names, encrypted/unsupported entries, oversized expanded data. No RAR/7z, ZIP64, directory archives, encryption or claims of untrusted archive safety beyond these checks.
Acceptance: Test with independent unzip, corrupt CRCs, traversal, symlinks, ambiguous Unicode names and expanded-size caps; verify no overwrite and cancellation.
