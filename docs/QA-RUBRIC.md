# Mac Foundry — Master QA and Release Rubric

Applies to every commercial app, including the ten lifetime utilities and four professional products. Reference is a noncommercial smoke target. This operational checklist extends (does not replace) [RELEASE-GATES.md](RELEASE-GATES.md), [DESIGN.md](../DESIGN.md) and [SECURITY.md](SECURITY.md). The canonical machine-readable checklist is [qa/rubric.json](../qa/rubric.json). Record the candidate's exact source commit and SHA-256 of the actual release artifact, app/version/build, hardware/OS, reviewer, date, fixture, command, expected and observed result, evidence location and limitations. Evidence for an earlier candidate is historical; do not carry it forward blindly.

## Decision rule

1. Every applicable G01–G15 and Q01–Q08 must pass, plus the three app-specific acceptance cases. An unknown, failed, unreviewed or stale item blocks release. Only G12 can be marked N/A in this schema, and only for a genuinely first production release with evidence and rationale; other legitimate non-applicability requires an explicit reviewed rubric revision, not an improvised bypass. A failed mandatory gate cannot be traded for a high visual score.
2. Zero unresolved critical or high release defects. Critical: data loss, unauthorized disclosure/recording, dangerous false assurance, unusable primary task or compromised distribution. High: significant workflow failure, corrupt output, major accessibility/translation blocker, privacy/security violation, or widespread crash/regression. Medium/low need documented impact, owner and remediation/acceptance.
3. Only after all gates and product cases pass, score the seven existing release-gate dimensions. Lifetime portfolio target ≥95/100; other commercial products ≥90/100 (existing standard); every dimension ≥3/4. This retains the original weighting. The score is an internal quality target, not evidence of commercial demand.
4. Independent reviewer signs the QA decision and references evidence. A structurally complete evidence file is not authentication of the claims. Human release approval, signing with production credentials, payment and publication are separate authorizations.

## Mandatory gates

| ID | Gate | Checklist and evidence | Method |
|---|---|---|---|
| G01 | Source safety | Hash originals before/after; reject overwrite, links and unintended scope; verify undo or separate derivative. | unit/integration + manual |
| G02 | Truthful states | Inspect empty, loading, success, partial, stale, cancelled, denied, failure; distinguish unchecked/verified; invalidate stale approvals. | native UI + review |
| G03 | Crash recovery | Force quit during import/processing/export; reopen; verify no corrupted source, false completion or unsafe temp recovery. | native runtime |
| G04 | Cancellation | Cancel at every meaningful phase and late publication boundary; verify bounded acknowledgement, no invalid output, explicit partial external changes. | integration + UI |
| G05 | Keyboard | Finish the primary task with keyboard only, visible focus, standard menus/shortcuts, no traps; test repeat expert path. | native UI + manual |
| G06 | Accessibility | Accessibility Inspector and VoiceOver/Full Keyboard Access; names, roles, values, logical focus, contrast, non-color cues, reduced motion/transparency. | native + manual |
| G07 | Window resilience | Minimum/default/max useful window sizes; light/dark; 13-inch and external/scaled displays; multi-window independence where applicable. | native screenshots + manual |
| G08 | File resilience | Missing, unreadable, malformed, locked, changed, large, Unicode files, symlinks, permission loss, disk full, unplugged volume; fail safely. | fixtures + signed runtime |
| G09 | Performance | Measure actual p50/p95 latency, peak memory, energy and cancellation on slowest supported Mac; record fixture, hardware and version. | benchmark + trace |
| G10 | Privacy truth | Inspect signed entitlements and privacy manifests; verify offline/network and filesystem scope, that network traffic is only the documented first-party telemetry (or a documented product need) and telemetry stops when the Settings switch is off, that the manifest matches the App Store label, permission timing, retention/deletion, no hidden model fallback or secret logs. | signed runtime + audit |
| G11 | Export verification | Independently reopen outputs, verify expected content/format, hashes or render/track properties and destination behavior; no false export success. | independent parser/app |
| G12 | Upgrade safety | Migrate real prior-version synthetic data/settings; preserve user artifacts and reversibility; first release N/A only with evidence. | migration fixtures |
| G13 | Supportability | Actionable error copy, recovery instructions, privacy-safe diagnostics, documentation and support paths; verify against current behavior. | manual + fixtures |
| G14 | Domain assurance | Review actual product-specific risk, adversarial corpus, unsupported features and claims; qualified domain review when high-consequence. | domain review |
| G15 | Distribution | Verify release configuration, signed/notarized or MAS candidate on clean Mac, permissions, licenses, SBOM and legal/privacy requirements. | signed runtime + audit |

