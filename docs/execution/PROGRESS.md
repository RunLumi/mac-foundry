# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-06)

- Main is `ec1e08f51474ddc1249f1507c20c1e7e155b504c`. PR #5 remains open/draft at head `8bd605a624567725fe0809237aeede43addb31f4`; run [47647888700](https://github.com/RunLumi/mac-foundry/actions/runs/47647888700) passed PR test merge ref `84d7f57791c9a092de291be73d3db125da25cf56` for that head.
- App/code commit `6df2b60a11957bb5915a38b78a1864803e09782b` aligns all 15 built app display names with their App Store records. The remote head includes the local exact-build evidence and reconciled ledger. The current local ArchiveFlow icon integration is new and has a passing unsigned build; it is not pushed yet.
- Exact local validation before the icon change: shared Swift suite 32/32; seven app-specific XCTest targets 26/26; all 15 app targets built unsigned. Built Info.plist names matched 15/15. ArchiveFlow was then rebuilt unsigned with its new AppIcon catalog; its executable SHA-256 and icon rendition checks are pending release-evidence update after source commit.
- App Store Connect has 15 macOS `0.1.0` drafts in `PREPARE_FOR_SUBMISSION`; all have the live cjs.vn privacy and support URLs. No build is attached and none is submitted. Store descriptions/assets, pricing, privacy declarations, signing and product release gates remain open.
- CJS privacy/support pages are live at commit `b2fffb0`; the URLs were verified on all 15 App Store records. The separate checkpoint worktree's App Store docs remain independent and must be preserved.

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
| PORT-INTEGRATION-02 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | App-code commit `6df2b60`; prior shared tests 32/32, app-specific XCTest 26/26 across seven targets, unsigned builds 15/15, and display names 15/15 match. Current hosted run `47647888700` passed all builds/tests on PR merge ref `84d7f577`; ArchiveFlow has a new local project/icon change with its own passing unsigned build. | Commit and push the ArchiveFlow icon slice, then verify fresh hosted CI; keep PR draft and App Store records unsubmitted |
| AF-ICON-01 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Three silhouette concepts, selected 1024 RGB master and reproducible renderer exist; macOS AppIcon asset set has all sizes, Xcode compiled 10 icon renditions, and bundled 256 px AppIcon.icns was visually inspected. Runtime Finder/Dock, system appearances and independent human review remain open. | Record exact source/build hash after commit, then review Finder/Dock and appearance variants; move to the next app icon only after this checkpoint |

## Blockers / decisions

| ID | Affected scope | Condition / evidence | Next action |
|---|---|---|---|
| B-01 | All ten QA/release | Native signed runtime/design/accessibility evidence not recorded in ledger | Obtain macOS test environment and capture exact-build evidence; continue independent implementation if unavailable |
| B-02 | WF-STORE, WF-QA | Accessibility/direct-distribution exception; MAS eligibility not established | Verify supported architecture and store rules before making claims |
| B-03 | QW-CORE, QW-QA | Signed Safari extension enforcement not established | Test actual extension enable/disable/rule behavior on Mac |
| B-04 | PR #5 integration | PR test merge ref `84d7f57` for head `8bd605a` passed run `47647888700`; no current CI blocker | Continue product-specific app gates; keep PR draft while release acceptance is incomplete |
| B-05 | All fifteen STORE/QA | App Store Connect has 15 `0.1.0` drafts with privacy/support URLs, but no builds, final descriptions, pricing, privacy declarations or exact-build hard-gate evidence. ArchiveFlow has an icon in the local PR worktree; 14 other app icons and all listing screenshots are absent. No local Apple Distribution identity is installed | Complete product-specific assets and metadata; establish a usable signing path; keep every record in draft until all gates pass |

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
