# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-07)

- `origin/main` remains `e6f34b7428c28530cf338db4ed447f8d81186cc8`. PR #5 is open/draft and unmerged at remote head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf`; current `mergeable_state` is clean. Mac Foundry run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) passed shared package tests, smoke build and all 15 app builds; app-specific unit tests passed. Release QA run [47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed validator/catalog checks and skipped native UI and Maestro.
- Earlier manual native run [47673860709](https://github.com/RunLumi/mac-foundry/actions/runs/47673860709) on head `cb2cafc` failed four targets: PhotoTidy and Reclaim did not show the selected synthetic folder; ClipFlow's visible-label selector missed its toggle; QuietWeb exited before a window appeared (app state 1). Corrected picker focus, ClipFlow accessibility ID and crash-report capture are now on PR source `05995a5`, but no native rerun has executed.
- PR #5 now includes the five scoped app slices previously tracked on local source `c1974d8` (PhotoTidy cleanup safety, Reclaim allocation disclosure, VoiceLocal long-recording, ScreenText OCR fixture coverage and WorkspaceFlow icon) plus native QA corrections. The shared-main checkout remains untouched.
- Local VoiceLocal hardening at merge `58f7412` is not on the remote yet. It passes 9/9 CLI tests and local Xcode 27 `build-for-testing`; hosted b6dcd3a validates the earlier 10-test baseline.
- Local verification: `swift test --scratch-path /private/tmp/mac-foundry-pr5-swift-scratch` passed 32 tests; QA validator unit tests passed 10/10; catalog lists 14 commercial apps plus smoke-only Reference. ClipFlow unsigned Debug build passed and its app XCTest passed 5/5. VoiceLocal source `b6dcd3a` builds locally with Xcode 27.2 and its synthetic app XCTest passed 10/10. These results do not pass any release gate.
- All 14 commercial apps now have icon source on the PR, including WorkspaceFlow. Actual system-surface icon review, signed builds, listing screenshots/copy/pricing, localization, accessibility and app-specific hard gates remain open. WorkspaceFlow's current cross-app AXUIElement workflow remains blocked for the Mac App Store route.
- Last App Store Connect readback was 2026-12-06: 15 macOS `0.1.0` draft records, privacy/support URLs set, no uploaded builds or submissions; current state was not reread. Four read-only API-key JWT probes returned HTTP 401; no Issuer ID or valid Mac App Store signing identity/profile is configured. TinyFish wallet is `-$2.632`; its App Store Connect profiles report no sign-in, and the local Node REPL exposes no Chrome handle. No ASC writes occurred.
- CI build/test results establish compile and synthetic-test evidence only. No app is release-ready or submitted.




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

Lead work is tracked below. Five scoped workstreams were developed in separate worktrees; the lead owns integration and this ledger. Preserve unrelated changes and validate the integrated source before handoff.

| Task ID | Owner | Branch/worktree | Status | Acceptance / evidence | Next action / last checkpoint |
|---|---|---|---|---|---|
| PORT-INTEGRATION-03 | Codex | `foundry/utility-feature-completion` · local merge `58f7412` | P | Remote head `b6dcd3a` passed shared tests, all 15 app builds and app-specific Xcode tests; validator passed. Local VoiceLocal P2 changes pass CLI 9/9 and Xcode 27 build-for-testing, but are not on the remote head. | Push local VoiceLocal hardening without force and poll exact-head Xcode 16.4 checks; keep PR draft |
| PORT-NATIVE-UI-02 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Manual run `47673860709` failed PhotoTidy/Reclaim folder selection, ClipFlow selector and QuietWeb launch. The corrections are on PR source `05995a5`; manual native UI is still skipped on PR runs. | Obtain a native UI rerun on `b6dcd3a`; inspect QuietWeb crash report and retain all assertions |
| PORT-VOICELOCAL-CI-01 | Codex | PR #5 · source `b6dcd3a` | V | Run `47681241468` exposed Swift 6 non-Sendable track results. The fix keeps AVAssetTrack values inside the callback and returns Bool; local Xcode 27.2 build and tests pass 10/10, and exact-head Xcode 16.4 run `47682942404` passed all app builds and app-specific tests. | Continue VoiceLocal's remaining domain, privacy and runtime gates |
| AF-ICON-01 | Codex | PR #5 · source `347d445` | P | Three concepts, 1024 px master, renderer, ten AppIcon files, successful unsigned build and packaged 256 px icon review. Finder/Dock/system appearance and independent review remain open. | Review Finder/Dock and appearance variants; do not mark verified until evidence exists |
| PT-ICON-01 | Codex | PR #5 · source `349761e` | P | Three PhotoTidy concepts, selected two-frame master and ten catalog sizes. Unsigned build and packaged icon review passed; exact evidence is in the PR branch. Hosted validation is pending. | Poll current PR CI; review Finder/Dock/appearance variants |
| RC-ICON-01 | Codex | PR #5 · source `1ff9d40` | P | Three Reclaim concepts, selected measured-platter icon and ten AppIcon files. Unsigned build passed; `Assets.car` has ten renditions and packaged `AppIcon.icns` was inspected. Exact evidence is in the PR branch. | Review Finder/Dock/appearance variants |
| SR-ICON-01 | Codex | PR #5 · source `153c1e8` | P | Three ShareReady concepts and selected text-free document with inward arrows. Shared exporter produced ten catalog assets; unsigned build passed and packaged AppIcon.icns was inspected. Exact evidence is in the PR branch. | Review Finder/Dock/appearance variants |
| CL-ICON-01 | Codex | `codex/pr5-share-ready` · source `d047392` | P | Three concepts, selected clipped-text slips, ten AppIcon renditions, unsigned build and packaged icon inspection are recorded. Finder/Dock/system appearance and independent review remain open. | Push with integration checkpoint; review app icon in system surfaces |
| QW-ICON-01 | Codex | `codex/pr5-share-ready` · source `4b5070b` | P | Three concepts, selected quiet-shelf icon, ten AppIcon renditions and unsigned host/extension build are recorded. Signed Safari enforcement and icon appearance review remain open. | Push with integration checkpoint; verify signed Safari behavior and system icon appearance |
| ST-ICON-01 | Codex | PR #5 source `aec586c` · tested at `c452c87` | P | Three concepts, ten AppIcon files, unsigned build and preview tests 2/2 pass. Xcode compiled ten renditions; packaged icon inspected at 256/32 px. | Review Finder/Dock/system appearance and independent design; keep app UI review open |
| WF-ICON-02 | Codex | local source `3142250`/`1b389af` | P | Three concepts, selected arranged-window master, editable renderer, ten AppIcon images and size board are integrated; XcodeGen/catalog validation passed. No app build or system-surface review yet. | Build unsigned, inspect packaged icon, then review Finder/Dock and appearance variants |
| RC-CORE-03 | Codex | local source `d22bd1f`/`f6ce476` | I | Logical/allocated values and sparse/shared/unknown states are distinct. CLI harness passed 7/7; unsigned Xcode app build passed. Xcode host stayed in dyld before XCTest, so target tests remain unverified. No recoverable-space claim. | Run app tests where XCTest launches; inspect aggregate and unknown-allocation UI states |
| PT-CORE-03 | Codex | local source `c8e0c4a` | I | Cleanup keeps another unchanged copy read-coordinated, rechecks both paths inside coordination, and rejects a parent-link swap. Xcode tests pass 11/11; production coordinator uses a temporary mover. Actual Finder Trash remains untested. | Validate system Trash and restore using a synthetic fixture; review failure and recovery UI |
| VL-CORE-03 | Codex | local merge `58f7412` | I | Adds streaming SHA-256 at start/resume, fresh metadata checks between segments, decode-error/system-sleep cleanup and tone-coded chunk boundaries. CLI tests pass 9/9; Xcode 27 build-for-testing passes. Hosted b6dcd3a suite passed 10/10 before these P2 changes. | Push and verify the P2 changes in exact-head CI; validate actual speech, locales and device playback |
| ST-CORE-02 | Codex | local source `f7327bf`/`a671ff9` | I | Xcode tests pass 7/7. Two generated high-contrast English screenshots met ≤10% CER; EXIF orientation, malformed/unsupported inputs and previews passed. This does not establish field accuracy or multilingual performance. | Measure against labeled real screenshots and validate additional locales, capture shortcuts and UI |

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
| B-04 | PR #5 integration | Remote head `b6dcd3a` is open/draft and cleanly mergeable. Hosted smoke `47682942404` and validator `47682942412` passed; Native UI/Maestro skipped. Local VoiceLocal P2 changes are not on the PR yet. | Push local safeguards without force and poll exact-head checks; do not merge or release |
| B-05 | All fifteen STORE/QA | Last ASC readback (2026-12-06) was 15 `0.1.0` drafts with URLs and no builds/submissions; current state not reread. All 14 commercial apps have icon source on PR; listing copy, screenshots, pricing, privacy declarations, signing and candidate-specific gates remain. Reference is internal-only. | Complete accurate listings/assets and establish a valid signing path; keep records unsubmitted |
| B-06 | ShareReady video | Synthetic H.264/WAV output fixture passes track, decode-sample, duration, byte-ceiling and source-hash checks. Live playback/audio, perceptual fidelity, broad codec coverage and force-quit cleanup remain unknown | Review the real preview/audio path and test interruption recovery |
| B-07 | App Store Connect API uploads | Four available key/JWT probes returned HTTP 401; no Issuer ID or valid Mac App Store signing identity/profile is configured. TinyFish wallet is `-$2.632`, its ASC profiles report no sign-in, and Node REPL exposes no Chrome handle. | Provide Issuer ID only or restore authenticated Browser/API access; never request private-key contents. Establish signed archives and app gates before upload |
| B-08 | ScreenText visual acceptance | Unsigned build, two preview tests, ten compiled AppIcon renditions and packaged icon inspection pass locally. Finder/Dock/system appearance and independent review remain unknown | Review the app icon in system surfaces before marking ICON verified |
| B-15 | ScreenText OCR acceptance | Synthetic Xcode suite passes 7/7, including ≤10% CER for generated English upright/EXIF images. One high-contrast fixture does not establish real-world or multilingual accuracy. | Evaluate a labeled screenshot corpus and validate supported locales and capture workflow |
| B-16 | PhotoTidy Finder Trash | All 11 Xcode cleanup tests pass, including the production coordinator with an isolated test mover. Actual `FileManager.trashItem`, restore behavior and Finder presentation are unverified. | Exercise only a synthetic fixture through Trash and restore it; do not touch user photos |
| B-17 | PR #5 Native UI QA | Manual run `47673860709` on `cb2cafc` failed PhotoTidy/Reclaim synthetic-folder selection, ClipFlow primary selector and QuietWeb launch (app state 1). Commit `05995a5` added path-field diagnostics, a ClipFlow accessibility ID and crash capture; no manual rerun exists. The push-triggered b6 run skipped Native UI. | Run manual UI checks on current head in a disposable QA session and inspect crash artifacts before sign-off |
| B-18 | VoiceLocal local test host | Local app-host tests stall in dyld before XCTest. Hosted b6dcd3a Xcode suite passed 10/10; local P2 source passes CLI 9/9 and Xcode 27 build-for-testing only. | Push P2 changes and require exact-head hosted tests before closing this item |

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

All app QA workstreams remain unverified. [QA-RUBRIC.md](../QA-RUBRIC.md) and [qa/rubric.json](../../qa/rubric.json) define 26 required checks per commercial app, preserving the 15 original gates. A candidate-specific QA JSON and review report are generated/validated by scripts/qa.py. Native UI runner covers all apps including Reference; Maestro covers only the synthetic web report. Current Release QA run `47682942412` passed validator/catalog checks but skipped Native UI and Maestro. Manual Native UI run `47673860709` on `cb2cafc` failed four targets. Corrective QA source `05995a5` is on PR #5; no native rerun has run. Exact-head app build run `47682942404` passed all 15 app builds; app-specific unit tests passed at exact head `b6dcd3a`. Local shared `swift test` passed 32 tests; ClipFlow app tests passed 5/5; VoiceLocal app tests passed 10/10 on `b6dcd3a`. None of this passes release gates or establishes release readiness.

## App Store Connect API handoff

Apple's [Apps API](https://developer.apple.com/documentation/appstoreconnectapi/apps) says new app records are created on the website; the 15 existing draft records already satisfy that step. The API supports app versions, metadata and pricing. Apple's [Build Uploads API](https://developer.apple.com/documentation/appstoreconnectapi/build-uploads) documents buildUploads/buildUploadFiles operations; Xcode and Transporter are also supported binary upload paths. API requests require JWTs signed with an App Store Connect key; the Issuer ID is required.

Four read-only JWT probes using available local key files returned HTTP 401. No Issuer ID is configured, no valid Mac App Store signing identity/profile was found, and no signed builds have been uploaded. TinyFish wallet is `-$2.632`; its App Store Connect profiles report no signed-in site, and Node REPL exposes no direct Chrome handle. The last ASC readback (2026-12-06) showed 15 `0.1.0` draft records with privacy/support URLs and no builds/submissions; current state has not been reread. No ASC writes occurred. Do not submit an app until it has exact-build hard-gate evidence and a valid signed archive.
