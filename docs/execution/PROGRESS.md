# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-06)

- `origin/main` is `ec1e08f51474ddc1249f1507c20c1e7e155b504c`. PR #5 is open/draft at remote head `771ecb72b72d204ac451f715c84b70d236b71789`; GitHub reports `mergeable=false`. Local merge commit `8bec39f7f44f066159a388ec25c427ab47d8b6b4` combines that head with ArchiveFlow icon source `347d445`. `git merge-tree origin/main HEAD` found no content conflict; merged-head CI is pending push.
- App/code commit `6df2b60a11957bb5915a38b78a1864803e09782b` aligns all 15 built app display names with their App Store records. The remote PR adds ShareReady source `03b4af8`; local ArchiveFlow icon source `347d445` builds unsigned and packages ten AppIcon renditions.
- On `6df2b60`, shared Swift tests passed 32/32, seven app-specific XCTest targets passed 26/26, all 15 targets built unsigned, and display names matched 15/15. On `03b4af8`, ShareReady app tests passed 6/6 and its unsigned build passed. The local shared suite rerun had 13 scan-test failures in unchanged PhotoSimilarityTests/UtilityFilesTests because scans returned zero files; 19 other shared tests passed.
- On `347d445`, ArchiveFlow rebuilt unsigned; `Assets.car` has ten renditions at 16–1024 px, and the packaged `AppIcon.icns` was inspected at 256 px. Finder/Dock/system appearance review remains open.
- App Store Connect has 15 macOS `0.1.0` drafts in `PREPARE_FOR_SUBMISSION`, all with the live cjs.vn privacy and support URLs. No builds or review submissions exist. Listing copy/assets, pricing, privacy declarations, signing and product gates remain open.
- CJS privacy/support pages are live at commit `b2fffb0`; the URLs were verified on all 15 records. Preserve the separate dirty main checkout.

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

Lead work is tracked below. No additional workers are active in this continuation. Preserve the isolated worktrees and checkpoint branch; integrate only after exact-head validation.

| Task ID | Owner | Branch/worktree | Status | Acceptance / evidence | Next action / last checkpoint |
|---|---|---|---|---|---|
| PORT-INTEGRATION-02 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Local merge commit `8bec39f` combines remote `771ecb7` and ArchiveFlow icon `347d445`. ShareReady tests/build pass 6/6; ArchiveFlow unsigned icon build passes. Local merge-tree against `origin/main` is clean; combined head has no hosted CI yet. | Push without force, read back PR mergeability/head and poll fresh CI; keep PR draft/unmerged |
| AF-ICON-01 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Source `347d445` adds three concepts, selected 1024 RGB master, reproducible Pillow renderer and ten macOS icon files. Unsigned build embedded ten AppIcon renditions; extracted `AppIcon.icns` was visually inspected. Finder/Dock, system appearances and independent review remain open. | Preserve during merge; after push review Finder/Dock and appearance variants before marking ICON verified |
| SR-CORE-02 | Codex | PR #5 · source `03b4af8` | P | Native AVKit preview uses a 0700 temporary directory; four lifecycle tests pass; ShareReady app tests 6/6 and unsigned build pass. Media playback/audio fixtures, force-quit cleanup and visual review remain open. Local shared test rerun has 13 scan failures in unchanged tests. | Add a synthetic MP4 playback/audio fixture and independently check duration and byte limit; inspect actual preview UI |

## Blockers / decisions

| ID | Affected scope | Condition / evidence | Next action |
|---|---|---|---|
| B-01 | All ten QA/release | Native signed runtime/design/accessibility evidence not recorded | Obtain a valid signing path and capture exact-build evidence; continue independent work |
| B-02 | WF-STORE, WF-QA | Accessibility/direct-distribution exception; Mac App Store eligibility unestablished | Verify eligible architecture and store rules before making claims |
| B-03 | QW-CORE, QW-QA | Signed Safari extension enforcement not established | Test actual extension enable/disable/rule behavior on Mac |
| B-04 | PR #5 integration | GitHub reports remote `771ecb7` as `mergeable=false`; local merge commit `8bec39f` is clean against `origin/main`, but the combined head is not yet pushed or hosted | Push the merge commit without force and re-read PR mergeability/current-head CI; do not merge the draft PR |
| B-05 | All fifteen STORE/QA | 15 `0.1.0` drafts have URLs but no builds, final descriptions, pricing, privacy declarations or exact-build gates. ArchiveFlow has a local icon; 14 other app icons and all listing screenshots remain absent. No valid local Mac App Store identity/profile for these bundle IDs | Complete assets/metadata and establish signing; keep all records in draft |
| B-06 | ShareReady video | Preview and temp lifecycle are implemented/tested, but no media fixture, codec/audio playback, force-quit or visual review | Add a synthetic MP4 and verify playback/audio/duration/byte ceiling, then perform native UI review |
| B-07 | All fifteen API uploads | Four `.p8` files exist locally but no Issuer ID is configured; Browser inspection did not start because the TinyFish wallet is negative. No valid Mac App Store signing identity or app provisioning profiles were found. | Use the Issuer ID requested from the user or funded Browser access; create/verify a signing path before uploads. Never request private-key contents. |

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
