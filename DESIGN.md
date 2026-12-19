# Mac Foundry — Desktop Design Standard

**Version:** 1.3 · **Research reviewed:** 2026-12-06 · **Audit rules added:** 2026-12-08 · **Scope:** Every Mac Foundry application and every user-facing change.

> Familiar hands. Original instruments. Verifiable outcomes. Recoverable mistakes.
>
> Make a professional feel capable, unhurried and certain about what the software actually did.

This is a production design contract, not a moodboard. It governs native desktop behavior, information architecture, visual identity, speed, accessibility, evidence, privacy, and release quality. Each app inherits this standard and owns its own `Apps/<Name>/DESIGN.md`. The latter must define a distinct product-specific design, not duplicate this document.

The design target is a Mac application that a specialist would willingly pay for, use for hours, and trust with consequential work. A beautiful screenshot is insufficient. The work itself must become easier, faster, safer and more intelligible.

## 0. Premium feel is mandatory

Premium is how the app feels during a real job. The work is easy to see, the next action is clear, controls respond promptly, and the result earns trust. Apply this standard to every app and every user-facing state. A visible craft defect blocks acceptance of the affected UI.

### Reference bar

- **Apple.** Use macOS conventions for windows, menus, focus, selection and materials. Keep the work visible as the window changes size. Use system materials where they clarify the relationship between controls and content. [Designing for macOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos/) · [Focus and selection](https://developer.apple.com/design/human-interface-guidelines/focus-and-selection/) · [Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- **Things.** Give the first useful action a clear place and make frequent actions reachable from the keyboard. Keep keyboard commands discoverable in the menus. [Things for Mac keyboard shortcuts](https://culturedcode.com/things/support/articles/2785159/)
- **Panic Transmit.** Give adjacent panes distinct jobs and organize them around the object and operation. Use alignment and selection to show how the panes relate. [Transmit](https://panic.com/transmit/)

Borrow principles and native conventions. Give each product its own composition, accent, icon and signature interaction.

### Build the feeling into the system

| Dimension | Required behavior |
|---|---|
| Hierarchy | Give the primary work object the largest useful space. Keep primary actions close to it and put the next action where the user is already looking. Use dividers and spacing to group related content. |
| Fit and finish | Define semantic tokens for type, spacing, surfaces, separators, focus and status in the app contract. Align labels, values and controls on repeatable guides. Use tabular digits where values need comparison. Reserve one restrained brand accent and pair status color with words or symbols. |
| Native handling | Keep selection, focus and scroll position predictable through resizing, filtering and changes to results. Use native menus, panels and command behavior. Give repeated work a visible keyboard path. |
| Response | Acknowledge input promptly. Use short transitions for changes in selection or context and respect Reduce Motion. Keep layouts stable while loading. |
| Completion and recovery | Give empty, busy, partial, failed and completed states the same care as the populated view. State what happened, where the output is and which action is available now. |
| Accessibility | Keep content legible across appearances and window sizes. Review focus, keyboard order, VoiceOver and contrast on the actual build. Resolve any conflict in favor of accessibility and task clarity. |

### Acceptance in review

Before implementation, define the app's visual hierarchy, signature interaction and one reference lesson for the workflow being changed. Before merging a UI change, inspect the actual build and screenshots at the default and smallest supported window sizes with synthetic data. Check the affected states in light and dark, and exercise the keyboard path. Record the build or source commit, fixture, evidence and remaining gaps in the PR. Fix visible issues with alignment, truncation, focus, legibility, feedback and native behavior before merging.

Use the existing design scorecard and app release rubric. A screenshot or score alone cannot satisfy correctness, accessibility, safety or release checks.

## 1. Design thesis: the quiet professional instrument

Mac Foundry makes software closer to a precision instrument than to a consumer social app. We compete on control, correctness, immediacy, expressive craft and the quality of the finished work.

| Principle | What it means in practice |
|---|---|
| Native by default | Familiar commands, windows, focus, file interactions, menus and controls. Invent only where the domain benefits. |
| Work is the interface | Put the document, waveform, evidence, timeline or production object in the foreground. Do not make people manage a dashboard instead of doing their job. |
| Calm power | Show substantial useful information without visual noise. Expose complexity on demand, not by burying the everyday workflow. |
| Truth before reassurance | Distinguish checked, unchecked, incomplete, estimated, failed and verified outcomes. Never color an unknown result green. |
| Fast hands | Repeated tasks become fluid with keyboard, drag/drop, batch actions, presets and predictable selection. |
| One signature | Every product has one memorable, task-specific interaction that improves the work, not just a different accent color. |
| Respect ownership | Local files, originals, user intent and exported work belong to the user. Privacy is concrete behavior, not decoration. |
| Beautiful at rest and in motion | Empty, busy, full, error, dark, small-window and high-density states receive equal craft. |

**Order of priority:** safety and accessibility → task success → native predictability → responsiveness → legibility → individuality → ornament. A lower priority cannot excuse a failure of a higher one.

A minimal screen that forces the user through six dialogs is not simplicity. A dense screen with excellent grouping and clear actions can be the simpler experience. Delete irrelevant information, not information professionals need to make decisions.

## 2. Research synthesis and design lineage

Use the primary references at the end of this document. These are observations and transferable patterns, not endorsements of all features or claims in the referenced products.

| Reference | Design lesson to adopt | What not to copy |
|---|---|---|
| Apple HIG for macOS [1–6] | Use the large workspace, menu system, precise inputs, native windows and customization as first-class capabilities. | Mobile-first navigation scaled up to desktop. |
| Apple SwiftUI and AppKit guidance [7–9] | Let the operating system supply window structure and evolving materials; choose a fitting scene for each task. | Manually recreating system chrome or glass on every surface. |
| Things [10] | Quick Entry and an extensive, discoverable keyboard vocabulary shorten recurring tasks. | Its visual identity or task-management layout. |
| Panic Transmit [11] | Two adjacent file contexts, contextual inspection, batch operations, and explicit activity turn a complex file task into a coherent workspace. | File browser metaphors in products without a file comparison job. |
| Raycast [12] | Search can lead directly to a selection-specific action; skilled users need not hunt through nested controls. | Making a command palette the only way to discover an operation. |
| Final Cut Pro [13] | A distinctive domain model, such as its Magnetic Timeline, can eliminate classes of routine errors rather than merely decorate an editor. | A dark video-editing console in every application. |
| Nielsen Norman Group [14–15] | Predictability, error prevention, efficient expert paths and immediate feedback are core usability properties. | Treating broad heuristics or response-time rules as a substitute for actual user testing. |
| Apple accessibility tooling and W3C contrast guidance [16–18] | Treat accessible interaction and measured legibility as engineering work. | Calling an automated audit proof of full accessibility or native-app legal compliance. |

The Foundry interpretation: **standard interaction grammar, distinctive working instrument**. People should recognize how to operate the app within seconds, while recognizing what makes this particular app worth choosing over a generic alternative.

Sources establish conventions and heuristics. Numerical thresholds, visual tokens, product concepts and scoring below are Mac Foundry design proposals, not requirements published by Apple or claims proven by customer research.

## 3. Product identity: create a recognizable instrument

Before a significant UI change, define a one-page identity brief:

- **User and moment:** Who is using the app, where, with what pressure, equipment and consequences?
- **Job:** What object is being transformed or inspected? What tangible output proves success?
- **Emotional promise:** Two or three adjectives, e.g. exact, grounded, discreet, composed.
- **Working metaphor:** Proofing bench, case desk, listening desk or stage console. It must explain task organization, not introduce decorative skeuomorphism.
- **Signature interaction:** One action that turns a previously slow, error-prone or tedious operation into a clear and fluid experience.
- **Visual fingerprint:** A distinct icon silhouette, restricted brand accent, one meaningful custom visualization and a recognizable spatial composition.
- **Anti-reference:** Describe what the app must never resemble.
- **Proof:** A 30–60 second synthetic-data demonstration that shows actual work being completed.

Run the grayscale test: remove color, brand name and logo. Can a user still identify the tool from its working structure? If not, add domain meaning rather than decoration.

Run the replacement test: if the same screen could become a finance app, CRM or AI chatbot just by replacing its labels, it is too generic.

Use competing products to learn useful interactions. Do not copy their branding, icons, proprietary visual assets or distinctive trade dress. A recognizable product metaphor is not permission to imitate another company's UI.

## 4. Choose the right desktop architecture

Avoid one universal navigation layout. Select based on how the job is performed.

| Archetype | Suitable for | Structure |
|---|---|---|
| Document workbench | PDF inspection, exhibits, image editing | Source or issue list → central document canvas → contextual inspector. |
| Comparison bench | Diff, reconciliation, proofing | Two aligned content panes, shared zoom/navigation when useful, narrow findings strip. |
| Task station | Single-purpose conversion, ingest, utilities | One primary workspace with options and activity near the job. |
| Editorial desk | Audio and writing | Timeline or transcript plus editable output, with an optional evidence inspector. |
| Live control room | Broadcast, event control | Run-of-show navigator, active transport panel, separate audience-facing output. |
| Library | Recurring projects, assets, records | Searchable collection with native table/list and selected-item detail. |
| Quick utility | Short, frequent tasks | Small utility window or menu bar entry only if persistence there is genuinely useful. |

### Window composition

- Use a native title bar with standard window controls and a title describing the current job or document.
- Leading region: navigation, source objects, collections, or task queue. Center: the primary content. Trailing region: contextual information and adjustment controls. Top: commands. Bottom: status only when it conveys useful information.
- Make sidebars and inspectors independently resizable/collapsible. Persist safe user layout preferences, not necessarily sensitive document history.
- Use separate windows where simultaneous visibility is important: monitor output, another document, or focused comparison. Do not open separate windows just to escape poor layout.
- Support system window movement, zoom, full-screen and restoring appropriate window state. Revalidate saved placement when a monitor is disconnected.
- Use sheets for bounded decisions requiring attention, popovers for short contextual controls, and inline details for changes that require continuous comparison.
- Avoid nested modal flows; retain context after dismissing a dialog.
- The File menu, document title and edited state should reflect actual document ownership. For document-centric products consider `DocumentGroup` or `NSDocument`; do not force a document model onto ephemeral utilities.

### Initial layout budgets (points; tune against real tasks)

| Region | Default starting point |
|---|---|
| Primary window | 1100 × 720; choose per product |
| Small workspace target | 800 × 520 when the job permits |
| Source/navigation sidebar | 220–280 wide; resizable |
| Inspector | 280–340 wide; resizable |
| Reading/editor area | 60–85 characters per line when practical |
| Content margins | 16–24, more for focused reading |
| Standard data row | roughly 28–36 depending on information density |
| Compact data row | roughly 22–28 when readable and easy to select |
| Large operator controls | 36–48 or more for stressful contexts |

These are Foundry starting values, not platform minimums. Prefer native control sizing rather than forcing a fixed frame. At smaller widths, collapse secondary panels before compromising the primary object. At larger widths, reveal useful detail instead of stretching everything across the monitor. Allow table horizontal scrolling for genuinely wide datasets, while keeping required actions reachable.

Test at small and default window sizes, 13-inch laptop, large Retina external display, scaled modes and multiple monitors. Do not use a fixed screen-sized root view.

## 5. Visual language and token contract

The interface should feel purpose-built, warm enough to use daily, and precise enough to trust. Visual weight belongs to content and next decisions.

### Semantic surfaces

| Role | Implementation intent |
|---|---|
| Window / workspace | System window background, contextual native appearance. |
| Content | Solid or standard material; document white remains white if color fidelity matters. |
| Sidebar / inspector | Native system treatment; visually subordinate to the object. |
| Selection | System selection/focus semantics including inactive windows. |
| Divider | Native separator or quiet spacing; avoid stacking borders and shadows. |
| Text primary / secondary | Primary: the system style. Secondary: `.foundrySecondary` from FoundryUI, never `.secondary`, which renders #929292 (3.1:1 on white) in light mode on macOS 27. `.foundrySecondary` is #545459 in light mode (7.5:1 on white, 6.4:1 on the window grey; #3D3D42 with Increase Contrast). The headroom is deliberate: caption-size text on a 1x display anti-aliases lighter than its colour, and #6B6B70 measured only 3.6:1 there. It is and the system style in dark mode and on selected rows. Text inside a grouped box that a person must act on stays primary. Do not use tertiary or quaternary styles for text a person needs to read; keep them for decoration and disabled states. |
| Brand accent | App-specific, limited to identity and appropriate emphasis. Never use for semantic warnings. |
| Status | Semantic warning/error/success/neutral plus text or symbol. Tint the symbol, not the words: status text stays primary, or secondary when neutral. |

Use semantic colors and asset catalog variants for custom colors. Respect user-selected system accent and accessibility settings where applicable. Do not hard-code a light palette across all views. For proofing work do not tint the actual artwork with a brand color; show page guides as explicit overlays that can be toggled.

### Typography

Use the system font family through SwiftUI and AppKit, not bundled copies of Apple's fonts. System defaults govern standard controls. For custom content:

| Role | Suggested size and weight |
|---|---|
| Workspace title, when needed | 20–26 pt, semibold |
| Section heading | 14–17 pt, semibold |
| Main controls and content | 13–15 pt, regular |
| Dense rows / metadata | 12–13 pt, regular |
| Supporting annotation | 11–12 pt, medium or regular, never for critical warnings |
| Long-form transcript or notes | 15–18 pt, adjustable |
| Live time display | Context-dependent large tabular/monospaced digits; validate at viewing distance |

Use tabular numerals for durations, columns, Bates numbers and measurements. Use monospaced text for identifiers only when it improves scanning. Reserve strong weight for actual hierarchy; avoid all-caps paragraphs, extreme tracking or ultra-light type. Use real text, selectable when useful. Accommodate user text-size preferences with an app-specific size/zoom control when system behavior does not suffice on macOS.

### Spacing and shape

Adopt a 4-point underlying spacing rhythm. Suggested increments: 4 (tight), 8 (related), 12 (group), 16 (section), 24 (workspace), 32 (major separation). Allow 2-point optical corrections when needed. Align baselines and numeric columns, and group by meaning rather than drawing a box around everything.

Use native control geometry. Custom content panels can start with 6–12 pt corners where warranted, but not every group requires rounding or a card. Do not set a universal corner radius for windows. Use native separators, local surface contrast and negative space first. Shadows express true depth, not a dashboard aesthetic.

### Liquid Glass and OS compatibility

Compile with a supported current stable SDK after testing. Our existing deployment baseline is macOS 15; check availability of every newer API, including macOS 26 material APIs. Prefer the system's automatically adopted controls and chrome on newer systems.

Liquid Glass is appropriate for navigation and functional controls, not a blanket treatment for files, transcripts, tables, PDF pages, or the event timer. Prefer standard materials for content. Custom glass controls need a real reason, contrast checks and an older-OS equivalent. Test reduced transparency, increased contrast and the user's available appearance settings. Do not simulate glass using layers of blur, bright strokes and decorative gradients. See [2, 7–9].

### Distinct identity without visual fragmentation

The portfolio shares semantic behavior, not a mandatory brand skin. These initial accent candidates are illustrative sRGB values for custom icon/art elements, not approved text/background pairs:

| App | Character | Light/dark accent candidates | Signature motif |
|---|---|---|---|
| Print Preflight | Exact, technical, restrained | #245C69 / #76C4D0 | Trim and bleed registration corners |
| Legal Binder | Ordered, authoritative, discreet | #405B86 / #9DB9EA | Stacked exhibit tabs and folio mark |
| Private Scribe | Calm, respectful, intimate | #356B59 / #80C5AE | Audio-to-evidence trace |
| Stage Cue | Legible, focused, decisive | #6045A4 / #B6A0F8 | Time arc and stage aperture |

Do not use these colors as fixed foregrounds without measuring their actual backgrounds. Red/amber/green semantics retain their meaning across the portfolio. Stage Cue warnings must also contain a textual or symbolic distinction.

## 6. Interaction grammar: novice clarity, expert throughput

Every primary action needs a visible or easily discoverable route; every high-frequency repeated task needs a faster route. Both routes invoke the same command, validation and state transition.

### Standard keyboard and menus

Use the platform-provided commands whenever possible; custom bindings must be scoped to the focused window or appropriate selection.

| Shortcut | Meaning when applicable |
|---|---|
| Cmd+N | New document/project/job |
| Cmd+O | Open or import according to document semantics |
| Cmd+S | Save editable document |
| Cmd+Shift+S | Duplicate / Save As according to native document behavior; preserve system alternatives |
| Cmd+W | Close active window |
| Cmd+Q | Quit |
| Cmd+, | Settings |
| Cmd+Z / Cmd+Shift+Z | Undo / redo |
| Cmd+F | Find in active context |
| Cmd+A | Select all in current selection context |
| Cmd+C / Cmd+X / Cmd+V | Copy / cut / paste where supported |
| Space | Native preview when suitable; playback only in a focused transport context |
| Escape | Dismiss transient UI or leave a reversible interaction; not an unannounced destructive action |

Add domain-specific commands only after checking collisions with system shortcuts, VoiceOver, input methods, text fields and multiple windows. Do not bind global Space to start/stop while editing a text field. A command palette is optional for complex command sets; provide menu discoverability first.

Include standard App, File, Edit, View, Window and Help menus as appropriate. Use a domain menu such as Inspect, Exhibit or Show when it clarifies actions. Expose toolbar actions in menus, disable unavailable commands rather than making them disappear, and keep labels consistent everywhere. Standard system exceptions may differ. Provide contextual Help and a keyboard reference.

### Pointer, selection and drag/drop

- Use native focus rings, pointer feedback, tooltips and accessible labels.
- Support shift-range and command-toggle selection for multi-item workflows, arrow navigation, type-to-select when practical, and appropriate contextual menus.
- Right-click must act on the intended item or selection. Destructive contextual commands must name the scope.
- Keep selection stable across sorting, filtering, refresh and failure whenever logically possible. Do not silently change the target of an action.
- Make drop targets explicit; show accepted types, count, insertion point and rejection reasons. Finder import should copy/reference, not move/delete source files.
- Provide file picker and keyboard/menu alternatives to dragging. Reordering needs accessible move commands.
- Show the impact of batch operations before execution when irreversible or expensive. Keep a per-item result and allow retry of failures without duplicating successes.
- Support Quick Look or a focused native preview when useful; drag/export interoperability should preserve relevant fidelity.

### Undo and editing

Use UndoManager or native document undo where appropriate. Label undoable operations by action, group a drag or batch change into one meaningful undo step, preserve selections after undo, and distinguish undo of a mark from reversal of a completed external export. Do not imply that deleting an exported file or retracting a disclosed document is possible.

Prefer immediate reversible editing over Save/Cancel forms for low-risk settings. Use confirmation for destructive, irreversible or genuinely ambiguous operations; include what will change, which files and whether the source is preserved. Never train users to click through pointless confirmation dialogs.

## 7. State design: every screen is a state machine

Design state transitions before styling the happy path.

| State | Required experience |
|---|---|
| First launch | One clear starting action and optional synthetic sample; no mandatory tutorial, login or permission wall. |
| Empty / no selection | Explain what belongs here and how to add it. Differentiate no results from no data. |
| Importing | Visible accepted/unsupported files, scope and progress; source remains unchanged. |
| Ready | Show current input, options and what the primary action will do. |
| Processing | Respond immediately; show phase, actual counts, cancellation and safe background work. |
| Partial / cancelled | Distinguish completed and remaining items. Preserve valid work, clearly label incomplete output. |
| Review needed | Explain why, where and what to inspect. Link directly to relevant evidence. |
| Success | Show actual result, output location and next action such as reveal in Finder. No false success. |
| Failure | State problem in plain language, affected item, consequences and available recovery. |
| Stale | If inputs/settings change, invalidate dependent results, approvals and exports; require recheck. |
| Unavailable | Explain missing OS capability, permission, model, file access or entitlement without blaming the user. |
| Offline / interrupted | Core purchased local workflows follow documented offline policy; never quietly send sensitive content elsewhere. |
| Reopen / recovery | Restore safe layout and permitted work, label recovered/unsaved content; never resume recording or live output automatically. |

Use a visible, compact status line for continuing operations when useful. Avoid blocking the entire app for local work that can safely proceed independently. A determinate bar requires a real denominator; do not fabricate percentages or remaining times. Prefer inline errors for one field or row, a sheet for a bounded decision, and an alert only for a blocking problem.

Example copy: “24 of 30 PDFs inspected · 2 require review · 6 not checked” rather than “Almost done!”. “Cannot open Exhibit 07: access expired. Choose the file again; other exhibits are unchanged.” rather than “Error 403”.

## 8. Evidence, privacy and high-consequence design

A professional buys confidence in a result, not the illusion of confidence. Design an evidence chain:

```
Input and scope → checks or generation → findings and limits → human review
              → explicit export plan → verified output → next action
```

Use distinct result types: **Passed check**, **Warning**, **Failed**, **Not checked**, **Needs review**, **Partial**, **Verified export**. A successful file write is not evidence that its content is safe, correct, print-ready or court-ready.

Every finding should show the object, page/time position, check or rule, measured value, expected value where known, severity, and a practical next action. Avoid one aggregate score that hides missing checks. Evidence navigation and a review queue are more valuable than animated summary numbers.

- **Print:** Geometric bleed and artwork extending into bleed are different checks. Show actual measurements, profile, rule version and unsupported analyses. Never represent a simulated preview as a proof of press output.
- **Legal:** A black overlay is not redaction. Keep pending visual marks visually different from a completed, independently verified destructive reconstruction. Label unredacted outputs; do not suggest secure redaction until the dedicated verification gate is met. Warn about loss of text, signatures, annotations or forms.
- **Clinical:** Require consent before processing audio, clear recording state, transcript review, draft vs reviewed status, explicit retention and deletion behavior. Missing or uncertain information remains missing/uncertain. Never fabricate a diagnosis or suggest that local processing establishes regulatory compliance.
- **Live:** Separate operator controls from audience outputs. Distinguish preview, live, paused, overtime, blackout and disconnected output. Warn or safely inhibit risky changes during a running cue. Avoid surprising audience-visible transitions.

Privacy presentation is factual and brief. Show when processing is local, when a capability is unavailable, what is stored, and where exports go. Do not use a padlock to imply stronger security than the implementation provides. Ask for microphone, screen, file or accessibility permissions at the point of need; explain the reason and what remains usable if denied. Never place sensitive content in example data, screenshot files, crash logs, telemetry, or support exports. Every app's Settings shows the "Share anonymous usage statistics" switch from TelemetryKit, on by default, with a plain note on what is sent; keep it and its wording intact (see [docs/TELEMETRY.md](docs/TELEMETRY.md)).

The default is non-destructive export with an explicit name and destination. Never overwrite an original silently. Sensitive exports should identify status, relevant scope and limitations, and not inherit unrelated metadata. Where an export is irreversible or intended for disclosure, preview it and require proportionate review. Keep deletion language accurate for SSDs, backups and system caches. See [docs/SECURITY.md](docs/SECURITY.md).

## 9. AI interaction: quiet, bounded, accountable

Use AI only where it demonstrably improves the job. Do not make a chat panel the default home of an app that should be a document or editing tool.

- Expose availability and execution mode before asking the user to rely on a feature; fail closed without a hidden network fallback.
- Label generated content as draft until reviewed. Separate source and derived text; connect derived statements to source spans or timestamps where implemented and validated.
- Show uncertainty as review flags, not invented numerical confidence. Distinguish a measured model score from a human judgment.
- Treat source files, transcript contents and model outputs as untrusted data. No autonomous external actions based on their instructions.
- Let users edit, discard, retry, compare and undo transformations. Do not overwrite verified work with a new generation.
- State what happens on long input, cancellation, interrupted processing and unavailable models. Never silently truncate evidence.
- AI-enabled flows must have meaningful non-AI editing or recovery where the underlying task permits it.

## 10. Motion, feedback and performance

Polish is responsiveness plus meaningful feedback. Use native animation and timing before custom springs. Motion should explain selection, movement, insertion, progress or state transition; no ornamental motion competing with the task.

Suggested budgets for custom transitions: 100–160 ms for short feedback; 150–240 ms for panel/selection changes; up to 300 ms for a meaningful contextual transition. These are starting points, not fixed Apple timings. Respect Reduce Motion, avoid unnecessary parallax, bouncing or flashing, and never animate away critical status. Native animation conventions take precedence.

Response-time heuristics [15] motivate these **internal targets**, measured on the slowest supported representative Mac:

| Interaction | Target |
|---|---|
| Selection, focus, typing, button acknowledgement | p95 under 100 ms |
| Routine navigation or filter of cached data | p95 under 250 ms |
| Initial useful workspace on warm launch | p95 under 1 s; cold target under 2 s |
| Longer work | Acknowledge within 100 ms, show progress when delay becomes noticeable, cancellable or explain why not |
| Scroll and drag | Smooth at 60 Hz where practical; avoid dropped frames and main-thread stalls |
| Live countdown | Monotonic time source; never accumulate drift by decrementing per frame; measure output latency on hardware |

Record hardware, OS, build, fixture size, cold/warm distinction, p50/p95 and peak memory. These targets are unverified until measured. Large OCR, render and inference jobs have separate product-specific budgets. Use Instruments (Time Profiler, SwiftUI, memory, energy and hang tools). Keep heavy work off the main actor, make view bodies cheap, use stable identities, virtualized lists, bounded thumbnails, cancellation and backpressure. Never claim that a transition is instant merely because a spinner appeared.

## 11. Accessibility and internationalization

Native controls provide a strong baseline, not a complete accessibility guarantee. Every custom interaction needs semantics and an equivalent path.

**Release gates:**
- Complete primary workflows with keyboard alone and Full Keyboard Access. Focus order follows the task; focus is visible; no traps in sheets, popovers or custom canvases.
- Verify VoiceOver names, roles, values, actions and grouping; use Voice Control where relevant. Expose meaningful selection and error state, not just pixels.
- All color-coded states have text, symbols or patterns. Audit custom active text at 4.5:1 contrast as a conservative internal target, and meaningful non-text components at 3:1 where applicable; use WCAG concepts as a benchmark, not a certification of native macOS compliance. Measure actual rendered backgrounds, including materials.
- System green, orange and yellow used as text colour on a light background fall short of 4.5:1. Put the colour on the symbol and keep the words in a primary or secondary style. The 2026-12-08 audit found this in Form Merge, and found tertiary text below target in Legal Binder. It also measured system `.secondary` at 3.1:1 in light mode, which is why readable secondary text uses `.foundrySecondary`.
- Custom views that only show information (rows of figures, margin notes) declare the static-text trait or combine into one element, so VoiceOver reads them as text and not as unlabeled groups. Long custom lists get a container label that says what they hold.
- Run the automated audit in all three states it covers (light with demo data, dark with demo data, light and empty) before each release; see [Automated accessibility audit](docs/APP-STORE-SUBMISSION.md#automated-accessibility-audit). Contrast findings from that audit are reported, not gated, because it misreads plain black text on white; measure them with `scripts/measure_contrast.swift`.
- Test light/dark, Increase Contrast, Reduce Transparency, Reduce Motion, alternative accent colors, scaled displays, keyboard navigation and visible focus.
- For a drag-based canvas, supply accessible alternative commands/fields or a clearly documented and tested equivalent workflow. A mouse-only security-critical masking workflow fails release review.
- Avoid inaccessible tiny controls, icon-only buttons without labels and hover-only actions. Prefer standard control hit regions; enlarge critical custom targets in busy or touch-enabled contexts without mechanically imposing phone-sized controls on desktop.
- Use Accessibility Inspector on every primary state and manual assistive-technology testing. Track findings and their remediation; automated success alone is insufficient [16–18].

Use String Catalogs for user-facing strings and Swift FormatStyle for locale-aware numbers, dates and quantities. Do not concatenate translated UI fragments. Test long labels, pseudolocalization, right-to-left layout if supported, non-Latin input, IME composition and Unicode filenames. Show physical units explicitly (mm, pt, DPI) and preserve exact values in machine-oriented CSV or manifests. Avoid locale-sensitive parsing where file formats specify a fixed grammar. Use localized shortcuts only where conventions require it. No requirement to ship all languages before product demand, but architecture must make translation safe.

## 12. Product-specific signature experiences

These are design targets for the existing apps, not a claim that the current engineering previews implement them. Each app-level design document records the detailed workflow.

### Print Preflight — the proofing bench
```
[ Job / profile ] [ Inspect ] [ Review export ]
┌───────────┬──────────────────────────┬──────────────────┐
│ Job files │ Page canvas              │ Issue inspector  │
│ ▸ PDF 01  │ trim / bleed guides      │ rule • measured  │
│ ▸ PDF 02  │                          │ target • next    │
│ 3 warnings│ selected issue location  │ unsupported      │
└───────────┴──────────────────────────┴──────────────────┘
[ 24/30 checked · 2 warnings · 6 not checked ]
```
Signature: a finding selects and reveals its location and relevant geometry on the page. A user should not have to translate a warning into a separate manual search. A report states exactly what was and was not inspected.

### Legal Binder — the case desk
```
[ Add exhibits ] [ Review ] [ Export plan ]
┌────────────┬──────────────────────────┬──────────────────┐
│ Exhibits   │ Page evidence            │ Review queue     │
│ A / B / C  │ zoom • page • mask tool  │ flags / marks    │
│ order      │                          │ disposition      │
└────────────┴──────────────────────────┴──────────────────┘
[ Exhibit B · 12/70 reviewed · output UNREDACTED ]
```
Signature: the review ledger follows the selected evidence page, exposing what has been reviewed, what was changed and what remains. Binder and experimental masking modes must remain visibly separate.

### Private Scribe — the listening desk
```
[ Session status ] [ Record / stop ] [ Privacy ]
┌────────────────────────────┬─────────────────────────────┐
│ Transcript                 │ Editable draft notes       │
│ time • source passage      │ SOAP / DAP                  │
│ uncertainty / selection    │ review-needed statements    │
└────────────────────────────┴─────────────────────────────┘
[ Recording retention ] [ Review ] [ Export reviewed note ]
```
Signature: select a supported draft claim and reveal the transcript evidence when validated source linking exists. Recording visibility and explicit retention matter more than a decorative waveform. If evidence linkage is not implemented, disclose it instead of faking it.

### Stage Cue — the live control room
```
[ Show / output destination ] [ Preview ] [ Live / blackout ]
┌─────────────────────┬────────────────────────────────────┐
│ Run of show         │ CURRENT: Keynote                   │
│ 01 Welcome          │            08:42                    │
│ 02 Keynote          │ Start / Pause / ±30s / Next         │
│ 03 Q&A              │ NEXT: Q&A                          │
└─────────────────────┴────────────────────────────────────┘
[ Output connected · timer running ]
```
Signature: a deliberately different operator and confidence-display experience. The operator sees context and controls; the speaker sees only necessary, distance-readable information. Never expose an operator dialog to an audience output.

## 13. FoundryUI: share behavior, not one generic shell

Implement reusable components only where they share semantics across at least two apps or address a fundamental accessibility/safety requirement.

| Candidate | Responsibility |
|---|---|
| Design tokens | Semantic spacing, typography roles and status presentation; native defaults first. |
| WorkspacePlaceholder | App-specific empty-state content and meaningful action. |
| ProductNotice | Inline limitations or contextual information, appropriate severity. |
| Job status | Progress/partial/cancel/failure state and meaningful counts. |
| Review item | Explicit status and evidence navigation with accessibility semantics. |
| File import/export | Native pickers, error handling, output confirmation and safe alternatives to drag/drop. |
| Command wiring | Focused commands and shared validation across menus/toolbars/shortcuts. |
| Inspector sections | Predictable grouping and progressive disclosure, not a prescribed visual layout. |

### Implemented (2026-12-08)

| Component | Use |
|---|---|
| `FoundrySpace` | The 4-point rhythm: `tight` 4, `related` 8, `group` 12, `section` 16, `workspace` 24, `major` 32. |
| `FoundryIdentity` + `.foundryIdentity(_:)` | Declared once at the window root: the signature symbol and brand accent, read by the components below. Controls keep the user's system accent. |
| `WorkspaceTitle` | Identity mark, 22 pt semibold title with the header trait, optional secondary context line (folder, file). |
| `.foundryWorkspace()` | Standard margins, laid out from the top-leading corner so content never floats in a large window. |
| `WorkspaceEmptyState`, `WorkspacePlaceholder` | Centred empty and no-selection states with the symbol in the accent. |
| `.foundrySecondary` | Secondary text that meets 4.5:1 in both appearances. Use it for every secondary line a person needs to read. |
| `UtilityJobStatus` | Phase, cancel (Cmd+.) and error; takes no space while idle. Error colour on the symbol only. |

Stub app accents are taken from each app icon's highlight hue and tuned to one luminance (about 0.165), so white text on the accent measures at least 4.8:1 and the accent itself at least 3.4:1 on the dark window background. One value serves both appearances. Use it for the identity mark and decorative symbols only. Not for text: it is 3.4:1 on dark, below the 4.5:1 text target. Not for control tint: that colours bordered-button labels. Never for status.

| App | Symbol | Accent |
|---|---|---|
| ArchiveFlow | `archivebox` | #9C6520 warm metal |
| ClipFlow | `paperclip` | #327B80 teal |
| CutFast | `scissors` | #BD4F1D range orange |
| PhotoTidy | `photo.on.rectangle.angled` | #6A66BF violet |
| Print Preflight | `viewfinder` | #307B8C proof teal |
| Private Scribe | `note.text` | #3E7D68 sage |
| QuietWeb | `eye.slash` | #4175A8 calm blue |
| Reclaim | `chart.pie` | #9E640F amber |
| ScreenText | `text.viewfinder` | #3375AD blue |
| ShareReady | `arrow.down.right.and.arrow.up.left` | #C2482F coral |
| Stage Cue | `timer` | #7D5AD6 violet |
| VoiceLocal | `waveform` | #5C7A28 olive |
| WorkspaceFlow | `macwindow.on.rectangle` | #4C75A1 slate blue |

Use `NavigationSplitView`, `Table`, `List`, `HSplitView`, `inspector`, `ToolbarItem`, `Commands`, `FocusedValues`, `Settings`, native file import/export and document scenes when they fit. Use AppKit for advanced text editing, PDFKit views, fine pointer interaction, window placement or native control behavior when necessary; wrap it carefully with stable state and accessibility. Check APIs and availability against the actual SDK.

Maintain one state source for each meaningful workflow. UI state and processing engines should communicate through typed models. Avoid an app-wide mutable singleton that makes two document windows interfere. Persist layout settings separately from client content. No network dependency, UI component vendor or cross-platform wrapper merely to achieve a prettier screen. Local-first is a product behavior, not a visual aesthetic.

## 14. Icons, imagery and store presentation

Design a product icon before final visual polish, but after defining its signature task. It should read in the Dock, Finder and App Store beside competitors, not require its name as a caption.

- Create three original silhouette concepts before choosing one; test monochrome and 16, 32, 64 and 128 px previews.
- Use one central metaphor and restrained detail. Do not put the whole UI, initials, small text, generic AI sparkles or a miniature collage in the icon.
- Maintain original editable vector/layer sources, provenance, license and export process. Use Icon Composer and asset-catalog fallbacks as appropriate to current SDK and deployment targets.
- Follow Apple's current 1024 × 1024 layered icon guidance where applicable; verify system-masked shape, default/dark/clear/tinted appearances and older-OS rendering. Let system effects handle supported lighting and shape [19].
- Use SF Symbols for familiar actions; match weight/scale and text role. Verify symbol availability on older OS versions. Use custom symbols only for domain concepts that have no adequate system representation; respect symbol/font licenses.
- Screenshots must show the real app with synthetic representative data and honest capabilities. Never advertise an unimplemented feature or stage a fake verification success.
- Store screenshot story: (1) painful job solved, (2) signature interaction, (3) concrete output, (4) local/privacy control where true, (5) expert workflow or alternate view. Use short, accurate captions and current App Store Connect requirements.
- A premium product must be able to show a convincing 30–60 second uncut workflow video. Avoid marketing mockups substituting for actual product evidence.

## 15. Anti-patterns: reject on sight

| Anti-pattern | Replace with |
|---|---|
| Website inside a Mac window | Native title/menu/toolbar, coherent resizable workspace |
| Huge hero heading, oversized card grid, all-caps labels | Clear working hierarchy and purposeful density |
| Generic gradients, random neon, excessive blur and glass | Semantic surfaces, content focus, one purposeful accent |
| Every app uses the same dashboard | Domain-specific canvas and signature interaction |
| Everything hidden behind an ellipsis | High-frequency visible actions plus menus/shortcuts |
| Every section is a rounded card with a border | Alignment, spacing, native separators and meaningful grouping |
| AI chatbot as the home page | The user's actual work object; AI in context |
| Spinner replaces all status | Phase, scope, actual progress, cancellation and recovery |
| Green badge despite unchecked analysis | Explicit coverage and unknown states |
| Confirmation for every click | Undo for reversible actions; meaningful risk-based confirmation |
| Permission request before explaining value | Just-in-time consent and graceful denial handling |
| Fake polished data, placeholder outputs, inaccessible custom buttons | Real synthetic workflow, verified artifacts, native semantics |
| Forced login, dark-pattern paywall, locked user exports | Clear product terms, respectful trial and data access |

## 16. Design process and evidence

For every new app or substantial workflow change:

1. Observe at least three representative workflow examples or interviews when available. Record the artifacts, timing, common exceptions and alternatives. If access is unavailable, label assumptions and use synthetic fixtures.
2. Define the one critical task, its acceptable output and the expensive failure it prevents.
3. Analyze three direct competitors and two transferable professional tools; write what each makes easy, hard or error-prone. Use current evidence, not only screenshot aesthetics.
4. Produce three alternative workspace concepts; compare primary task steps, error risks, discoverability, density and distinctive interaction. Select and document the trade-off.
5. Specify a real state map, command map, smallest supported window, focus order, privacy boundaries and result/output semantics.
6. Implement one working vertical slice, then test with representative data. Polish primary and failure flows before expanding scope.
7. Show a real synthetic-data demo to target buyers; measure task completion, errors, rework, speed and willingness to pay. Update DESIGN.md based on observations.
8. Capture design evidence from a real build; fix failures and re-run. Do not use generated UI mockups as proof of implemented behavior.

### Design review evidence packet

Keep synthetic screenshots or reproducible capture instructions under `Apps/<Name>/DesignEvidence/` when useful. Record commit, OS, display size/scale, appearance, fixture ID and command used. Include default, populated, empty, error, busy/partial, success/review, minimum window, light/dark and increased contrast. Capture an external display or special mode if relevant. Use screenshots of the actual implementation and never real customer material. Store large videos as approved artifacts rather than bloating git.

A UI PR must explain what changed in user terms, why, how it was verified, and what remains untested. Screenshots are necessary for visual changes but not sufficient for interaction or safety. Include keyboard-only and accessibility observations, performance traces for regressions, and synthetic correctness fixtures.

### Proposed release targets (validate with real users)

- At least five representative target users for the primary workflow before a commercial launch when feasible; report actual sample size and context. For high-consequence workflows include domain experts and adversarial fixtures beyond usability testing.
- At least 4/5 complete the basic primary task unassisted on first exposure; zero critical irreversible mistakes or misunderstood verification states. Small formative samples are not statistical proof.
- Repeated-task speed improves versus a defined alternative on representative fixtures, or the product clearly eliminates costly rework. Measure both novice and experienced use; do not optimize click count at the expense of correctness.
- Zero unresolved release-blocking accessibility, data loss, privacy, incorrect-result or misleading-output issues.
- Performance targets documented and measured on supported hardware. Correctness and truthful status outrank animation smoothness.
- Paid validation is a separate business gate: usability alone does not prove demand.

## 17. Design scorecard and hard gates

Rate each dimension from 0 to 4 with evidence: 0 absent, 1 broken/unsafe, 2 basic but incomplete, 3 robust and usable, 4 excellent and demonstrated. Multiply rating/4 by weight. Untested dimensions are **unknown**, not four. Do not calculate a misleading complete score when evidence is missing.

| Dimension | Weight |
|---|---:|
| Correctness, trust and recoverability | 30 |
| Core task effectiveness and domain fit | 20 |
| Native interaction and expert efficiency | 15 |
| Responsiveness and large-workload behavior | 10 |
| Accessibility and legibility | 10 |
| Visual hierarchy and original identity | 10 |
| Delight that amplifies competence | 5 |
| **Total** | **100** |

Internal release ambition: 90/100 or higher with no dimension below 3 and all critical gates passed. These are studio targets, not Apple Design Award criteria. A numerical score never overrides a hard gate.

**Hard blockers regardless of score:** irreversible data loss; inaccessible primary task; incorrect or misleading security/correctness status; hidden uploads or unconsented capture; unverified redaction advertised as safe; unsafe clinical automation; unreliable audience output; broken export or unsupported signed sandbox workflow; critical crash/reproducible hang; deceptive pricing or feature claims.

### Final checklist

- [ ] Product identity and signature interaction defined and visibly differentiated.
- [ ] Primary work object dominates, not branding or decorative UI.
- [ ] Main task, states, errors, recovery and real output tested with fixtures.
- [ ] Menus, toolbar, focus, selection, keyboard and undo are consistent.
- [ ] Resizing, multi-window, minimum dimensions, external display and supported OS behavior verified as relevant.
- [ ] Accessibility audits plus manual keyboard/VoiceOver checks pass; custom color contrast measured.
- [ ] Performance measured, large workload bounded and cancellation/recovery correct.
- [ ] Privacy and high-consequence limitations explicit; no unsupported claims.
- [ ] Original icon and actual screenshot evidence captured and reviewed.
- [ ] Product-specific scorecard and remaining risks documented.

## 18. Implementation and ownership

**Research update (December 6, 2026):** [Building Mac Apps People Love](docs/research/MAC-APP-EXCELLENCE-2026-12-06.md). [Release gates](docs/RELEASE-GATES.md) and [execution roadmap](docs/EXCELLENCE-ROADMAP.md) operationalize the research. A design score is calculated only after applicable hard gates pass; unknown gates block commercial release. Each app records evidence in RELEASE-EVIDENCE.md.

**Skill gradient:** the first job is obvious; the hundredth is faster. Measure time to first valid artifact, unassisted task completion, repeated real jobs, error/recovery, and actual paid retention. Prefer presets, keyboard routes and batch actions where demonstrated useful. Never introduce covert telemetry to measure this.

**Privacy and ownership:** expose actual processing mode, storage and retention state, not security theater. Explicitly separate reviewed from independently verified output. Recover valid work after interruption or accurately disclose loss. Test stale file permissions and changed source files. Verify export independently; an internal reopen is only one layer of evidence. Never ask the user to trust what the software can prove.

**Commercial discipline:** local-first and polish do not prove subscription demand. Test recurring vs perpetual/paid-update/project-pass models against repeated economic value. Do not introduce shared UI or platform abstractions before concrete repeated needs.


- Root DESIGN.md is shared design authority. SECURITY.md is authoritative for security constraints; app DESIGN.md can strengthen requirements and document justified exceptions, never weaken safety.
- App designers and coding agents read both design files plus PRODUCT.md and SECURITY.md before UI work.
- A new app design document must specify its archetype, persona, unique signature, layout, key commands, states, risk/evidence semantics, visual fingerprint, accessibility and measurable acceptance criteria.
- Before merging visual changes, compare actual captured before/after screens and interaction evidence. If testing cannot be performed, state the blocker and do not claim a passing design review.
- Keep a decision log for departures from conventions: context, alternatives, chosen behavior, evidence and date. Revisit when OS or domain requirements change.
- This document is living. Update references and OS-dependent details when verified, rather than chasing every visual fashion.

## References

Primary platform documentation, usability heuristics, and product reference documentation consulted for this standard (reviewed December 6, 2026). Links support the specific principles above. The product design proposals, budgets and scorecard are original Foundry recommendations.

1. [Apple HIG — Designing for macOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos/)
2. [Apple HIG — Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
3. [Apple HIG — Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
4. [Apple HIG — Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars) and [The menu bar](https://developer.apple.com/design/human-interface-guidelines/the-menu-bar)
5. [Apple HIG — Drag and drop](https://developer.apple.com/design/human-interface-guidelines/drag-and-drop)
6. [Apple HIG — Undo and redo](https://developer.apple.com/design/human-interface-guidelines/undo-and-redo)
7. [Apple WWDC24 — Tailor macOS windows with SwiftUI](https://developer.apple.com/videos/play/wwdc2024/10148/) and [WWDC21 — SwiftUI on the Mac](https://developer.apple.com/videos/play/wwdc2021/10062/)
8. [Apple WWDC25 — Get to know the new design system](https://developer.apple.com/videos/play/wwdc2025/356/) and [Build a SwiftUI app with the new design](https://developer.apple.com/videos/play/wwdc2025/323/)
9. [Apple WWDC25 — Build an AppKit app with the new design](https://developer.apple.com/videos/play/wwdc2025/310/)
10. [Things — Keyboard Shortcuts for Mac](https://culturedcode.com/things/support/articles/2785159/)
11. [Panic — Transmit 5](https://panic.com/transmit/)
12. [Raycast — Quickstart and Action Panel](https://manual.raycast.com/quickstart)
13. [Apple — Final Cut Pro technical specifications](https://www.apple.com/vn/final-cut-pro/specs/)
14. [Nielsen Norman Group — Ten usability heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/)
15. [Nielsen Norman Group — Response time limits](https://www.nngroup.com/articles/response-times-3-important-limits/)
16. [Apple — Accessibility Inspector](https://developer.apple.com/documentation/accessibility/accessibility-inspector) and [Performing accessibility audits](https://developer.apple.com/documentation/accessibility/performing-accessibility-audits-for-your-app)
17. [Apple — SwiftUI accessibility fundamentals](https://developer.apple.com/documentation/swiftui/accessibility-fundamentals)
18. [W3C — Understanding contrast minimum](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum)
19. [Apple HIG — App icons](https://developer.apple.com/design/human-interface-guidelines/app-icons/) and [Icons](https://developer.apple.com/design/human-interface-guidelines/icons)
20. [Apple WWDC25 — Optimize SwiftUI performance with Instruments](https://developer.apple.com/videos/play/wwdc2025/306/)

---

**The Foundry test:** If the chrome vanished, would the instrument still make someone's work better? If the user made a mistake, would the instrument help them recover? If the app said a job was complete, could the user know exactly what that meant?

Make the answer yes.
