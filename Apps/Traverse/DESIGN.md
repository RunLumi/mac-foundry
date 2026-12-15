# Traverse — Product design contract

Inherits [Mac Foundry DESIGN.md](../../DESIGN.md) and [security contract](../../docs/SECURITY.md).

## Identity
- **User, context and pressure:** a title examiner or landman with a deed open, a closing date, and many descriptions to clear. They know bearings and distances and want certainty fast, not a drafting program.
- **Primary job, working object and valuable output:** the working object is the legal description as written. The output is a verdict (closes, does not close, incomplete) with numbers they can cite, and the call to fix when it does not close.
- **Emotional promise:** certain, quiet, exact.
- **Working metaphor / desktop archetype:** the plotting table. The deed sits on the left with each call pencil-underlined, the plat is drawn to scale on the right, and the closure stamp sits under the plat. A document-based editor, one description per window.
- **Signature interaction: walk the boundary.** ⌘] and ⌘[ step through the calls. The current call is lit in the text and drawn bold, with its arrow and label, on the plat. Clicking a leg selects its words; clicking in a call selects its leg. When the parcel does not close, the stamp names the single call change that would close it, and Apply (undoable) rewrites only that bearing or distance in the text. This makes the hunt for the bad call, normally done by re-plotting by hand, a single glance.
- **Icon:** a deep teal tile with a pale drafting sheet and a five-sided parcel drawn in ink, with one short red gap at the point of beginning. Accent: survey-ink teal (#1E5A5A light, #7CC4C0 dark). Status colours are semantic and always come with a symbol and words.
- **Anti-reference:** not a CAD canvas with tool palettes, not a GIS map, not a sidebar-and-cards dashboard, not a form of numbered input rows.
- **Competitors and references (2026-12-10):** Net Deed Plotter (word-processor-like call editor, separate map window); Sandy Knoll Metes and Bounds (data-entry form, Pro closure analyser); BoundaryLogic Trace (cloud). Transferable lessons: keep the description as text, the way it is written in the deed (Deed Plotter's strength), and keep the numbers always visible (Trace).

## Workspace
- **Sizes:** default 1180 × 760, minimum 860 × 540. Two panes in a split view: Description (min 340 pt) and Plat (min 380 pt). The closure stamp is fixed under the plat; "Needs attention" appears under the description only when there are issues.
- **Primary flow:** New (⌘N), paste or Import Description… (⇧⌘I), or drop a file; the calls underline as you type and the plat draws; read the stamp; walk the calls (⌘] ⌘[); Apply a suggestion if it matches the source deed; Export Closure Report… (⌘E) or Export Calls as CSV… (⌥⌘E); Save (⌘S).

```
┌ Description ──────────────────────┬ Plat ─────────────────────────────┐
│ Commencing at … thence S 12°15'30"│           N ↑                      │
│ E, 85.40 feet to … POINT OF       │     ╱‾‾‾‾‾‾╲                       │
│ BEGINNING; thence N 05°16'48" E … │    ╱  3     ╲                      │
│ ▔▔▔▔▔▔▔▔▔▔▔▔▔▔ (selected call)    │   ●POB──────╯    ⟵ gap in red      │
│                                   ├────────────────────────────────────┤
│ Needs attention (only if issues)  │ ✕ Does not close · off 533.41 ft   │
│                                   │ Call 3 probably reads S, not N [Apply]│
└───────────────────────────────────┴────────────────────────────────────┘
```

- **Secondary windows:** none. Multiple descriptions = multiple document windows (system tabs supported).
- **Commands:** File: Import Description… ⇧⌘I, Export Closure Report… ⌘E, Export Calls as CSV… ⌥⌘E. Call menu: Edit Description ⌥⌘D (returns focus to the text), Next Call ⌘], Previous Call ⌘[, Apply Best Suggestion ⌥⌘A. The description editor takes focus when a window opens. Precision threshold: toolbar picker, also saved in the document. Help: Open Sample Description.
- **Drag/drop, undo, cancellation:** drop .txt/.rtf/.docx/.pdf on the window to import (replaces the text as one undoable edit). Text edits and Apply suggestion are undoable through the document's undo manager. Recomputation runs off the main thread and is cancelled and restarted on every edit; the typo search checks for cancellation.

## States and trust
- **First launch / empty:** the description pane shows a placeholder: paste a description or import a file; "Open Sample Description" is offered. The plat shows a quiet "No calls yet."
- **Ready (closes):** green checkmark + "Closes within 1:10,000", then error, precision, area in acres and sq ft, perimeter.
- **Open:** red xmark + "Does not close within 1:10,000 · off 533.41 ft". The plat draws the gap in red, dashed. The closing course is stated. Suggestions are listed; none is applied automatically. If two changes close it equally, both are shown and none is preferred.
- **Incomplete:** orange triangle + "Incomplete: closure not checked", with the reasons (unreadable bearing, bearing without distance, curve without chord, fewer than three courses). Never green.
- **Chords:** a note says curves are plotted as chords and the area excludes arc segments.
- **Error:** import failures use specific, actionable alerts (no text layer, too large, unsupported type). Export verification failure: nothing is saved.
- **Stale:** results always correspond to the current text; while recomputing, the previous result stays visible.
- **What is not checked** (stated in the report): monuments, the ground, adjoiners, record title, arc segments, legal sufficiency.
- **Source ownership:** imported files are read-only; exports are new files; apply edits the document text only.

## Accessibility and performance
- Text editor is a native NSTextView (VoiceOver, Dynamic Type through system text size, full keyboard). The plat has an accessibility representation: a list of call buttons ("Call 3, S 29°58'14" E, 307.77 feet") that select the call; the stamp is a single readable element with its verdict text.
- Keyboard path: ⌘N (editor already focused), paste, ⌘] / ⌘[, ⌥⌘A, ⌘E, ⌘S; ⌥⌘D returns to the text. With Full Keyboard Access, Tab also reaches the threshold and suggestion buttons. Not yet exercised keyboard-only on a running build.
- Contrast: text on system backgrounds; the accent only for selection and the parcel line; status uses symbol + word.
- Budget (hypothesis, to measure): recompute < 50 ms for a 100-call description on Apple silicon; input capped at 500,000 characters and 20 MB files; typo search linear in calls.

## Acceptance and validation
- [x] Signature workflow demonstrated with synthetic inputs (unit tests and the sample description).
- [x] Primary and failure states inspected by eye in light/dark at default (1180×760) and minimum (860×540) size, Debug build, synthetic fixtures (`DesignAssets/`). Fixed from that inspection: region-dependent number grouping, figures shown for unchecked descriptions, suggestion rows truncating at minimum width, the selected leg hiding its number.
- [ ] Keyboard, VoiceOver and accessibility inspection completed (not done).
- [x] Export read-back: the PDF is re-opened with PDFKit and checked for verdict, numbers and every bearing before it is saved.
- [ ] Real descriptions from buyers (none yet).
- [ ] Design scorecard by a human reviewer.

## Decision log
- 2026-12-10: Text-first editor, not a call-entry form. Alternatives: Deed Plotter-style grid. Reason: examiners work from the deed text; ranges back into the text let suggestions be applied precisely. Uncertainty: real descriptions may need parsing rules we have not seen.
- 2026-12-10: Curves plot as chords only, and a curve without a chord blocks the verdict. Reason: closure stays truthful without implementing curve geometry. Area with chords is flagged.
- 2026-12-10: Typo search suggests, never applies. Reason: a change that closes the figure is not proof the deed says so.
- 2026-12-10: Survey figures use US notation (1:10,000; 162,410 sq ft) whatever the Mac's region. Reason: the deed text uses it, and mixing a regional grouping mark with the deed's decimal point made numbers ambiguous in the first screenshots.
- 2026-12-10 (review): commencement calls are recognised only when the text before the first call says "Commencing"; a second "Beginning at" blocks the verdict as a second tract; every `thence` clause must contain a readable call or the verdict is Incomplete; "due North/East/South/West" are read. Area is withheld for a boundary that crosses or retraces itself.