## Additional mandatory product quality gates

| ID | Gate | Acceptance |
|---|---|---|
| Q01 | Primary job | Fresh user completes the intended job end-to-end from a realistic synthetic input to useful result without developer help; record time, outcome and defects. Compare at least one relevant alternative. |
| Q02 | Premium design | Review actual screenshots for hierarchy, spacing, typography, content density, native chrome, distinct identity, useful motion and every meaningful state; no fabricated screenshots. |
| Q03 | Icon and assets | Original editable master/provenance, three concepts reviewed, actual target asset catalog and system-rendered icon at representative 16–1024 px sizes; light/dark/tinted where applicable. |
| Q04 | Localization | Declared locale matrix, String Catalog and metadata completeness, no missing keys or inappropriate fallback; validate plurals, long labels, RTL/CJK, Unicode and representative native screenshots. Distinguish translated/reviewed/runtime-validated. |
| Q05 | Commerce and first run | Verify $9.99 utility purchase model or product-approved pricing, regional display, entitlements/restore/refunds/offline where relevant; no paywall on user files, no account wall, clear first-run/demo. |
| Q06 | Store and trust | Accurate name/ASO/subtitle/description and supported format claims; current metadata limits, original screenshots/demo from exact feature build, support/privacy/release notes; no prohibited claims. |
| Q07 | Native UI regression | Run native XCUITest smoke and app-specific primary workflow regression tests against the candidate or a documented equivalent build; record source and candidate differences. Compile-only is not a pass. |
| Q08 | Release review | Independent reviewer examines exact candidate, defect ledger, failed/retried tests and limitations; zero open critical/high release defects. Release approval remains a separate explicit human action. |

## Weighted quality rubric (0–4 per dimension)

| Dimension | Weight | 3 = competent / release-grade | 4 = exceptional, evidence-backed |
|---|---:|---|---|
| Correctness / recovery | 30 | Correct primary results and safe failure handling | Independent adversarial validation across supported scope; robust recovery and explicit coverage |
| Task effectiveness | 20 | Target user completes job unassisted | Demonstrably simpler/faster than relevant alternative; repeated task success, useful output |
| Expert efficiency | 15 | Keyboard/menu/selection paths and clear defaults | Repeat jobs measurably faster, low interaction cost, stable focus and batch recovery |
| Performance | 10 | Meets documented measured budgets | Smooth on slowest supported Mac with bounded memory and strong headroom; no unacknowledged stalls |
| Accessibility | 10 | Keyboard and VoiceOver primary flow; readable states | Full primary/edge workflow, alternative controls, contrast, localization and accessibility adaptations verified |
| Hierarchy / domain identity | 10 | Clear native hierarchy and consistent visuals | Distinct task-first instrument, careful typography/spacing, polished states and strong original identity |
| Delight | 5 | Pleasant, restrained, predictable feedback | Users report confidence and relief; purposeful microinteractions, discoverability, delight without distraction |

0 = absent/fundamentally unsafe; 1 = broken; 2 = incomplete/substandard; 3 = proven competent; 4 = exceptional with measured/reviewed evidence. Half-points permitted with written evidence. Unknown is not a score. Use score = sum(weight × rating / 4); no score displayed if any prerequisite gate, case or critical/high defect blocks it. Reevaluate whenever candidate changes. Do not award 4 based on agent preference or screenshots alone.

## Practical review matrix

