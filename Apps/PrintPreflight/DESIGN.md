# Print Preflight design

Native resizable desktop window, standard controls, system typography, keyboard-friendly actions, explicit empty/progress/error states and clear review boundaries. Use native file dialogs. No webview, external fonts or hidden network calls. Product-specific accessibility and visual polish must be tested on actual hardware before release.

Primary workflow: Batch PDF geometry checks and client review report. Not a PDF/X validator.

Inherits the [Mac Foundry design standard](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). The following defines the target experience; it does not certify current implementation.

## Product-specific direction — The Proofing Bench

**Character:** precise, composed, technical. **Promise:** know what was checked, what needs attention and why before the job goes to press.

The primary object is the printable page, not a severity dashboard. A native three-pane workbench is the design target: source files and issue counts (240 pt), neutral page canvas (flexible), rule inspector (320 pt). Default 1200 × 760; at the 800 × 540 compact target, allow sidebar/inspector collapse and preserve page zoom. Do not tint or otherwise distort artwork; draw toggleable labeled guides over a color-neutral canvas.

**Signature interaction: issue-to-geometry.** Select a bleed warning and reveal the page, its relevant edge, measurement and expected threshold. A printer should see the failure without manually opening another app. Page boxes must not imply that ink/art actually reaches those boxes. Unsupported analysis stays in a separate visible coverage section; effective fallback boxes are not explicit source boxes.

| Surface | Design target |
|---|---|
| Job header | Current job, profile, measurement units, revision and inspection action |
| Source table | File, pages, warnings, checked/not checked; sort/filter, batch selection and per-item errors |
| Canvas | Fit page/width, zoom, page navigation, trim/bleed/media guides with labels and distinguishable strokes |
| Inspector | Rule name, actual vs target, page/edge, severity, evidence and next action; profile edit separately |
| Review/export | Exact rules and settings used, coverage, file references, findings and review space; no press-ready certificate |

Commands: native Open/Add, Find, zoom, next/previous page; domain Inspect and Export Review commands in menu and toolbar, with checked focus-scoped shortcuts. Import by Finder drop or picker; folder enumeration must show skipped/unsupported items and scope. Cancel preserves explicitly completed results only. Changed thresholds invalidate stale findings. Never silently fix source PDFs. Any future fix gets a before/after preview, explanation and a separate output copy.

**Identity:** registration corners surrounding a single page, restrained teal/graphite custom art accents (root palette), no ink-splash gradients. The selected icon uses outer registration crosses around an inset trim frame; see [brand/ICON.md](brand/ICON.md). Status colors remain semantic. Icon concept: one precise registration frame with a visible bleed offset, legible at 16 px.

**Acceptance:** demonstrate a synthetic mixed batch with correct/insufficient/missing-box cases, navigate a warning to evidence with keyboard, resize without losing required controls, verify measured report fields and inspect actual output. Color, font, resolution, ink coverage and PDF/X checks need their own fixtures before claims. Compare time-to-find-and-explain a defect with a real printer's current workflow; involve a print specialist before launch.

**Implementation status:** the preview checks effective bleed geometry and optional target trim, then reports exact profile values and explicit unsupported checks. Source code clears findings when selected files or geometry values change. Synthetic tests cover correct and insufficient bleed, trim mismatch, missing boxes, source preservation and report disclaimers. Native UI, artwork coverage, color, image resolution, ink, font and PDF/X checks remain outside the verified scope; no press-ready claim is supported.

**Implementation update (mac-improve 20261215-0439, unit-tested only):** a Proof menu (⌘O add, ⌘R inspect, ⌘. cancel, ⌘E export, ⇧⌘⌫ clear) shares one enablement state with the window buttons. Finder drop adds PDFs or folders and names any refused item. A trim preset menu fills width and height, and an inline sentence explains an invalid profile before Inspect. Findings are grouped by file with "Warnings: N · To review: N" headers; each row shows a symbol plus a word (only the symbol is tinted) and reads as one VoiceOver sentence. The window chrome is localized in nine languages; engine findings and the review PDF stay English. The three-pane canvas and the issue-to-geometry interaction are still not built. No UI audit or screenshot exists for this build (screen locked during the run).

**Implementation update (mac-improve 20261218-2238, unit- and render-tested only):** first cut of the signature interaction. Selecting a page finding opens a 280 pt inspector that draws media (dotted), bleed (dashed) and trim (solid) boxes to scale on a neutral background, marks a short edge with a thicker orange stroke plus the word "short", and lists trim size, measured bleed per edge, the requirement and a note when a box is an effective fallback. No artwork is drawn ("Page boxes only. Artwork is not shown or checked."). Short values round down so they never read as the requirement. Proof ▸ Next/Previous Warning (⌘] / ⌘[) step through warnings; ⌘C on the list and Proof ▸ Copy Finding (⇧⌘C) copy the report line. Window chrome in 15 languages. Not reviewed on screen (Mac in use during the run).
