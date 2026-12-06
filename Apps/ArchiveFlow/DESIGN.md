# ArchiveFlow — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Archive workbench.
- Signature: A file list turns into an explicit archive manifest, then a new ZIP.
- Icon direction: selected sealed archive pouch with a central zipper line and warm-metal slider on deep teal. Three concepts and the selection rationale are recorded in [brand/ICON.md](brand/ICON.md); the editable renderer and 1024 px master are in `brand/`. The macOS AppIcon asset set is integrated. Finder, Dock, application-switcher, system-masked, dark/tinted and App Store render checks remain open.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Cmd+O for selection, keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: ZIP32 STORE/DEFLATE creation and CRC-checked extraction of flat regular files into a new folder. Names must be safe, unique and UTF-8; encrypted, special, nested, ZIP64 and unsupported entries are rejected. The central-directory view is not a complete archive inspection. No RAR/7z or folder archives. User selects inputs/destination; no network, telemetry or account. Results stay in memory except explicitly exported derivatives. No silent overwrite.
- Evidence: Independently test a system-produced ZIP and the writer with `unzip -t`. Synthetic adversarial tests cover CRC mismatch, symlink/FIFO metadata, normalized collisions, local/central mismatch, invalid offsets, overlapping records and expanded-size limit; rejected extraction leaves the destination empty. These checks do not prove safety for every ZIP feature or archive bomb. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon artwork and target AppIcon assets are present. Localized String Catalogs and captured runtime design review remain outstanding; Finder/Dock/App Store appearance and dark/clear/tinted checks are still open. No visual acceptance is claimed.
