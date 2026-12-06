# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-06)

- `origin/main` is `e6f34b7428c28530cf338db4ed447f8d81186cc8`. PR #5 is open/draft at remote head `d7d9c54a653355753552a8ca3e2f4c80620d3ca0`, mergeable. Mac Foundry CI `47669135409` passed shared tests, smoke build and all app builds and is running app-specific tests. Foundry Release QA `47669135410` passed; native UI and Maestro were skipped.
- Local integration merge `3901690` combines remote head `d7d9c54` with ScreenText synthetic OCR test commits `f7327bf`/`a671ff9` and exact icon/build evidence. It is not pushed yet. The root checkpoint checkout remains dirty and untouched.
- ScreenText source `c452c87` passed XcodeGen, unsigned Debug build, and `ScreenTextPreviewTests` 2/2. Xcode compiled ten AppIcon renditions; the packaged icon was inspected at 256 px and 32 px. Finder/Dock/system appearance and independent review are open.
- ScreenText synthetic OCR tests are implemented locally: generated high-contrast text, normalized CER with word boundaries, EXIF orientation, unsupported language and malformed input. The local run passed the pure CER regression, then Vision failed to compile its E5 cache with `No space left on device`; the run was interrupted. There is no OCR accuracy result. Hosted CI on `d7d9c54` predates these test commits.
- The local `swift test --disable-sandbox --manifest-cache=local` run last executed on parent source `1b64d56`: 32 tests, 13 scan assertion failures (10 in `PhotoSimilarityTests`, 3 in `UtilityFilesTests`) because scanners returned zero results; 19 passed. Hosted shared tests pass. The local result remains unresolved.
- Thirteen of fourteen commercial apps now have icon assets in the PR; WorkspaceFlow is the remaining app icon and its current AXUIElement workflow is also blocked from the Mac App Store sandbox path. All listing screenshots, signed candidate builds, accessibility/localization reviews and release gates remain open. Last verified App Store state is 15 draft records without builds or submissions; not re-read here.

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
| SR | [ShareReady](../../Apps/ShareReady/) | P | P | P | N | N | N | blocked |
| CF | [ClipFlow](../../Apps/ClipFlow/) | P | P | P | N | N | N | blocked |
| QW | [QuietWeb](../../Apps/QuietWeb/) | P | P | P | N | N | N | blocked |
| ST | [ScreenText](../../Apps/ScreenText/) | P | P | P | N | N | N | blocked |
| WF | [WorkspaceFlow](../../Apps/WorkspaceFlow/) | P | P | N | N | N | N | blocked |
| VL | [VoiceLocal](../../Apps/VoiceLocal/) | P | P | P | N | N | N | blocked |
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

Lead work is tracked below. Five scoped workstreams use separate worktrees; the lead owns integration and this ledger. Preserve unrelated changes and integrate only after exact-head validation.

