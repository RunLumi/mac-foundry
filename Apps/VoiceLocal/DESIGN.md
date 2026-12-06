# VoiceLocal — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Local transcription sheet.
- Signature: Select audio, require on-device processing, watch provisional text, then review and export.
- App icon: a short local waveform resolves into two editable transcript lines. See [brand/ICON.md](brand/ICON.md); system appearance and Finder/Dock review remain open.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Imported audio only. Recognition requires an available on-device service for the selected locale; no cloud fallback. Cap input at 512 MiB and two hours, split into 55-second temporary M4A segments, and keep only one segment on disk at a time in a 0700 VoiceLocal-owned directory. Delete each segment after recognition and remove the workspace on completion, pause, cancel or window close. Pause/resume is available within the current app session; completed text stays in memory and is not persisted, so relaunch starts over. The source file is fingerprinted and rechecked before resume. Segment boundaries and temporary AAC encoding can affect recognition; review against the original. No diarization, microphone recording or model downloads. Require permission and consent. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: Playback-state tests cover natural finish, replay, manual stop and stale callbacks; they do not establish real-device audio. Chunk tests must cover duration limits, contiguous bounds, timestamps, source changes, cancellation and temp cleanup. A synthetic speech corpus may measure fixture character error only. Still verify signed offline behavior, supported locales and actual device output. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
