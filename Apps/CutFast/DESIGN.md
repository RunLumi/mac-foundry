# CutFast — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Precise range-trimming station.
- Signature: Set an explicit start/end interval, inspect estimated length, export to a new MOV and read back duration.
- App icon: two warm trim brackets frame a compact film strip. See [brand/ICON.md](brand/ICON.md); small-size, system-appearance and Finder/Dock review remain open.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Passthrough MOV export only for compatible files; 2 GiB source cap, 4-hour duration cap. No re-encoding fallback, multi-cut editing, player or frame-accurate guarantee. Actual cut boundaries may differ due to codecs/keyframes. Each temporary export uses a private, app-named system-temp folder and is removed after a normal finish or failure. An abrupt exit can leave a clip there. A later app launch removes only recognized job folders older than 24 hours whose recorded process is no longer active and whose contents are known regular files; fresh, active, malformed, unrelated, or symlinked folders are retained. Cleanup is not secure deletion, and an orphan can remain until a later launch. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: Use synthetic MOV with audio/video tracks, trim a known interval, independently check streams, timestamps, duration, playable output and unchanged input. Test incompatible codecs, cancellation, disk exhaustion and existing destination. Do not claim frame accuracy or universal losslessness. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