| Task ID | Owner | Branch/worktree | Status | Acceptance / evidence | Next action / last checkpoint |
|---|---|---|---|---|---|
| PORT-INTEGRATION-02 | Codex | `foundry/utility-feature-completion` · `/private/tmp/mac-foundry-evidence-clean` | P | Remote head `d7d9c54` is open/draft and mergeable. Hosted CI `47669135409` is running app-specific tests after successful shared/smoke/all-app builds; QA `47669135410` passed. Local merge `3901690` adds ScreenText OCR tests/evidence and is not pushed. | Integrate finished app slices, run focused tests/builds serially, then update/push without force; keep PR draft |
| AF-ICON-01 | Codex | PR #5 · source `347d445` | P | Three concepts, 1024 px master, renderer, ten AppIcon files, successful unsigned build and packaged 256 px icon review. Finder/Dock/system appearance and independent review remain open. | Review Finder/Dock and appearance variants; do not mark verified until evidence exists |
| PT-ICON-01 | Codex | PR #5 · source `349761e` | P | Three PhotoTidy concepts, selected two-frame master and ten catalog sizes. Unsigned build and packaged icon review passed; exact evidence is in the PR branch. Hosted validation is pending. | Poll current PR CI; review Finder/Dock/appearance variants |
| RC-ICON-01 | Codex | PR #5 · source `1ff9d40` | P | Three Reclaim concepts, selected measured-platter icon and ten AppIcon files. Unsigned build passed; `Assets.car` has ten renditions and packaged `AppIcon.icns` was inspected. Exact evidence is in the PR branch. | Review Finder/Dock/appearance variants |
| SR-ICON-01 | Codex | PR #5 · source `153c1e8` | P | Three ShareReady concepts and selected text-free document with inward arrows. Shared exporter produced ten catalog assets; unsigned build passed and packaged AppIcon.icns was inspected. Exact evidence is in the PR branch. | Review Finder/Dock/appearance variants |
| CL-ICON-01 | Codex | `codex/pr5-share-ready` · source `d047392` | P | Three concepts, selected clipped-text slips, ten AppIcon renditions, unsigned build and packaged icon inspection are recorded. Finder/Dock/system appearance and independent review remain open. | Push with integration checkpoint; review app icon in system surfaces |
| QW-ICON-01 | Codex | `codex/pr5-share-ready` · source `4b5070b` | P | Three concepts, selected quiet-shelf icon, ten AppIcon renditions and unsigned host/extension build are recorded. Signed Safari enforcement and icon appearance review remain open. | Push with integration checkpoint; verify signed Safari behavior and system icon appearance |
| ST-ICON-01 | Codex | PR #5 source `aec586c` · tested at `c452c87` | P | Three silhouettes, ten AppIcon files, unsigned ScreenText build and preview tests 2/2 pass. Xcode compiled ten renditions; packaged icon inspected at 256/32 px. | Review Finder/Dock/system appearance and independent design; OCR accuracy remains separate |
| WF-ICON-02 | `workspaceflow_icon` | `codex/workspaceflow-icon` · `/Users/james/.codex/worktrees/workspaceflow-icon/mac-foundry` | P | Commits `d826e39`/`1cb5096` add three concepts, selected arranged-window master, ten AppIcon files and XcodeGen/catalog validation. No app build yet. | Integrate onto latest PR, run unsigned build and inspect packaged icon; Finder/Dock review open |
| RC-CORE-02 | `reclaim_allocated` | `codex/reclaim-allocated` · `/Users/james/.codex/worktrees/reclaim-allocated/mac-foundry` | I | Commits `d87797a`/`54ee126` add separate reported allocation, logical-byte totals, shared/sparse/unknown disclosures and seven synthetic tests. Not built/tested yet. | Integrate and validate the Reclaim target; retain “not recoverable” limits |
| PT-CORE-02 | `phototidy_safe_cleanup` | `codex/phototidy-trash` · `/Users/james/.codex/worktrees/phototidy-trash/mac-foundry` | I | Commits `d2ce9c9` through `0a8e31e` add selected-file confirmation, scope/hash recheck, injected Trash mover and eight synthetic cases. No real Trash touched; no Xcode validation yet. | Integrate, run PhotoTidy tests/build, review partial-failure and recovery states |
| VL-CORE-02 | `voicelocal_long_recording` | `codex/voicelocal-long-recording` · `/Users/james/.codex/worktrees/voicelocal-icon/mac-foundry` | P | In progress: ≤55-second on-device segments, timestamp offsets and in-session pause/resume; no cloud fallback. Tests/build not yet reported. | Review implementation against supported locales, cancellation and source safety |
| ST-CORE-02 | `screentext_ocr_quality` | local PR branch `foundry/utility-feature-completion` | I | Commits `f7327bf`/`a671ff9` add synthetic Vision CER, EXIF, unsupported-language and malformed-input tests. CER utility test passes; Vision test stopped on E5 cache `ENOSPC`, so no OCR result is proven. | Run exact-head hosted tests; make no accuracy claim until recognition assertions pass |

