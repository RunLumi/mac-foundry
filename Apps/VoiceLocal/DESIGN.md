# VoiceLocal — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Local transcription sheet.
- Signature: Select audio, require on-device processing, watch provisional text, then review and export.
- App icon: a short local waveform resolves into two editable transcript lines. See [brand/ICON.md](brand/ICON.md); system appearance and Finder/Dock review remain open.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Imported audio only, English (US) recognition, on-device service availability required, no cloud fallback. 64 MiB input and 180-second recognition timeout; partial/cancelled results are not final. Source playback releases scoped access on natural finish or manual stop; state lifecycle tests do not verify device output. No diarization, timestamps, microphone recording, long-file chunking or offline model download. Permission and consent required. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: Playback-state tests cover natural finish, replay, manual stop and stale callbacks. They do not establish real-device audio. Also test known synthetic speech, denial, local-recognition unavailability, timeout, cancellation and final review/export. Verify signed offline behavior and no network fallback. Original audio remains unchanged. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
