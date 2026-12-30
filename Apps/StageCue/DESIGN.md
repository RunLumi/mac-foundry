# Stage Cue design

Native resizable desktop window, standard controls, system typography, keyboard-friendly actions, explicit empty/progress/error states and clear review boundaries. Use native file dialogs. No webview, external fonts or hidden network calls. Product-specific accessibility and visual polish must be tested on actual hardware before release.

Primary workflow: CSV run of show, operator controls and dedicated confidence-monitor window.

Inherits the [Mac Foundry design standard](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). The following defines the target experience; it does not certify current implementation.

## Product-specific direction — The Live Control Room

**Character:** decisive, calm under pressure, highly legible. **Promise:** the operator knows what is happening now, what comes next and what the audience sees.

Two distinct surfaces: operator console and audience-facing confidence monitor. Operator default 1100 × 700, compact 720 × 480. Leading run-of-show list (300 pt), central transport panel (active cue, timer, start/pause, reset, adjust, next), persistent output status and preview. Audience output is deliberately minimal: near-black or user-chosen high-contrast background, current cue/time, optional speaker and next cue. Size based on display dimensions and viewing distance, not the operator UI's type scale.

**Signature interaction: preview-to-live confidence.** Operator can see exactly what the speaker sees without mixing the audience display with controls. Design explicit preview, live, paused, overtime, blackout and disconnected states; do not claim verified output connectivity unless the implementation measures it.

| Surface | Design target |
|---|---|
| Run of show | Cue order, speaker, planned time, selection/current/next distinction, edit and reorder |
| Transport | Large tabular timer; clearly named action; distinct pause and stopped states; bounded adjustment |
| Output | Actual destination, preview, connection status where measurable, deliberate blackout |
| Confidence monitor | Current title, time, optional speaker/next cue; no app menus or unexpected overlay in live presentation |

Commands: Show menu for Start/Pause, Reset, Next/Previous, Adjust Time, Blackout, Open Monitor. Bind Space to transport only when focused there; never while typing. Keep shortcuts discoverable and test with input focus. During live operation prevent accidental edits or require explicit transition out of live mode. Blackout and recovery need unambiguous controls and keyboard access. Maintain timer from monotonic time; display sleep prevention must end when no longer needed. Do not resume live output on relaunch without explicit operator action.

**Identity:** stage aperture with a single time arc, muted violet accent for brand only. The selected icon uses this aperture/time-arc mark; see [brand/ICON.md](brand/ICON.md). Green/amber/red are status roles accompanied by text/icons. Audience timer digits use stable widths; overtime includes sign and wording. Avoid animations, flashing warnings and fine hairline fonts that fail at distance. The icon does not claim a connected or verified audience display.

**Acceptance:** CSV with quoted/unicode titles, add/edit/reorder/round trip, selected-cue identity after reordering, and reorder refusal while live; start/pause/resume/reset, timer accuracy through load, overtime and adjustment, focus conflict, blackout/recovery, full-screen output and display unplug/reconnect on actual hardware. Verify readability from representative viewing distance and safe failure behavior. NDI/OBS/alpha output requires separate tested integration before marketing.

**Implementation status:** the operator list has explicit Move up/Move down controls for the selected cue; both the controls and model reject reordering while the timer runs. Timer elapsed time uses `ContinuousClock` and the model supports deterministic instant-based checks. External display routing, connection verification and video transport are not assumed implemented.

**Implementation update (mac-improve 20261216-0150):** the Show menu now exposes the transport and output commands with shortcuts — Start/Pause (⌘↩), Previous (⌘[), Next (⌘]), Reset (⇧⌘R), −30 s (⌘-), +30 s (⌘=), Toggle Blackout (⌘B), Open confidence monitor (⇧⌘M), Import CSV (⌘O) and Export CSV (⌘E) — following the focused operator window's state. Cue rows and the timer carry VoiceOver sentences (title, speaker, duration, current state; remaining or overtime seconds). Host chrome, cue editor, monitor labels and accessibility text are localized in nine languages (46 keys); default sample cue data, CSV headers, shared engine errors and FoundryCore clock formatting remain English. Existing Space shortcut and live-editing refusal are unchanged. No runtime UI review, accessibility audit or walkthrough ran because the console screen was locked during this run. External display connection/NDI/OBS, sleep/wake, two-hour runs, light/dark, Increase Contrast, VoiceOver, minimum-size localized layouts and icon surfaces remain unverified for this build. No visual or runtime acceptance is claimed.

**Implementation update (mac-improve 20261230-1036):** the run of show shows the planned total and each cue's planned start offset; the monitor and operator clock show the words "Over time" in overtime, so overtime is not signalled by colour alone (six new strings in nine languages, machine-drafted). Unit-tested only; no on-screen review, audit or hardware check ran.