| CT-ICON-01 | Codex | PR #5 source 6afc192 | P | Three silhouettes reviewed; selected bracketed-frame master, 10 valid AppIcon files and size review. XcodeGen passed; exact-head CI 47665291953 is building the app. | Read back CI; keep system appearance and human review open |
| VL-ICON-01 | Codex | PR #5 source 99ac705 | P | Three silhouettes reviewed; selected Wave to lines master, 10 valid AppIcon files and size review. XcodeGen passed; local app build is unverified due low disk and prior cache permissions. | Push and verify exact-head CI; keep system appearance and human review open |
| STG-ICON-01 | Codex | PR #5 source 4bc3aa6 | P | Three silhouettes reviewed; selected Aperture and time arc master, 10 valid AppIcon files and size review. XcodeGen passed; local app build is unverified due low disk. | Push and verify exact-head CI; keep system appearance and human review open |
| LB-ICON-01 | Codex | PR #5 source cf9253e | P | Three concepts reviewed; selected indexed exhibit stack, 10 valid AppIcon files and size review. XcodeGen passed; local app build is unverified due low disk. | Push and verify exact-head CI; keep system appearance and human review open |
| PP-ICON-01 | Codex | PR #5 source c184f06 | P | Three concepts reviewed; selected registration-page master, 10 valid AppIcon files and size review. XcodeGen passed; local app build is unverified due low disk. | Push and verify exact-head CI; keep system appearance and human review open |
| PS-ICON-01 | Codex | PR #5 source a871ebc | P | Three concepts reviewed; selected Trace to note marks master, 10 valid AppIcon files and size review. XcodeGen passed; local app build is unverified due low disk. | Push and verify exact-head CI; keep system appearance and human review open |
| SR-CORE-02 | Codex | PR #5 · source `03b4af8` | I | Native AVKit preview uses a 0700 temporary directory; lifecycle cleanup tests pass. Latest ShareReady app suite passes 7/7, including the output fixture. Real AVPlayer/audio behavior, perceptual fidelity and force-quit recovery remain open. | Review preview playback/audio on a Mac and test interruption recovery |
| SR-CORE-03 | Codex | PR #5 · source `43dafd8` | V | Synthetic H.264/MOV plus WAV output fixture passes video-frame decode, audio-sample decode, duration, 2 MB ceiling and unchanged source-hash assertions. This is fixture evidence only, not perceptual or broad-codec acceptance. | Broaden codec and fidelity review; test live playback and cancellation |

## Blockers / decisions

