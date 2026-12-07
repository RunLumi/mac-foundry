# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-07)

- `origin/main` remains `e6f34b7428c28530cf338db4ed447f8d81186cc8`. PR #5 is open/draft and unmerged; source-bearing head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` is cleanly mergeable. Mac Foundry run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) passed shared package tests, smoke build, all 15 app builds and app-specific unit tests. Release QA run [47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed validator/catalog checks and skipped native UI and Maestro.
- A documentation-only commit `1287b86` then triggered smoke run `47685722257` and Release QA `47685722226`; both failed before any job step, returned no logs, and repeated with the same empty-step result when rerun. No app source changed after the passing `b6dcd3a` CI. The last readback on `1287b86` reported `mergeable_state=unstable`; this does not establish an app regression.
- The latest PR head is documentation-only commit `740166de3ce6d5bfb3726df42f7a5067808fcce2` (`[skip ci]`); GitHub reports the PR open/draft and cleanly mergeable, with zero check runs and no workflow runs for this SHA. The source-bearing app tree remains the previously tested `b6dcd3a`.
- Earlier manual native run [47673860709](https://github.com/RunLumi/mac-foundry/actions/runs/47673860709) on head `cb2cafc` failed four targets: PhotoTidy and Reclaim did not show the selected synthetic folder; ClipFlow's visible-label selector missed its toggle; QuietWeb exited before a window appeared (app state 1). Corrected picker focus, ClipFlow accessibility ID and crash-report capture are now on PR source `05995a5`, but no native rerun has executed.
- PR #5 now includes the five scoped app slices previously tracked on local source `c1974d8` (PhotoTidy cleanup safety, Reclaim allocation disclosure, VoiceLocal long-recording, ScreenText OCR fixture coverage and WorkspaceFlow icon) plus native QA corrections. The shared-main checkout remains untouched.
- Local VoiceLocal P2 hardening in commit `e53821a` is not on the remote. CLI tests pass 9/9; an ad-hoc-signed Xcode 27.2 XCTest run passes 12/12 with no skips, and app/test bundles pass strict signature verification. It uses synthetic audio only; real speech, locales, sleep behavior and recovery remain open. Hosted `b6dcd3a` validates only the pre-P2 10-test baseline. A live window was listed, but screenshot capture failed, so no visual pass is claimed.
- Local source commit `dd4fe89` fixes ZIP writer/extractor filename-rule mismatch and ClipFlow clipboard failure recovery. The full Swift package suite passes 34/34; ArchiveFlow ad-hoc Debug build passes; ClipFlow ad-hoc Xcode tests pass 7/7. These local changes are not on the remote PR head. ClipFlow tests simulate pasteboard ownership races; no live system pasteboard/visual gate is claimed.
- Local CutFast source `8132b3a` adds synthetic MOV/MP4 trim tests and fails closed when a source audio track is absent from output. Xcode 27.2 tests pass 11/11; full Swift tests pass 34/34 and the separate Debug app build passes. Only synthetic H.264/audio is covered; real-media fidelity, keyframe variants and visual review remain open.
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
| PORT-INTEGRATION-03 | Codex | `foundry/utility-feature-completion` · PR #5 | P | Current remote head `740166d` is docs-only and has zero checks (`[skip ci]`). Source head `b6dcd3a` passed all 15 app builds/tests and QA validator; docs-only `1287b86` had two no-step failures with unavailable logs. Local VoiceLocal P2, ArchiveFlow/ClipFlow fixes `dd4fe89`, and CutFast media tests `8132b3a` pass local checks but are unpushed. | Preserve draft; keep manual Native UI, visual, live-pasteboard and real-media gates open; exact-source hosted validation only after authorized publication |
| PORT-NATIVE-UI-02 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Manual run `47673860709` failed PhotoTidy/Reclaim folder selection, ClipFlow selector and QuietWeb launch. The corrections are on PR source `05995a5`; manual native UI is still skipped on PR runs. | Obtain a native UI rerun on `b6dcd3a`; inspect QuietWeb crash report and retain all assertions |
| PORT-VOICELOCAL-CI-01 | Codex | PR #5 · source `b6dcd3a` | V | Run `47681241468` exposed Swift 6 non-Sendable track results. The fix keeps AVAssetTrack values inside the callback and returns Bool; local Xcode 27.2 build and tests pass 10/10, and exact-head Xcode 16.4 run `47682942404` passed all app builds and app-specific tests. | Continue VoiceLocal's remaining domain, privacy and runtime gates |
| AF-CORE-01 | Codex | local source `dd4fe89` | V | Writer and extractor share safe filename validation and NFC/case collision keys; hidden, colon, control, path and over-255-byte names fail; 255-byte filename round-trips. Full Swift suite passes 34/34 and ArchiveFlow ad-hoc Debug build passes. | Validate the exact source on hosted Xcode 16.4 and review the actual archive workflow; release gates remain open |
| CF-CORE-01 | Codex | local source `dd4fe89` | P | Copy-back declares text type before writing; a failed write restores prior plain text only if change count shows no competing owner. ClipFlow Xcode tests pass 7/7, including both failure races; app/test signatures verify. Fake pasteboard only. | Verify real pasteboard behavior and menu-bar workflow on a disposable QA session; leave visual/accessibility gates open |
| CT-CORE-01 | Codex | local source `8132b3a` | V | Synthetic H.264/WAV source exports selected ranges to MOV and MP4; tests verify 2-second requested duration within 0.5s, video/audio tracks, decoded frame/sample, unchanged input and existing-destination refusal. Xcode 11/11, shared Swift 34/34, standalone app build pass. | Validate supported real-media/keyframe cases and signed sandbox export; no frame-accuracy claim |
| AF-ICON-01 | Codex | PR #5 · source `347d445` | P | Three concepts, 1024 px master, renderer and ten AppIcon assets; exact-host CI `47682942404` passed app build/tests. Finder/Dock/system appearances and independent review remain open. | Review actual system surfaces and appearance variants |
| PT-ICON-01 | Codex | PR #5 · source `349761e` | P | Three concepts, selected two-frame master and ten catalog sizes. CI `47682942404` passed the app build/test target. Actual Finder/Dock and icon review remain open. | Review Finder/Dock/appearance variants and independent design review |
| RC-ICON-01 | Codex | PR #5 · source `1ff9d40` | P | Three concepts, measured-platter master and ten AppIcon files. CI `47682942404` passed the app build/test target; system icon review remains open. | Review Finder/Dock/appearance variants |
| SR-ICON-01 | Codex | PR #5 · source `153c1e8` | P | Three concepts, text-free document motif and ten catalog assets. CI `47682942404` passed the app build/test target; system icon review remains open. | Review Finder/Dock/appearance variants |
| CL-ICON-01 | Codex | PR #5 · source `d047392` | P | Three concepts, clipped-text motif and ten AppIcon assets. CI `47682942404` passed the app build/test target. Finder/Dock/system review remains open. | Review the icon in system surfaces and appearances |
| QW-ICON-01 | Codex | PR #5 · source `4b5070b` | P | Three concepts, quiet-shelf master and ten AppIcon assets. CI `47682942404` passed the host/extension build/test targets; signed Safari enforcement and icon appearance review remain open. | Verify signed Safari behavior and system icon appearance |
| ST-ICON-01 | Codex | PR #5 · source `aec586c` | P | Three silhouettes, ten AppIcon files and preview tests 2/2 pass; CI `47682942404` passed current ScreenText app/tests. OCR fixture accuracy does not establish field accuracy. System appearance and independent icon review remain open. | Review Finder/Dock/system icon surfaces and broader OCR corpus |
| WF-ICON-02 | Codex | PR #5 · source `3142250`/`1b389af` | P | Three concepts, arranged-window master, editable renderer and ten AppIcon assets. CI `47682942404` passed the WorkspaceFlow build/test target. Mac App Store eligibility remains blocked by cross-app AX; system icon review remains open. | Review icon surfaces; resolve the separate distribution route blocker |
| RC-CORE-03 | Codex | PR #5 · latest source `b6dcd3a` | I | Logical/allocated values and sparse/shared/unknown states are distinct. CLI harness passed 7/7; exact-head CI `47682942404` passed Reclaim's app-specific test target. No recoverable-space claim; representative full-volume validation and release gates remain open. | Validate aggregate/unknown-allocation UI and real large scopes |
| PT-CORE-03 | Codex | PR #5 · latest source `b6dcd3a` | I | Cleanup preserves another copy, rechecks both paths inside coordination and rejects parent-link swaps. Xcode tests passed 11/11 locally and exact-head CI `47682942404` passed app tests. Actual Finder Trash/restore remains untested. | Validate system Trash and restore using a synthetic fixture only |
| VL-CORE-03 | Codex | local commit `e53821a` | I | Adds streaming SHA-256 source checks, metadata checks between segments, playback cleanup on decode failure/sleep and tone-coded boundary assertions. CLI suite 9/9; ad-hoc-signed Xcode 27.2 XCTest 12/12; app/test bundle signature checks pass. Synthetic audio only; screenshot capture failed and speech/device behavior remain unknown. Hosted `b6dcd3a` tests predate P2. | Obtain a visual review and exact-source hosted run; validate actual locales/audio and interruption recovery |
| ST-CORE-02 | Codex | PR #5 · source `c1974d8` | I | Xcode tests passed 7/7; generated English screenshots met the fixture CER bound including EXIF orientation. Exact-head CI `47682942404` passed ScreenText app tests. This does not establish real-world or multilingual accuracy. | Evaluate a labeled screenshot corpus and validate locales/capture workflow |
| CT-ICON-01 | Codex | PR #5 · source `6afc192` | P | Three silhouettes, bracketed-frame master and ten AppIcon files; CI `47682942404` passed the CutFast app build/test target. System appearance and human icon review remain open. | Review Finder/Dock/system surfaces |
| VL-ICON-01 | Codex | PR #5 · source `99ac705` | P | Three silhouettes, Wave to lines master and ten AppIcon files; CI `47682942404` passed VoiceLocal build/tests at source `b6dcd3a`. System appearance and human icon review remain open. | Review Finder/Dock/system surfaces |
| STG-ICON-01 | Codex | PR #5 · source `4bc3aa6` | P | Three silhouettes, Aperture and time arc master and ten AppIcon files; CI `47682942404` passed the StageCue build/test target. System appearance and human review remain open. | Review Finder/Dock/system surfaces |
| LB-ICON-01 | Codex | PR #5 · source `cf9253e` | P | Three concepts, indexed-exhibit master and ten AppIcon files; CI `47682942404` passed the LegalBinder build/test target. System appearance and human review remain open. | Review Finder/Dock/system surfaces |
| PP-ICON-01 | Codex | PR #5 · source `c184f06` | P | Three concepts, registration-page master and ten AppIcon files; CI `47682942404` passed the PrintPreflight build/test target. System appearance and human review remain open. | Review Finder/Dock/system surfaces |
| PS-ICON-01 | Codex | PR #5 · source `a871ebc` | P | Three concepts, Trace to note marks master and ten AppIcon files; CI `47682942404` passed the PrivateScribe build/test target. System appearance and human review remain open. | Review Finder/Dock/system surfaces |
| SR-CORE-02 | Codex | PR #5 · source `03b4af8` | I | Native AVKit preview uses a 0700 temporary directory; lifecycle cleanup tests pass. Latest ShareReady app suite passes 7/7, including the output fixture. Real AVPlayer/audio behavior, perceptual fidelity and force-quit recovery remain open. | Review preview playback/audio on a Mac and test interruption recovery |
| SR-CORE-03 | Codex | PR #5 · source `43dafd8` | V | Synthetic H.264/MOV plus WAV output fixture passes video-frame decode, audio-sample decode, duration, 2 MB ceiling and unchanged source-hash assertions. This is fixture evidence only, not perceptual or broad-codec acceptance. | Broaden codec and fidelity review; test live playback and cancellation |

## Blockers / decisions

| ID | Affected scope | Condition / evidence | Next action |
|---|---|---|---|
| B-01 | All ten QA/release | Native signed runtime/design/accessibility evidence not recorded | Obtain a valid signing path and capture exact-build evidence; continue independent work |
| B-02 | WorkspaceFlow Mac App Store | Current core calls AXUIElement APIs to read/set other apps’ window frames; Mac App Store apps must be sandboxed. Apple DTS says Accessibility APIs cannot be used from sandboxed macOS apps and recommends direct distribution for window managers. This is a technical blocker; App Review policy exception not established. | Test a sandbox-compatible redesign or decide to hold this app out of the Mac App Store; do not submit current implementation |
| B-03 | QW-CORE, QW-QA | Signed Safari extension enforcement not established | Test actual extension enable/disable/rule behavior on Mac |
| B-04 | PR #5 integration | Remote head `740166d` is open/draft, cleanly mergeable, and has no checks because the docs commit includes `[skip ci]`. Source head `b6dcd3a` passed all app builds/tests and validator; docs-only `1287b86` workflows failed before steps with no logs. Local VoiceLocal P2 plus ArchiveFlow/ClipFlow `dd4fe89` and CutFast `8132b3a` pass local checks but are unpushed. | Preserve the draft; keep local evidence exact and do not publish until authorized |
| B-05 | All fifteen STORE/QA | Last ASC readback (2026-12-06) was 15 `0.1.0` drafts with URLs and no builds/submissions; current state not reread. All 14 commercial apps have icon source on PR; listing copy, screenshots, pricing, privacy declarations, signing and candidate-specific gates remain. Reference is internal-only. | Complete accurate listings/assets and establish a valid signing path; keep records unsubmitted |
| B-06 | ShareReady video | Synthetic H.264/WAV output fixture passes track, decode-sample, duration, byte-ceiling and source-hash checks. Live playback/audio, perceptual fidelity, broad codec coverage and force-quit cleanup remain unknown | Review the real preview/audio path and test interruption recovery |
| B-07 | App Store Connect API uploads | Four available key/JWT probes returned HTTP 401; no Issuer ID or valid Mac App Store signing identity/profile is configured. TinyFish wallet is `-$2.632`, its ASC profiles report no sign-in, and Node REPL exposes no Chrome handle. | Provide Issuer ID only or restore authenticated Browser/API access; never request private-key contents. Establish signed archives and app gates before upload |
| B-08 | ScreenText visual acceptance | Unsigned build, two preview tests, ten compiled AppIcon renditions and packaged icon inspection pass locally. Finder/Dock/system appearance and independent review remain unknown | Review the app icon in system surfaces before marking ICON verified |
| B-15 | ScreenText OCR acceptance | Synthetic Xcode suite passes 7/7, including ≤10% CER for generated English upright/EXIF images. One high-contrast fixture does not establish real-world or multilingual accuracy. | Evaluate a labeled screenshot corpus and validate supported locales and capture workflow |
| B-16 | PhotoTidy Finder Trash | All 11 Xcode cleanup tests pass, including the production coordinator with an isolated test mover. Actual `FileManager.trashItem`, restore behavior and Finder presentation are unverified. | Exercise only a synthetic fixture through Trash and restore it; do not touch user photos |
| B-17 | PR #5 Native UI CI | Manual run `47673860709` on `cb2cafc` failed four targets; logs identify picker-path selection, ClipFlow's label selector and QuietWeb exiting with app state 1. Corrections are on `05995a5`; PR QA `47682942412` skipped native UI. The local gh CLI token is invalid and connected GitHub tools expose no workflow-dispatch call. | Obtain a manual native run on `b6dcd3a` through authenticated Browser/Actions access; inspect crash data before updating any gate |
| B-18 | VoiceLocal P2 hosted and visual validation | Local `e53821a` passes CLI 9/9 and ad-hoc-signed Xcode 27.2 XCTest 12/12; strict signature checks pass. Hosted `b6dcd3a` predates P2. Window listed but screenshot capture failed, and real speech/device behavior is unknown. | Obtain a visual review and exact-source hosted run; test speech/device gates on supported hardware |
| B-20 | GitHub Actions runner | Docs-only PR commit `1287b86` produced smoke run `47685722257` and QA run `47685722226`, both failed before steps; job logs returned 404 and reruns repeated the empty-step result. Latest docs-only `740166d` includes `[skip ci]` and has no checks. Source head `b6dcd3a` passed app builds/tests. | Obtain a normal Actions run for the current source/docs tree; keep the empty-step issue separate from app-code regressions |
| B-21 | ClipFlow system pasteboard verification | App tests pass 7/7 with fake ownership races; live NSPasteboard handoff and non-text-format recovery are not tested. | Validate the system adapter in an isolated QA setup without customer clipboard data |
| B-22 | CutFast real-media acceptance | Synthetic H.264/WAV MOV/MP4 cases pass 11/11, but broad codec/keyframe behavior, live playback and visual fidelity are untested. | Validate a representative authorized codec corpus on supported Macs; keep frame-accuracy claims limited |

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

All app QA workstreams remain unverified. [QA-RUBRIC.md](../QA-RUBRIC.md) and [qa/rubric.json](../../qa/rubric.json) define 26 required checks per commercial app, preserving the 15 original gates. A candidate-specific QA JSON and review report are generated/validated by scripts/qa.py. Native UI runner covers all apps including Reference; Maestro covers only the synthetic web report. Release QA run `47682942412` passed validator/catalog checks but skipped Native UI/Maestro. Manual Native UI run `47673860709` on `cb2cafc` failed four targets; corrections are on PR source `05995a5` but have not had a native rerun. Exact-source Mac Foundry CI `47682942404` on `b6dcd3a` passed shared tests, smoke build, all 15 app builds and app-specific unit tests. Docs-only `1287b86` then produced no-step Actions failures; latest PR docs head `740166d` has no checks due `[skip ci]`. Local VoiceLocal P2 `e53821a` passes 12/12 ad-hoc-signed XCTest cases; local ArchiveFlow/ClipFlow source `dd4fe89` passes 34 shared Swift tests, ArchiveFlow build and ClipFlow 7/7 Xcode tests; CutFast source `8132b3a` passes 11/11 Xcode tests, 34 shared Swift tests and app build. These changes are not on hosted CI. VoiceLocal speech/device/visual gates, ClipFlow live pasteboard/visual gates and CutFast real-media/UI gates remain open. These engineering checks do not pass candidate-specific release gates.

## App Store Connect API handoff

Apple's [Apps API](https://developer.apple.com/documentation/appstoreconnectapi/apps) says new app records are created on the website; the 15 existing draft records already satisfy that step. The API supports app versions, metadata and pricing. Apple's [Build Uploads API](https://developer.apple.com/documentation/appstoreconnectapi/build-uploads) documents buildUploads/buildUploadFiles operations; Xcode and Transporter are also supported binary upload paths. API requests require JWTs signed with an App Store Connect key; the Issuer ID is required.

Four read-only JWT probes using available local key files returned HTTP 401. No Issuer ID is configured, no valid Mac App Store signing identity/profile was found, and no signed builds have been uploaded. TinyFish wallet is `-$2.632`; its App Store Connect profiles report no signed-in site, and Node REPL exposes no direct Chrome handle. The last ASC readback (2026-12-06) showed 15 `0.1.0` draft records with privacy/support URLs and no builds/submissions; current state has not been reread. No ASC writes occurred. Do not submit an app until it has exact-build hard-gate evidence and a valid signed archive.