- Fresh install / upgrade / offline / denied permissions / default and previously configured states; signed candidate on clean representative Mac.
- macOS 15 minimum plus latest supported stable version; Apple Silicon and Intel if advertised; record actual SDK, hardware, OS and distribution.
- Window min/default/max useful sizes; 13-inch Retina, external display, scaled modes, multiple windows as relevant. Light and dark, reduced motion/transparency, increase contrast, keyboard and VoiceOver.
- All declared locales: mechanical missing-key and metadata checks; representative in-context UI including long labels, CJK, RTL when supported, locale units and Unicode filenames. Unsupported recognition locales must fail clearly.
- Native performance budgets (internal targets, not OS guarantees): p95 acknowledgement ≤100 ms, warm useful launch ≤1 s/cold ≤2 s where feasible, routine cached navigation ≤250 ms, sustained scrolling close to display refresh rate; record app-specific engine time, memory, error rates and actual trace. A justified app-specific exception needs predeclared acceptance and independent review; do not move goalposts after measuring.
- File/engine fixtures: happy path, empty, boundary, corrupted, adversarial, changed while processing, large, permission loss, low disk, cancel before/during/after publication and force-quit. Synthetic only, no customer content. independently reopen outputs.
- Real user task: capture 30–60s uncut workflow demo with synthetic content, compare to at least one alternative, record support risks. Commercial traction (paid conversion, retention, reviews, refunds) is a separate post-launch evidence stream.

## Product acceptance cases

The following are minimum release cases, not claims that the features already exist. Where target scope is not implemented, record unknown/blocker or revise the approved product contract with explicit evidence. No silent deletion of hard cases.

### ArchiveFlow

- [ ] **AF01** Create stored/compressed ZIP from real fixture files; verify with independent unzip/CRC and byte hashes.
- [ ] **AF02** Inspect malformed, encrypted, nested, traversal, Unicode-collision, symlink and bomb archives; reject unsupported entries and expanded sizes.
- [ ] **AF03** Extract allowed files to new directory; verify paths, source hashes, existing destination, cancellation/partial outputs and space exhaustion.

### PhotoTidy

- [ ] **PT01** Exact duplicate corpus including near duplicates, same sizes with different bytes, hidden files and links; independent hashes and byte totals.
- [ ] **PT02** Labeled visual similarity corpus with rotations, edits and false matches; measure precision/recall and inspect side-by-side thumbnails.
- [ ] **PT03** Review keep/remove decisions; verify reversible cleanup if offered, stale-source recheck and no unintended deletion.

### Reclaim

- [ ] **RC01** Verify totals and ranking against independent file measurements including APFS clones, sparse files, links, packages and inaccessible locations; distinguish logical/allocated/reclaimable.
- [ ] **RC02** Explore filters and CSV; validate formula-safe CSV, counts, Unicode and scope disclosures.
- [ ] **RC03** Review cleanup actions and recoverability if offered; verify actual disk changes without touching out-of-scope originals.

### ShareReady

- [ ] **SR01** JPEG/PNG/HEIC images across sizes, alpha, orientation and corrupt data; exact byte cap and decode/fidelity; source unchanged.
- [ ] **SR02** PDF page geometry/count, legibility, signatures/forms/text loss warnings, exact budget and independent render review.
- [ ] **SR03** Video compatibility, complete duration/audio/video tracks, byte cap, independently play output; fail clearly if budget impossible.

### ClipFlow

- [ ] **CF01** Capture starts only with opt-in; known concealed/transient markers skipped; pause, automatic timeout, quit and clear stop collection.
- [ ] **CF02** Search, pin, deduplication, copy-back, limit/eviction and menu bar/window lifecycle; keyboard-only primary workflow.
- [ ] **CF03** Inspect persistence/retention settings, filesystem/logs and multi-window isolation; no secret exposure beyond documented limits.

### QuietWeb

- [ ] **QW01** Install signed host and extension; enable/disable/reload independently and verify status corresponds to Safari.
- [ ] **QW02** Controlled synthetic web fixtures plus supported live-site selector checks; hide intended distractions, preserve search/playback and normal navigation.
- [ ] **QW03** Permission denial, missing extension, rules changes and disable/recovery; no traffic interception or browsing history collection.

### ScreenText

- [ ] **ST01** Known screenshot corpus across supported languages, rotations, small fonts and mixed text; measure character/word error rates.
- [ ] **ST02** Explicit clipboard/region capture, selector and keyboard workflow; no background capture or stale result; copy/export verified.
- [ ] **ST03** Large/malformed images, denied permissions, unsupported recognition language, cancellation and offline behavior.