| ID | Affected scope | Condition / evidence | Next action |
|---|---|---|---|
| B-01 | All ten QA/release | Native signed runtime/design/accessibility evidence not recorded | Obtain a valid signing path and capture exact-build evidence; continue independent work |
| B-02 | WorkspaceFlow Mac App Store | Current core calls AXUIElement APIs to read/set other apps’ window frames; Mac App Store apps must be sandboxed. Apple DTS says Accessibility APIs cannot be used from sandboxed macOS apps and recommends direct distribution for window managers. This is a technical blocker; App Review policy exception not established. | Test a sandbox-compatible redesign or decide to hold this app out of the Mac App Store; do not submit current implementation |
| B-03 | QW-CORE, QW-QA | Signed Safari extension enforcement not established | Test actual extension enable/disable/rule behavior on Mac |
| B-04 | PR #5 integration | Remote head `d7d9c54` is open/draft and mergeable. Mac Foundry CI `47669135409` is running app-specific tests; Release QA `47669135410` passed with native UI/Maestro skipped. Local ScreenText test/evidence merge is unpushed | Integrate remaining worktrees without force, then poll exact-head checks; keep PR draft |
| B-05 | All fifteen STORE/QA | Last verified state is 15 `0.1.0` drafts with URLs, no builds or submissions; current state was not reread. Thirteen commercial icon slices exist; WorkspaceFlow’s icon and Store path remain unresolved and all listing screenshots remain. Store copy, pricing, privacy declarations and exact-build gates are incomplete. No valid local signing identity/profile was found; Reference is internal-only and WorkspaceFlow eligibility is unresolved | Complete accurate app metadata/assets and establish a valid signing path; keep records unsubmitted |
| B-06 | ShareReady video | Synthetic H.264/WAV output fixture passes track, decode-sample, duration, byte-ceiling and source-hash checks. Live playback/audio, perceptual fidelity, broad codec coverage and force-quit cleanup remain unknown | Review the real preview/audio path and test interruption recovery |
| B-07 | App Store Connect API uploads | Fifteen app records already exist. Apple’s API requires JWT auth and an Issuer ID; none is configured. Local private-key files exist but no signing identity/profiles were found. TinyFish wallet is -$2.632 and Node REPL exposed no direct Browser context. | Provide the Issuer ID only or fund Browser access; establish signed archives and app gates before uploads. Never request private-key contents. |
| B-08 | ScreenText visual acceptance | Unsigned build, two preview tests, ten compiled AppIcon renditions and packaged icon inspection pass locally. Finder/Dock/system appearance and independent review remain unknown | Review the app icon in system surfaces before marking ICON verified |
| B-15 | ScreenText OCR accuracy | Vision test reached EXIF recognition but failed to compile E5 cache with `No space left on device`; test process was interrupted. No OCR accuracy result. | Re-run the synthetic OCR suite on a host with writable Vision model cache; do not claim accuracy until it passes |
| B-09 | CutFast icon build | XcodeGen and catalog dimension checks passed on source 6afc192. Local app build was not attempted with only 320 MiB free and shared cache permissions still unresolved. | Use exact-head CI; retry locally when isolated cache space is available |
| B-10 | VoiceLocal icon build | XcodeGen and catalog dimension checks passed on source 99ac705. Local app build was not attempted with 339 MiB free and shared cache permissions unresolved. | Use exact-head CI; retry locally when isolated cache space is available |
| B-11 | StageCue icon build | XcodeGen and catalog dimension checks passed on source 4bc3aa6. Local app build was not attempted with 355 MiB free and shared cache permissions unresolved. | Use exact-head CI; retry locally when isolated cache space is available |
| B-12 | LegalBinder icon build | XcodeGen and catalog dimension checks passed on source cf9253e. Local app build was not attempted with 349 MiB free and shared cache permissions unresolved. | Use exact-head CI; retry locally when isolated cache space is available |
| B-13 | PrintPreflight icon build | XcodeGen and catalog dimension checks passed on source c184f06. Local app build was not attempted with 349 MiB free and shared cache permissions unresolved. | Use exact-head CI; retry locally when isolated cache space is available |
| B-14 | PrivateScribe icon build | XcodeGen and catalog dimension checks passed on source a871ebc. Local app build was not attempted with 333 MiB free and shared cache permissions unresolved. | Use exact-head CI; retry locally when isolated cache space is available |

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

All QA workstreams remain at their prior evidence-backed status. [QA-RUBRIC.md](../QA-RUBRIC.md) and [qa/rubric.json](../../qa/rubric.json) define 26 required checks per commercial app, preserving the 15 original gates. A candidate-specific QA JSON and review report are generated/validated by scripts/qa.py. Native UI runner covers the app inventory including Reference, while Maestro covers only the local synthetic web report. PORT-QA-01: the QA framework is integrated on the PR branch; local validator tests passed 10/10. Exact-head Release QA `47669135410` passed validator/catalog checks; native UI and Maestro were skipped. Candidate-specific regressions and release evidence remain pending. Do not mark app QA verified from framework installation.

## App Store Connect API handoff

Apple's [Apps API](https://developer.apple.com/documentation/appstoreconnectapi/apps) says new app records are created on the website; the 15 existing draft records already satisfy that step. The API supports app versions, metadata and pricing. Apple's [Build Uploads API](https://developer.apple.com/documentation/appstoreconnectapi/build-uploads) documents buildUploads/buildUploadFiles operations; Xcode and Transporter are also supported binary upload paths. API requests require JWTs signed with an App Store Connect key; the Issuer ID is required.

No Issuer ID is configured, no signed Mac App Store identity/profile was found, and no signed builds have been uploaded. Browser automation is unavailable while the TinyFish wallet is negative; the direct Browser context was not exposed by Node REPL.
