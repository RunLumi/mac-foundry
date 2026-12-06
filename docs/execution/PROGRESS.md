# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-06)

- Current main: `ec1e08f51474ddc1249f1507c20c1e7e155b504c`. Hosted run [47624191849](https://github.com/RunLumi/mac-foundry/actions/runs/47624191849) passed shared tests, scaffold build, and all committed app builds. Local `swift test` also passed on macOS 27.2.1 / Xcode 27.2.1 when module/cache paths were routed to `/private/tmp`; 17 tests passed. A first sandboxed invocation failed because its default clang module cache was outside the writable roots.
- PR #5 remains open and draft at head `19bda12c35ea614ea75e0bf5b8f4da0bc9009089`, based on `23bdddea55c4c6c25fbc77de7e9ecc47c626ce24`. Its smoke run [47623846627](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) failed while building ShareReady: Swift could not produce a diagnostic for `Apps/ShareReady/Sources/PDFDesk.swift` at line 84; `xcodebuild` exited 65. The current main CI pass does not validate this unmerged code.
- Local PR worktree `/private/tmp/mac-foundry-pr5` is on `codex/pr5-share-ready` at `44d44a5b582703201c6ac25ab71d143bbcee000b`; source commits `dde23c8` and `6698da5` fix the PDF/video byte-count compiler errors and make the synthetic redaction text assertion explicit. `44d44a5` records local evidence without changing gate status. The remote PR head is still `19bda12`; these commits are not pushed.
- Local validation on source commit `6698da57a372fcea3f1819b9e4fdba1cc4699cf9`: `swift test` passed 20 tests, and all 15 app projects built on macOS 27.2.1 / Xcode 27.2 (27B52), unsigned. Main CI run `47624191849` used macOS 15 / Xcode 16.4 and does not cover PR #5.
- Visual review was attempted on the running ShareReady window. Screen Recording permission was granted, but both window and bounded-region capture failed (`could not create image from window/rect`); no screenshot or visual acceptance was obtained.
- Read-only PR review found additional gaps to work through: ArchiveFlow lacks adversarial extraction fixtures; PhotoTidy's scan/presets lack behavioral corpus tests; Reclaim hides excluded scan scope and lacks filter/CSV tests; ClipFlow lacks menu-bar recall; QuietWeb selectors have no Safari evidence and its docs are stale; ScreenText lacks a source-image preview; WorkspaceFlow may accept off-screen imported frames; VoiceLocal does not clear playback state on natural completion; CutFast may leave temp files after force quit and lacks independent output checks. These are review findings, not verified runtime failures.
- Five separate branches/worktrees based on `6698da5` are assigned for ArchiveFlow ZIP tests, Reclaim scope/CSV, ClipFlow menu-bar recall, WorkspaceFlow display bounds, and VoiceLocal playback completion. Their changes are not yet integrated or verified.
- The original main worktree now has unstaged display-name edits across ten app project files and an uncommitted `docs/RELEASE.md` section describing draft App Store Connect records. These were observed outside the isolated PR worktree, are not part of this code task, and have not been independently verified; preserve them and do not stage them.

## Status semantics

Use one status per workstream:
- **N** — not started or no implementation evidence.
- **P** — partial/in progress; source or assets exist, acceptance not established.
- **I** — implementation complete against stated scope; validation pending.
- **V** — independently verified for the recorded artifact/commit/environment.
- **B** — blocked (link exact blocker, owner, next action).
- **R** — regression/reopened (prior verification invalidated).
- **NA** — not applicable with written rationale; never use to bypass a hard gate.

Only V counts as verified. Release readiness also requires all applicable hard gates and human review. Track customer traction separately. Do not produce an effort-based completion percentage. If reporting numerical progress, use a count of applicable verified acceptance items over the explicit stable denominator and state coverage; never weight trivial tasks as equivalent to critical gates. Add scope through a logged decision rather than manipulating the denominator.

## Portfolio board

The initial values below refer to the verified main baseline, not unmerged feature work. P in core/design means initial source/design contracts exist; N in other streams means completion has not been established by this ledger, not necessarily that no assets exist. Reconcile actual evidence before claiming work.

| ID | App / evidence directory | CORE | UX | ICON | L10N | STORE | QA | Release |
|---|---|---|---|---|---|---|---|---|
| AF | [ArchiveFlow](../../Apps/ArchiveFlow/) | P | P | N | N | N | N | blocked |
| PT | [PhotoTidy](../../Apps/PhotoTidy/) | P | P | N | N | N | N | blocked |
| RC | [Reclaim](../../Apps/Reclaim/) | P | P | N | N | N | N | blocked |
| SR | [ShareReady](../../Apps/ShareReady/) | P | P | N | N | N | N | blocked |
| CF | [ClipFlow](../../Apps/ClipFlow/) | P | P | N | N | N | N | blocked |
| QW | [QuietWeb](../../Apps/QuietWeb/) | P | P | N | N | N | N | blocked |
| ST | [ScreenText](../../Apps/ScreenText/) | P | P | N | N | N | N | blocked |
| WF | [WorkspaceFlow](../../Apps/WorkspaceFlow/) | P | P | N | N | N | N | blocked |
| VL | [VoiceLocal](../../Apps/VoiceLocal/) | P | P | N | N | N | N | blocked |
| CT | [CutFast](../../Apps/CutFast/) | P | P | N | N | N | N | blocked |

Initial verified workstreams: 0/60. Initial release-ready apps: 0/10. Historical baseline CI pass is evidence of build/test success only, not a verified workstream.

## Stable workstream acceptance

Use task IDs such as AF-CORE, AF-ICON and AF-L10N; subdivide as AF-CORE-01 when needed. A workstream's acceptance covers all applicable items below and the app-specific scope in PRODUCT.md / master prompt. Record explicit tests and link evidence, not just a checkbox.

| Stream | Minimum acceptance evidence |
|---|---|
| CORE | Primary job from real input to useful outcome; error/edge cases; source safety, cancellation and recovery; independent output checks; known unsupported behavior documented. |
| UX | Distinct product design contract implemented, signature workflow, native menus/keyboard/accessibility, light/dark and state coverage; actual screenshots and recorded human or independent review. |
| ICON | Three meaningful original concepts, selected master and editable/provenance source, generated target assets integrated, actual small/large macOS render review. |
| L10N | Declared locale matrix, complete String Catalog and metadata coverage, missing-key check, plural/format/RTL/long-label testing, representative actual UI review; report translated/reviewed/runtime-validated counts separately. |
| STORE | Verified naming/ASO hypothesis, accurate current listing copy and localized metadata, real screenshots/demo, support/privacy/release notes, pricing/SKU/restore/distribution plan; no unauthorized publication. |
| QA | Exact-build shared/app tests, applicable release gates in RELEASE-EVIDENCE.md, real signed sandbox/runtime checks, accessibility, security/licenses, performance, independent review and no critical defects. |

## Active work / ownership

No task assigned by this initialization. Before starting, add a row with owner, branch/worktree, task, scope, target acceptance and last checkpoint. At most five concurrent workers; lead owns integration and canonical ledger. Claim disjoint files and avoid duplicated work. An abandoned claim must be reconciled before reassignment.

| Task ID | Owner | Branch/worktree | Status | Acceptance / evidence | Next action / last checkpoint |
|---|---|---|---|---|---|
| PORT-BASELINE-01 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Repair ShareReady compile failure; run shared tests and all app builds; get hosted CI evidence for the updated draft PR | Review parallel slices, integrate, rerun tests/builds, then fast-forward-push to existing PR branch; last checkpoint 2026-12-06 |
| AF-CORE-02 | audit_af_pt | `codex/archiveflow-zip-tests` · `/private/tmp/mac-foundry-af` | P | Add deterministic adversarial ZIP tests for unsafe/corrupt entries and output cleanup without weakening validation | Extend `ZIPPayloadTests.swift`; run focused and full tests |
| RC-CORE-01 | audit_rc_sr | `codex/reclaim-scope-csv` · `/private/tmp/mac-foundry-reclaim` | P | Make scan exclusions visible and test filtered totals/CSV escaping; keep logical bytes distinct from recoverable space | Read Reclaim contracts, update app scope/status, add synthetic CSV and scan tests |
| CF-CORE-01 | audit_cf_qw | `codex/clipflow-menu-bar` · `/private/tmp/mac-foundry-clipflow` | P | Add local menu-bar recall with search, pinning and copy-back while retaining explicit in-memory capture controls | Add a menu-bar path over the existing store; build and test retention/copy-back behavior |
| WF-CORE-01 | audit_st_wf | `codex/workspace-display-guard` · `/private/tmp/mac-foundry-workspace` | P | Reject imported window frames that miss every visible display before Accessibility actions; accept ordinary edge layouts | Add pure frame validation and tests for off-screen and edge cases |
| VL-CORE-01 | audit_vl_ct | `codex/voicelocal-playback` · `/private/tmp/mac-foundry-voice` | P | Clear VoiceLocal playback state and release scoped access when playback ends naturally | Add completion handling and a focused state/lifecycle test; build VoiceLocal |

## Blockers / decisions

| ID | Affected scope | Condition / evidence | Next action |
|---|---|---|---|
| B-01 | All ten QA/release | Native signed runtime/design/accessibility evidence not recorded in ledger | Obtain macOS test environment and capture exact-build evidence; continue independent implementation if unavailable |
| B-02 | WF-STORE, WF-QA | Accessibility/direct-distribution exception; MAS eligibility not established | Verify supported architecture and store rules before making claims |
| B-03 | QW-CORE, QW-QA | Signed Safari extension enforcement not established | Test actual extension enable/disable/rule behavior on Mac |
| B-04 | PR #5 / all apps | Hosted PR run `47623846627` still reflects head `19bda12` and fails at ShareReady PDF compilation; local fix is committed but not pushed | Codex: finish parallel slices, then push the updated draft branch and inspect its new CI run |
| B-05 | ShareReady UX / all visual reviews | macOS screenshot helper could not capture the visible ShareReady window or its bounded screen region despite granted Screen Recording permission | Codex: retry with a working native capture path or host session; never claim visual acceptance without an actual image |

Log consequential decisions (scope changes, architecture/permission/dependency additions, distribution, localization coverage, tradeoffs) in SESSION-LOG.md with reason, alternatives, impact and revisit trigger. Never resolve a blocker solely by removing the corresponding requirement.

## Checkpoint / restart protocol

1. Before work: read the master prompt, board, latest session log, app contracts and release evidence. Inspect actual Git state, concurrent PRs, CI and dirty work. Correct stale ledger claims. Choose and claim the next high-value unblocked task; define acceptance.
2. During work: implement a narrow meaningful slice, run relevant checks, capture real results, and commit reviewable changes. Checkpoint after each finished or failed slice, and at least every 30–60 minutes of active work when the environment allows, before context compaction, switching tasks or handoff. Do not use a time interval as a promise of autonomous execution.
3. Update affected workstream status and active ownership, record evidence with exact commit/PR, command, outcome, date, environment and limitations. Evidence records should use the tested source commit and artifact fingerprint; a later docs-only evidence commit may link that source SHA. Reopen verification when relevant source, configuration or dependency changes.
4. Append a concise session-log entry (including failures and decisions). Finish the checkpoint with one specific runnable next action, plus an alternate unblocked action if applicable. Commit ledger changes with work or in an explicitly linked checkpoint commit; no destructive Git operations or merging without applicable authorization.
5. At next session: recover from the most recent verified state; inspect any uncommitted work and incomplete tests. Do not re-run completed work just because conversation context was lost. Resolve conflicting claims by evidence, not by trusting the latest timestamp.

## App-local evidence

For each app, keep PRODUCT.md and DESIGN.md accurate, RELEASE.md actionable, and RELEASE-EVIDENCE.md authoritative for exact-build gates. Use versioned asset sources, locale coverage reports, tests/fixtures, CI links and actual screenshots. Store large evidence in appropriate permitted artifact storage and link it; never commit customer content or credentials. Use the session log for brief historical handoff, not a duplicate of every app document.

## Portfolio completion

All ten apps require all six applicable workstreams verified, all hard release gates passed, no critical unresolved defect, and a documented human review. A commercially viable claim additionally requires actual customer evidence. Blocked requirements remain open and visible. Once a task is release-ready, do not publish or charge without explicit release authorization.