### WorkspaceFlow

- [ ] **WF01** Permission denial/revocation and direct-distribution checks; no cross-app actions before explicit confirmation.
- [ ] **WF02** Capture and restore real window fixtures on multiple displays; compare actual frames; duplicate titles, minimized/fullscreen, restart and display changes.
- [ ] **WF03** Validate imported layouts, scope and sensitivity of stored titles; partial moves and cancellation clearly reported; no incorrect target matching.

### VoiceLocal

- [ ] **VL01** On-device supported locale and offline recognition corpus; measure word error rate, durations and real model availability.
- [ ] **VL02** Consent and permission denial, unsupported locale, timeout/cancellation/partial transcript; no cloud fallback or export before required review.
- [ ] **VL03** Review source audio; verify transcript/SRT timing and edit invalidation; long recording segmentation only if actually supported.

### CutFast

- [ ] **CT01** Independent video/audio tracks, codec and actual duration readback on MOV/MP4 synthetic files; verify compatible passthrough and source hashes.
- [ ] **CT02** Playhead marks, range controls, keyboard navigation, keyframe limits and actual output playback; no unsupported frame-accuracy claims.
- [ ] **CT03** Incompatible input, invalid range, corrupt source, disk full, late cancel and abrupt temp recovery; no overwrite.

### PrintPreflight

- [ ] **PP01** Independent PDF page box and trim/bleed measurements against known press fixtures; disclose checks not performed.
- [ ] **PP02** Malformed, encrypted, rotated and scanned PDFs; batch partial/cancel handling, source preservation and report correctness.
- [ ] **PP03** Domain review against specific printer profiles; do not certify print readiness from geometry alone.

### LegalBinder

- [ ] **LB01** Exhibit order/page count/Bates prefix verified independently; preserve originals, disclose annotations/forms/signature loss.
- [ ] **LB02** Flag missing text/scanned and sensitive pages; approvals invalidated on source/order changes; exported binder explicitly not redacted.
- [ ] **LB03** Masking/redaction lab isolation; if true redaction is claimed, adversarial hidden text, metadata, forms, attachments and history checks plus independent legal/domain review.

### PrivateScribe

- [ ] **PS01** Consent and microphone/speech denial; visible recording state; on-device-only recognition and no unauthorized recording.
- [ ] **PS02** Synthetic clinical speech accuracy; draft claims linked to evidence where supported, no invented diagnosis/facts; required human review before export.
- [ ] **PS03** Retention/deletion, interruption, offline and permission behavior; qualified clinical/privacy review; no unsupported compliance claims.

### StageCue

- [ ] **SC01** CSV import/export and independent cue order/duration; monotonic clock against reference under pause/reset and load.
- [ ] **SC02** Operator versus confidence monitor, preview/live/blackout, safe controls, display disconnect and reconnect; no accidental audience disclosure.
- [ ] **SC03** Repeated show run, overtime, next/previous, time adjustment, crash/power and recovery; measure timing/readability on actual output hardware.

## Release review workflow

1. Use `python3 scripts/qa.py template APP --commit COMMIT --artifact ARTIFACT --version VERSION --build BUILD --out evidence.json`. Store evidence in the permitted QA artifact location; link it from the app's RELEASE-EVIDENCE.md and progress ledger. Never put real sensitive content in Git.
2. Run relevant shared tests, app build, native smoke/functional tests and signed manual/domain checks; fill evidence entries honestly. Record all attempts, regressions and discrepancies. Do not replace evidence of an earlier build silently.
3. Use `python3 scripts/qa.py check evidence.json --commit COMMIT --artifact ARTIFACT`; it must fail closed on unknown, fail, invalid schema, stale identity, missing evidence, incomplete scores or open blockers.
4. Generate a standalone local HTML review with `python3 scripts/qa.py report evidence.json --commit COMMIT --artifact ARTIFACT --out report.html`. It is a local QA reviewer tool, not a customer-facing app. Maestro's Chromium flow tests this report only.
5. Review original evidence independently and document actual human authorization separately; keep QA workstream unverified until all requirements for that candidate have been met.

See [test architecture and commands](../qa/README.md). The validator evaluates recorded declarations, not cryptographic attestations of test results or automatic release permission.
