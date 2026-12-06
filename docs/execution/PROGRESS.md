# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-06)

- `origin/main` is `ec1e08f51474ddc1249f1507c20c1e7e155b504c`. PR #5 is open/draft at remote head `02cdc708aee5fc48b9858942b3db33f58ba1d3dc`. Hosted run [47647888700](https://github.com/RunLumi/mac-foundry/actions/runs/47647888700) passed on earlier head `8bd605a`; no check run has been returned for `02cdc70`. GitHub reports `mergeable_state=dirty`, while local `git merge-tree origin/main HEAD` is clean. Remote includes ArchiveFlow and PhotoTidy icons; local commits `1ff9d40`, `023f2c7` and `153c1e8` add Reclaim and ShareReady icons with build evidence.
- The PR contains ShareReady video-preview source `03b4af8`, ArchiveFlow icon source `347d445`, and PhotoTidy icon/exporter source `349761e`. The local branch adds Reclaim icon `1ff9d40` and ShareReady icon `153c1e8`; exact build records are local. Preserve the user’s separate dirty main checkout.
- On `6df2b60`, shared Swift tests passed 32/32, seven app-specific XCTest targets passed 26/26, all 15 targets built unsigned and display names matched 15/15. On `03b4af8`, ShareReady app tests passed 6/6 and the unsigned build passed; the local shared rerun had 13 failures in unchanged scan tests and 19 passes. On `347d445`, ArchiveFlow’s unsigned build embedded ten AppIcon renditions from 16 to 1024 px.
- ArchiveFlow, PhotoTidy, Reclaim and ShareReady each have three icon concepts, selected 1024 px masters, editable renderer source and ten macOS asset-catalog files. Their unsigned app builds pass locally and packaged AppIcon.icns files were visually inspected at 256 px. Finder/Dock, system-appearance and independent design review remain open.
- App Store Connect has 15 macOS `0.1.0` drafts in `PREPARE_FOR_SUBMISSION`, all with live cjs.vn privacy/support URLs. No builds or review submissions exist. Pricing, privacy declarations, listing copy/screenshots and release gates remain open.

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
| AF | [ArchiveFlow](../../Apps/ArchiveFlow/) | P | P | P | N | N | N | blocked |
| PT | [PhotoTidy](../../Apps/PhotoTidy/) | P | P | P | N | N | N | blocked |
| RC | [Reclaim](../../Apps/Reclaim/) | P | P | P | N | N | N | blocked |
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

Lead work is tracked below. No additional workers are active in this continuation. Preserve the isolated worktrees and checkpoint branch; integrate only after exact-head validation.

| Task ID | Owner | Branch/worktree | Status | Acceptance / evidence | Next action / last checkpoint |
|---|---|---|---|---|---|
| PORT-INTEGRATION-02 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Remote head `02cdc70` contains ArchiveFlow and PhotoTidy icons plus ShareReady preview code. Local commits `1ff9d40`/`023f2c7` add Reclaim; ShareReady icon artwork remains uncommitted. GitHub reports `mergeable_state=dirty`; no current-head check run is returned. | Commit the ShareReady icon/evidence, push without force, and read back PR mergeability/checks; keep PR draft |
| AF-ICON-01 | Codex | PR #5 · source `347d445` | P | Three concepts, 1024 px master, renderer, ten AppIcon files, successful unsigned build and packaged 256 px icon review. Finder/Dock/system appearance and independent review remain open. | Review Finder/Dock and appearance variants; do not mark verified until evidence exists |
| PT-ICON-01 | Codex | PR #5 · source `349761e` | P | Three PhotoTidy concepts, selected two-frame master and ten catalog sizes. Unsigned build and packaged icon review passed; exact evidence is on PR #5. Hosted validation is pending. | Poll current PR CI; review Finder/Dock/appearance variants |
| RC-ICON-01 | Codex | `codex/pr5-share-ready` · source `1ff9d40` | P | Three Reclaim concepts, selected measured-platter icon and ten AppIcon files. Unsigned build passed; `Assets.car` has ten renditions and packaged `AppIcon.icns` was inspected. Exact evidence is on the local branch. | Push with the current checkpoint, then review Finder/Dock/appearance variants |
| SR-ICON-01 | Codex | `codex/pr5-share-ready` · source `153c1e8` | P | Three ShareReady concepts and selected text-free document with inward arrows. Shared exporter produced ten catalog assets; unsigned build passed and packaged AppIcon.icns was inspected. Exact evidence is recorded locally. | Push with the Reclaim checkpoint; review Finder/Dock/appearance variants |
| SR-CORE-02 | Codex | PR #5 · source `03b4af8` | P | Native AVKit preview uses a 0700 temporary directory; four lifecycle tests pass; ShareReady app tests/build pass 6/6. Media playback/audio fixtures, force-quit cleanup and visual review remain open. Local shared rerun had 13 failures in unchanged scan tests. | Add a synthetic MP4 playback/audio fixture and verify duration/byte limit; inspect the actual preview UI |

## Blockers / decisions

| ID | Affected scope | Condition / evidence | Next action |
|---|---|---|---|
| B-01 | All ten QA/release | Native signed runtime/design/accessibility evidence not recorded | Obtain a valid signing path and capture exact-build evidence; continue independent work |
| B-02 | WF-STORE, WF-QA | Accessibility/direct-distribution exception; Mac App Store eligibility unestablished | Verify eligible architecture and store rules before making claims |
| B-03 | QW-CORE, QW-QA | Signed Safari extension enforcement not established | Test actual extension enable/disable/rule behavior on Mac |
| B-04 | PR #5 integration | Remote head `02cdc70` has no check run returned; GitHub reports `mergeable_state=dirty`, while local merge-tree against `origin/main` is clean. Local Reclaim/evidence commits are fast-forwardable, with ShareReady icon work in progress | Push without force and re-read current PR state/checks; keep the PR draft |
| B-05 | All fifteen STORE/QA | 15 `0.1.0` drafts have URLs but no builds, final descriptions, pricing, privacy declarations or exact-build gates. ArchiveFlow and PhotoTidy icons/shared exporter are remote; Reclaim and ShareReady icons are committed locally but not pushed. Eleven other app icons and all listing screenshots are absent. No valid local Mac App Store identity/profile for these bundle IDs | Complete assets/metadata and establish signing; keep all records in draft |
| B-06 | ShareReady video | Preview and temp lifecycle are implemented/tested, but no media fixture, codec/audio playback, force-quit or visual review | Add a synthetic MP4 and verify playback/audio/duration/byte ceiling, then perform native UI review |
| B-07 | All fifteen API uploads | Four `.p8` files exist locally but no Issuer ID is configured; Browser inspection did not start because the TinyFish wallet is negative. No valid Mac App Store signing identity or app provisioning profiles were found. | Use the requested Issuer ID or funded Browser access; create/verify a signing path before uploads. Never request private-key contents. |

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

## Master QA checkpoint

All QA workstreams remain at their prior evidence-backed status. [QA-RUBRIC.md](../QA-RUBRIC.md) and [qa/rubric.json](../../qa/rubric.json) define 26 required checks per commercial app, preserving the 15 original gates. A candidate-specific QA JSON and review report are generated/validated by scripts/qa.py. Native UI runner covers the app inventory including Reference, while Maestro covers only the local synthetic web report. Current task PORT-QA-01: framework implementation committed on the QA branch, validation pending; next action: inspect CI, execute native tests on a disposable interactive Mac, reconcile selectors with PR #5, then implement remaining product-specific regression flows. Do not mark app QA as verified from framework installation.
