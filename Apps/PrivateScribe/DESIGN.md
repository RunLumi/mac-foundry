# Private Scribe design

Native resizable desktop window, standard controls, system typography, keyboard-friendly actions, explicit empty/progress/error states and clear review boundaries. Use native file dialogs. No webview, external fonts or hidden network calls. Product-specific accessibility and visual polish must be tested on actual hardware before release.

Primary workflow: Consent-based local microphone/audio transcription, draft notes and manual review.

Inherits the [Mac Foundry design standard](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). The following defines the target experience; it does not certify current implementation.

## Product-specific direction — The Listening Desk

**Character:** discreet, warm, grounded. **Promise:** the professional remains in control of the session record and its final wording.

Primary object: the source transcript and editable professional draft, not an AI conversation. Default 1120 × 740, compact 850 × 560, split pane adjustable between transcript and note. Reading text starts around 15–17 pt and supports independent zoom. Source timestamps/uncertainty belong beside the passage they describe. Use a small clear recording indicator and elapsed time, not a distracting pulsing hero animation.

**Signature interaction: evidence-linked drafting.** When reliable alignment is implemented, selecting a generated claim reveals the relevant source span. Missing or untraceable information is explicitly marked for review. Do not invent timestamps, confidence scores or citations when unavailable.

| Moment | Design target |
|---|---|
| Ready | Explicit consent, supported locale/model availability, record/import action, retention explanation |
| Recording | Elapsed time, device/input status where known, obvious Stop, clear privacy state |
| Transcribing | Phase/progress where measurable, cancel, incomplete/failed state without false completeness |
| Transcript review | Editable source, uncertain passages, explicit completeness/accuracy review |
| Drafting | Template choice, draft indicator, editable sections, availability and length limitations |
| Export | Review confirmation, format, destination, delete-app-recording option; success/failure and retained artifacts |

Commands: Import Audio, Record/Stop (focused, deliberate, conflict-checked), Find, Copy Reviewed Note, Export, Clear Session. Do not capture globally or start a session automatically. Respect standard text editing and undo. If notes/transcript change, reset dependent approvals and indicate stale drafts; avoid erasing independently authored work without consent. Handle audio permissions at point of need. App-created audio is stored in the sandboxed Application Support directory until explicit deletion or the user opts into deletion after export. Closing the window stops active recording/transcription but preserves the in-process session; after relaunch, a pending audio file is recoverable, while transcript and draft text are not persisted. Imported audio is never deleted. App-created audio deletion is not secure erasure. Do not expose transcript or note text in diagnostic exports.

**Identity:** one continuous line resolving into structured note marks; sage/neutral custom accent, no medical-cross icon or generic AI sparkles. The App Store icon uses this trace-to-note motif; see [brand/ICON.md](brand/ICON.md). Privacy and human review must be readable without color. No gamified streaks, fake typing animation or manipulative upsell inside a session.

**Acceptance:** synthetic session audio, permission denied and no model, timeout/cancel, transcript correction, editable draft, stale review reset, export failure, successful export and opt-in recording cleanup. Validate long sessions, languages, accuracy and retention on supported hardware before commercial claims. Domain experts evaluate omissions and invented facts. Do not claim HIPAA compliance based only on on-device processing.

**Implementation status:** the session model lives at app scope; closing the window stops active work but does not delete the app-created recording. A pending recording is kept in sandboxed Application Support and reloaded with consent off. Synthetic tests cover window-close retention, relaunch recovery, explicit deletion and storage failure. Transcript and draft text remain in memory only and are not recovered after process exit. Source linking, long-session segmentation, audio playback and domain validation are not assumed implemented.

**Keyboard path and review strip (2026-12-16, mac-improve 20261216-0742):** a Session menu mirrors every workspace action through the same gates (Start/Stop Recording ⇧⌘R, Import Audio… ⌘O, Transcribe Recording ⌘T, Cancel Transcription ⌘., Draft Locally ⇧⌘D, Export Reviewed Note… ⌘E, Delete Local Recording without a shortcut, Clear Session… ⇧⌘⌫). Under the status line, a review strip shows Consent → Transcript checked → Draft → Reviewed with a symbol and text for each step, plus the single next required step; VoiceOver reads it as one element. While recording, a small dot and "Recording m:ss" in monospaced digits appear next to Stop, with no animation. Export and the review confirmation stay unavailable while any "[Clinician to complete from transcript]" template marker remains. Window chrome is localized into nine languages (not native-reviewed); status and error lines, permission prompts, SOAP/DAP section names and template text remain English. Verified only by unit and hosted render tests; XCUITest, VoiceOver and screenshots have not been run.
