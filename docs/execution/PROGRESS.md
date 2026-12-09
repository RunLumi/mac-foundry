# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-08)

- GitHub reports main at e6f34b7 as PR #5's base. PR #5 is open, draft, unmerged and mergeable at remote head c06ea4f. GitHub returns zero check runs for that head; older CI evidence belongs to earlier commits and does not verify the current head.
- App build artifacts were produced from source ref 5993948 plus the then-current dirty project settings; subsequent commits update only evidence and the ledger. Preserve unrelated unstaged app/project/release/test edits. The separate PR worktree at /private/tmp/mac-foundry-pr5 is at 3675e45 with modified and untracked app evidence, listing, code and script files; these were not reviewed or pushed in this checkpoint.
- Signing checkpoint MAS-SIGNING-01: the App Store Connect key and signing backups are in ignored, owner-only `key-backup/`. Fifteen current MAC_APP_STORE profiles were CMS-verified and matched to the Mac App Distribution certificate. Elevated Keychain enumeration confirms usable Mac App Distribution and Mac Installer Distribution identities. Current API readback confirms 14/15 Mac versions have `VALID`, `APP_STORE_ELIGIBLE` builds attached. WorkspaceFlow is the only record without a valid build. QuietWeb's corrected package now passes Apple processing and is attached.
- The Mac Installer P12 recovered from the Lumi Agents backup matched Apple's current certificate by public fingerprint; I rewrapped and imported it without revoking or creating an installer certificate.
- Verification on the current worktree: shared Swift tests passed 17 tests with isolated writable caches; all 15 app targets built unsigned in Debug, including current display-name settings. App bundle, executable, project-spec, and shared-source fingerprints are recorded in each `RELEASE-EVIDENCE.md`. These compile results do not establish runtime or release-gate acceptance.
- Scoped source/evidence checkpoint: commit `affc75c` contains the ImageIO duplicate-image fix, valid synthetic tests, all 15 exact-build evidence records, and the execution ledger/session log. The existing 27 app project/release/test edits remain unstaged; the checkpoint was not pushed.
- At the earlier signing checkpoint, a synthetic installer package passed `pkgutil --check-signature` (SHA-256 `c2af4c030c30bf5633966be7a6a927de2ae150a5e2dfca1beedb3a1ea4a0eed2`). That validated the installer signer only; the later PhotoTidy app package and App Store Connect result are recorded below and in its release evidence.
- App Store Connect readback on 2026-12-08: 14/15 records have a `VALID`, `APP_STORE_ELIGIBLE` build attached. LegalBinder's `1.0` version (build 2) is `WAITING_FOR_REVIEW`; API shows a review submission by a `USER` actor at `2026-12-08T08:40:44.82Z`. Codex did not submit it. The other 13 attached versions remain `PREPARE_FOR_SUBMISSION`. WorkspaceFlow is `PREPARE_FOR_SUBMISSION` with no build because Apple rejected its package for missing App Sandbox. The LegalBinder version is `1.0`; the other records are `0.1.0`. Categories, FOUR_PLUS ratings and privacy/support URLs were present on all records at prior readback; keywords and promotional text were empty.
- Support/privacy site handoff: cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc` matches `origin/main`; `/mac-app-privacy` and `/mac-app-support` both return HTTP 200. App Store Connect readback confirms all 15 records use these live routes.
- Apple Ads keyword popularity is unmeasured. No APPLE_ADS_ACCESS_TOKEN or account ID was present in the environment or checked project configuration, so keyword fields remain empty rather than guessed.
- Browser access check on 2026-12-08: `AGENTS.md` now requires Codex's built-in browser and prohibits TinyFish. `open_in_codex` can queue an App Store Connect page, but this session exposes no in-app browser click/fill controls. UI-only App Privacy responses remain pending; use API for supported operations and do not switch to another automation service.
- Portfolio release readiness remains 0/10. No hard release gate was promoted; app-specific signed runtime, visual, accessibility, locale, icon, commercial, and distribution evidence is still incomplete or unknown.

## Latest reconciliation (2026-12-09)

- Read-only App Store Connect API readback for the 15 app records represented in `Apps/*/project.yml`: Legal Binder 1.0 is `REJECTED`; its review submission `0378aa92-b665-4ee9-86e7-59e4ecb5c474` is `UNRESOLVED_ISSUES`, and its item is `REJECTED`. The other 14 repository records remain `PREPARE_FOR_SUBMISSION`.
- Codex's built-in Browser read the App Review messages for Legal Binder, Form Merge, Redline, Billable, and Typecase. All five received the same Guideline 2.1 “Information Needed — New App Submission” request: a physical-Mac launch-to-workflow recording plus purpose/audience, setup, external services, regional differences, regulated or third-party material, and IAP details. This is an information request, not a cited binary defect.
- Form Merge, Redline, Billable, and Typecase source exists in the clean `quality/store-apps-legible-secondary` worktree at `/Volumes/SSD/mac-foundry-build/wt-store-grey` (`ff200e0`); the current checkout branch does not contain these four app folders. Their product records call them Stage C demos and leave release gates unknown, so no “release-ready” claim is supported.
- App Review's existing notes contain short setup instructions but not all requested details. App-specific reply and Notes drafts are at `/private/tmp/mac-foundry-review-replies-draft.md`; synthetic demo inputs are at `/private/tmp/mac-foundry-review-demo-2026-12-09`. No App Store Connect reply or Notes change has been sent or saved.
- Recording blocker: the host is a physical Mac mini M4 on macOS 27.2.1, which Apple lists as current. Screen Recording permission is granted, but window capture failed (`could not create image from window`) and full-screen capture returned a black frame; `screencapture -v` produced no video file. No recording has been fabricated.
- WorkspaceFlow remains a separate Transporter upload rejection for missing App Sandbox, not an App Review rejection. Its Accessibility-based core still prevents a safe one-flag fix for Mac App Store eligibility.
- Next action: obtain authentic physical-Mac workflow recordings for all five rejected apps, review the prepared text, then ask for action-time confirmation before sending the five replies and saving the five App Review Notes updates. Do not resubmit until applicable release gates pass. WorkspaceFlow remains a separate Transporter rejection for missing App Sandbox.

## Reconciliation history (2026-12-06)

- Current main: `ec1e08f51474ddc1249f1507c20c1e7e155b504c`. Hosted run [47624191849](https://github.com/RunLumi/mac-foundry/actions/runs/47624191849) passed shared tests, scaffold build, and all committed app builds. Local `swift test` also passed on macOS 27.2.1 / Xcode 27.2.1 when module/cache paths were routed to `/private/tmp`; 17 tests passed. A first sandboxed invocation failed because its default clang module cache was outside the writable roots.
- Historical PR #5 head `19bda12` failed CI run [47623846627](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) at the ShareReady PDF compiler expression. The repair passed hosted run [47627735313](https://github.com/RunLumi/mac-foundry/actions/runs/47627735313) on head `44d44a5`.
- PR #5 is still open and draft at remote head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b`, now based on latest main `ec1e08f51474ddc1249f1507c20c1e7e155b504c`. Hosted run [47632027411](https://github.com/RunLumi/mac-foundry/actions/runs/47632027411) passed shared tests, scaffold build, all app builds and app-specific XCTest after the base update.
- Local PR worktree `/private/tmp/mac-foundry-pr5` is on `codex/pr5-share-ready` at `5253fd4` after integrating PhotoTidy scan tests. Source `2b6d411` passed 30 shared tests, 14 app-specific tests and all 15 builds; at `5253fd4`, `swift test` passed 32 tests, PhotoTidy's focused tests passed 3 and PhotoTidy built unsigned. The local workflow YAML parses and discovers app test targets. The remote branch currently stops at `fb28bf7`; PhotoTidy tests, ShareReady PDF review, and remaining worker slices are local.
- Visual review was attempted on the running ShareReady window. Screen Recording permission was granted, but both window and bounded-region capture failed (`could not create image from window/rect`); no screenshot or visual acceptance was obtained.
- Five worker slices are integrated locally: ArchiveFlow adversarial ZIP fixtures, Reclaim scan-scope/CSV clarity, ClipFlow menu-bar recall, WorkspaceFlow visible-display preflight, and VoiceLocal playback completion. ScreenText now shows a bounded source preview beside editable OCR text. Local tests/builds pass, but menu-bar, Accessibility, audio-device and OCR-accuracy workflows still need live validation.
- PhotoTidy synthetic scan tests show the resize fixture misses at threshold 6 and matches at 10; raw quarter-turn and horizontal-stripe fixtures miss at both. This small synthetic set is not a basis for changing the production threshold; real-world precision/recall remains unknown.
- PhotoTidy synthetic scan tests are locally verified. They show the resize fixture misses at threshold 6 and matches at 10; raw quarter-turn and horizontal-stripe fixtures miss at both. This small synthetic set is not a basis for changing the production threshold; real-world precision/recall remains unknown.
- Remaining isolated tasks are CutFast stale-temp recovery, QuietWeb rule-pack tests/docs, and ShareReady PDF output review. ShareReady video preview/media fixtures remain open. Safari enforcement and media output checks remain unverified.
- The original main worktree has additional unstaged app-name/project edits, per-app `RELEASE.md` edits, a `RasterMaskTests.swift` assertion edit, and `docs/RELEASE.md` App Store Connect draft-record claims. These are outside the isolated PR worktree and not independently verified in this task; preserve them and keep them out of its commits.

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
| MAS-SIGNING-01 | Codex | codex/portfolio-execution-checkpoint · /Volumes/SANDISK-Data/mac-foundry | P | Key/profile backups are ignored and owner-only; both signing identities are usable. Fourteen of 15 app versions have `VALID` builds attached (last build readback: 2026-12-08). LegalBinder 1.0 is now rejected; WorkspaceFlow has no valid build. | Read Legal Binder's App Review message, fix the cited issue, and continue exact-build QA; do not resubmit while applicable hard gates remain unknown. |
| MAS-STORE-LINKS-01 | Codex | cjs.vn `main` b2fffb0; Mac Foundry checkpoint branch | V | Privacy and support pages are pushed, live (HTTP 200), and read back on all 15 App Store records through the ASC API. | Keep both public routes available; do not submit additional versions until their listing and release gates pass. |
| PORT-BASELINE-01 | Codex | PR #5 head `44d44a5` / run `47627735313` | V | Fixed ShareReady compilation; 20 tests, 15 app builds and hosted CI passed on the recorded refs | Historical checkpoint complete; integrated work continues under PORT-INTEGRATION-02 |
| PORT-INTEGRATION-02 | Codex | PR #5 remote c06ea4f; local codex/pr5-share-ready · /private/tmp/mac-foundry-pr5 at 3675e45 | P | PR #5 is open/draft/mergeable with no checks. Local WIP: shared tests 32/32, VoiceLocal XCTest 10/10, and all 15 native UI-test overlays compile; source remains modified/untracked and none of this evidence is on the remote head | Review local diffs, integrate only accepted changes, then push and obtain fresh CI |
| AF-CORE-02 | Codex | `c2c3b78` in PR branch | V | Nine ZIP tests cover system ZIP interoperability, CRC, special files, normalized collisions, offsets/overlap and expanded-size limit | Broaden malformed/archive-bomb corpus after buyer workflow validation |
| RC-CORE-01 | Codex | `9870135` in PR branch | V | Scan exclusions visible; four `UtilityFilesTests` cover bounds, filters, totals and CSV quoting | Validate against a real but authorized folder and avoid recoverable-space claims |
| CF-CORE-01 | Codex | `3c67b6f` in PR branch | I | Menu-bar search/pins/copy-back; five synthetic pasteboard tests pass | Live menu-bar, VoiceOver and pasteboard privacy review pending |
| WF-CORE-01 | Codex | `00e351b` in PR branch | I | Pure frame bounds tests pass; off-screen frames are skipped before AX restore | Test actual multi-display Accessibility restore and signed distribution |
| VL-CORE-01 | Codex | Local PR WIP at 3675e45; uncommitted | I | Ten local VoiceLocal XCTest cases pass, including chunk planning, resume, source fingerprint and cleanup. Actual model availability, audio-device behavior, recognition accuracy, long-session memory, UI/accessibility, and signed runtime remain unverified. | Review changes and test supported audio/device flows; do not claim end-to-end transcription readiness from synthetic tests |
| ST-UX-01 | Codex | `2b6d411` in PR branch | I | Bounded source-image preview is shown beside OCR text; two preview tests pass | Actual OCR accuracy and visual review remain pending |
| PT-CORE-01 | Codex | `5253fd4` in PR branch | V | Three `PhotoSimilarityTests` exercise exact/re-encoded/resized/orientation variants, distinct/corrupt inputs, pair cap and source hashes | Do not tune thresholds from this small synthetic set; real corpus/precision/recall remains unverified |
| PT-CORE-02 | Codex | commit `affc75c`; pre-existing display-name project settings remain dirty | P | `UtilityFiles` verifies image content with ImageIO; valid generated PNGs exercise exact duplicate grouping, corrupt-`.png` rejection, and symlink exclusion. Focused tests pass; shared suite passes 17/17; all 15 final unsigned app builds pass. | Run PhotoTidy through the primary workflow with a broader synthetic corpus on an approved QA account; real-image precision/recall and runtime remain unknown. |
| CT-CORE-01 | audit_vl_ct | `codex/cutfast-temp-recovery` · `/private/tmp/mac-foundry-cutfast` | P | Clean stale app-owned temporary video directories after force quit without touching fresh/unrelated paths | Add safe cleanup and directory/symlink age tests |
| QW-CORE-01 | audit_cf_qw | `codex/quietweb-rules` · `/private/tmp/mac-foundry-quietweb` | P | Align rule-pack docs and add static rule tests; do not claim Safari enforcement | Inspect both JSON packs, run tests/build and report live Safari limitation |
| SR-UX-01 | audit_rc_sr | `codex/share-ready-pdf-review` · `/private/tmp/mac-foundry-share-pdf` | P | Add a page-level image-only PDF preview before export with synthetic output/readback checks | Implement PDFKit review surface and a focused app test target |

## Blockers / decisions

| ID | Affected scope | Condition / evidence | Next action |
|---|---|---|---|
| B-01 | Remaining app submissions; internal Reference record | The 2026-12-09 API readback shows 15 repository app records: LegalBinder 1.0 is `REJECTED`; the other 14 versions are `PREPARE_FOR_SUBMISSION`. The API confirms 14/15 builds were attached at the 2026-12-08 build readback; WorkspaceFlow was the exception. Product runtime, design, accessibility and remaining release gates are unknown. | Read the Legal Binder rejection message, fix the cited issue, and continue app-specific QA; do not submit more apps while an applicable hard gate is unknown |
| B-02 | WF-STORE, WF-QA | Apple rejected WorkspaceFlow because its executable lacks `com.apple.security.app-sandbox=true`. The app's core reads and writes other apps' window attributes through `AXUIElement`; its project sets `ENABLE_APP_SANDBOX: NO`. Apple requires App Sandbox for Mac App Store apps, lists Accessibility APIs in assistive apps among sandbox-incompatible activities, and Apple DTS says AX APIs are unsupported in sandboxed apps. No supported exception that preserves this arbitrary cross-app window workflow is established. [Sandbox](https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox) · [Apple DTS](https://developer.apple.com/forums/thread/810677) | Treat the current core and Mac App Store sandbox as incompatible unless Apple confirms a supported exception or a redesigned workflow preserves the product promise; do not flip the sandbox flag and claim eligibility |
| B-03 | QW-CORE, QW-QA | Corrected QuietWeb build 1 is `VALID` and attached to version 0.1.0. The Safari extension's live enable/disable, rule loading and browsing behavior have not been tested on a clean Mac. | Run the signed extension workflow on a clean Mac; keep G01–G15 open until verified |
| B-04 | PR #5 / all apps | Remote head c06ea4f is open/draft/mergeable with no check runs; local PR worktree at 3675e45 has unreviewed modified and untracked files. Older CI runs do not verify the current head. | Reconcile local changes against c06ea4f, review and validate exact changes, then push and obtain fresh CI |
| B-05 | ShareReady UX / all visual reviews | macOS screenshot helper could not capture the visible ShareReady window or its bounded screen region despite granted Screen Recording permission | Codex: retry with a working native capture path or host session; never claim visual acceptance without an actual image |
| B-06 | 14 commercial listings plus internal Reference record | LegalBinder's version is 1.0; the other 14 versions are 0.1.0. API build/version relationships were read back for all 15. Pricing, measured keywords, privacy declarations, screenshots and review notes remain incomplete or unapproved. Apple Ads popularity remains unavailable. | Complete accurate metadata, pricing, privacy declarations, screenshots and review notes for each version; obtain measured keywords before further App Review submissions |
| B-08 | Native UI runtime for all apps | All 15 native UI-test overlays compile, but UI test cases were not executed. The QA guide says to run them serially on a disposable QA user/Mac, not the current personal session. | Use a disposable QA user/Mac and run python3 scripts/qa.py native all --action test; review the results and real app behavior. |
| B-10 | App Store Connect App Privacy responses | Internal candidate answers are drafted in [APP-PRIVACY-DRAFT.md](APP-PRIVACY-DRAFT.md): all 16 manifests declare tracking false and no collected types/domains/required-reason APIs; static scans found no common network/analytics clients. Runtime egress and a complete third-party component review remain unverified, so the answers are not approved or published. The built-in Browser plugin now exposes page controls; no privacy response has been changed. | Owner reviews each app and partner data flow, then enters accurate responses in App Store Connect via the built-in Browser; verify after saving. Do not publish the candidate answers without confirmation and the missing runtime checks |
| B-11 | Five App Review submissions: Legal Binder, Form Merge, Redline, Billable, Typecase | Built-in Browser confirmed all five messages request the same Guideline 2.1 information and a physical-Mac workflow recording. This is not a reported code defect. Product records still mark the apps as demos and release gates unknown. Draft replies exist, but no Notes or messages were changed. Screen capture currently returns black or no video. | Owner: provide five authentic clips or restore an approved physical-screen recording path. Codex: review exact drafts; obtain action-time confirmation before sending the five App Review messages and saving their Notes; do not resubmit until hard gates pass |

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
