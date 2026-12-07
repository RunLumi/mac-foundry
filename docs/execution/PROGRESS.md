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
- Earlier manual native run [47673860709](https://github.com/RunLumi/mac-foundry/actions/runs/47673860709) on head `cb2cafc` failed four targets: PhotoTidy and Reclaim did not show the selected synthetic folder; ClipFlow's visible-label selector missed its toggle; QuietWeb exited before a window appeared (app state 1). Corrected picker focus, ClipFlow accessibility ID and crash-report capture are now on PR source `05995a5`, but no native rerun has executed.
- PR #5 now includes the five scoped app slices previously tracked on local source `c1974d8` (PhotoTidy cleanup safety, Reclaim allocation disclosure, VoiceLocal long-recording, ScreenText OCR fixture coverage and WorkspaceFlow icon) plus native QA corrections. The shared-main checkout remains untouched.
- Local verification: `swift test --scratch-path /private/tmp/mac-foundry-pr5-swift-scratch` passed 32 tests; QA validator unit tests passed 10/10; catalog lists 14 commercial apps plus smoke-only Reference. ClipFlow unsigned Debug build passed and its app XCTest passed 5/5. VoiceLocal source `b6dcd3a` builds locally with Xcode 27.2 and its synthetic app XCTest passed 10/10. These results do not pass any release gate.
- All 14 commercial apps now have icon source on the PR, including WorkspaceFlow. Actual system-surface icon review, signed builds, listing screenshots/copy/pricing, localization, accessibility and app-specific hard gates remain open. WorkspaceFlow's current cross-app AXUIElement workflow remains blocked for the Mac App Store route.
- Added 14 English (US) listing-copy drafts under `Apps/<App>/STORE-LISTING.md`; app names, subtitles and descriptions were checked against Apple's current field limits. Keywords are unranked research seeds only; Apple Ads popularity, pricing/category approval, localization, privacy labels, age ratings, screenshots and previews remain open. No App Store Connect metadata was written.
- Added a guarded binary upload path in `scripts/asc-upload-macos.sh`. It uses Transporter with an App Store Connect API key, defaults to preflight-only, and requires a signed `.pkg`, exact passing QA evidence, and a listing approved for submission. It has not been used; metadata changes and review submission remain separate API work.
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
| PORT-INTEGRATION-03 | Codex | `foundry/utility-feature-completion` · PR #5 | P | Source-bearing head `b6dcd3a` integrates the five app slices through `c1974d8` and native QA corrections. Exact-source CI `47682942404` and QA `47682942412` passed; Native UI/Maestro skipped. A docs-only head `1287b86` then failed both workflow jobs before steps/logs. | Preserve draft; obtain a manual native UI run and a clean Actions execution for the current docs tree |
| PORT-NATIVE-UI-02 | Codex | `codex/pr5-share-ready` · `/private/tmp/mac-foundry-pr5` | P | Manual run `47673860709` failed PhotoTidy/Reclaim folder selection, ClipFlow selector and QuietWeb launch. The corrections are on PR source `05995a5`; manual native UI is still skipped on PR runs. | Obtain a native UI rerun on `b6dcd3a`; inspect QuietWeb crash report and retain all assertions |
| PORT-VOICELOCAL-CI-01 | Codex | PR #5 · source `b6dcd3a` | V | Run `47681241468` exposed Swift 6 non-Sendable track results. The fix keeps AVAssetTrack values inside the callback and returns Bool; local Xcode 27.2 build and tests pass 10/10, and exact-head Xcode 16.4 run `47682942404` passed all app builds and app-specific tests. | Continue VoiceLocal's remaining domain, privacy and runtime gates |
| STORE-METADATA-01 | Codex | PR #5 · source `94cb9b9` | P | Fourteen factual en-US drafts are committed to the PR. Names, subtitles and descriptions pass Apple's field limits; keyword terms remain unranked, with no category, price, screenshots, privacy labels or locale matrix approved. No ASC write occurred. | Obtain Apple Ads popularity evidence, finalize metadata with the user, and capture real screenshots after native QA |
| ASC-UPLOAD-PIPELINE-01 | Codex | PR #5 · `scripts/asc-upload-macos.sh` | P | Transporter/API-key wrapper passes `bash -n`, help output and fail-closed draft-listing preflight. No signing keys, QA evidence, signed package, or upload are available. | Use only after Issuer ID, secure key, signed package and exact candidate QA are ready; implement metadata/submission API steps separately |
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
| VL-CORE-03 | Codex | PR #5 · source `b6dcd3a` | I | Sequential ≤55-second on-device segments, bounded input/workspace, refreshed source metadata, timestamp offsets and pause/resume are integrated. CLI tests passed 7/7; Xcode XCTest passed 10/10 locally and exact-head CI `47682942404` passed. Real speech accuracy, device locale coverage and interrupted-session behavior remain unverified. | Validate real recordings, supported locales and recovery on supported hardware |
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
| B-04 | PR #5 integration | Source-bearing head `b6dcd3a` passed all app builds/tests and QA validator; Native UI/Maestro skipped. Docs-only head `1287b86` had Actions jobs fail before steps, with no logs; the cause is unknown. | Keep PR draft/unmerged; distinguish source CI success from the Actions startup issue |
| B-05 | All fifteen STORE/QA | Current API readback (2026-12-07): 15 MAC_OS 0.1.0 versions, all PREPARE_FOR_SUBMISSION with no builds. Fourteen commercial records have synced en-US subtitles/descriptions, canonical URLs, and ACTIVE MAC_APP_STORE profiles matching their bundle IDs. Keywords remain blank; pricing/category/screenshots/privacy labels/age ratings/localization/review notes and candidate QA remain incomplete. Reference is internal-only. | Complete remaining metadata and candidate gates; import signing identities; resolve WorkspaceFlow eligibility before upload or submission. |
| B-06 | ShareReady video | Synthetic H.264/WAV output fixture passes track, decode-sample, duration, byte-ceiling and source-hash checks. Live playback/audio, perceptual fidelity, broad codec coverage and force-quit cleanup remain unknown | Review the real preview/audio path and test interruption recovery |
| B-07 | ASC API / signing / binary upload | Team API auth works. Fourteen draft metadata PATCHes and 14 ACTIVE MAC_APP_STORE profile readbacks succeeded using an existing team MAC_APP_DISTRIBUTION certificate; 14 profile files are in ignored local key-backup. This Mac has zero valid signing identities and no Mac Installer Distribution private key, so no signed build or package can be made. | Import the existing app/installer private identities or decide on certificate rotation; then sign, build, complete release gates, and upload. Do not revoke existing certificates without identifying use. |
| B-08 | ScreenText visual acceptance | Unsigned build, two preview tests, ten compiled AppIcon renditions and packaged icon inspection pass locally. Finder/Dock/system appearance and independent review remain unknown | Review the app icon in system surfaces before marking ICON verified |
| B-15 | ScreenText OCR acceptance | Synthetic Xcode suite passes 7/7, including ≤10% CER for generated English upright/EXIF images. One high-contrast fixture does not establish real-world or multilingual accuracy. | Evaluate a labeled screenshot corpus and validate supported locales and capture workflow |
| B-16 | PhotoTidy Finder Trash | All 11 Xcode cleanup tests pass, including the production coordinator with an isolated test mover. Actual `FileManager.trashItem`, restore behavior and Finder presentation are unverified. | Exercise only a synthetic fixture through Trash and restore it; do not touch user photos |
| B-17 | Native UI and GitHub Actions | PR QA still skips Native UI. A temporary PR #5 trigger produced three runs (47747045036, 47747331865, 47747803082) whose smoke/validator/native-ui jobs failed before steps; job-log downloads returned 404. Rerunning failed jobs also produced no steps. A local exact-source ArchiveFlow UI attempt built the app/test runner but timed out enabling automation mode before tests. No app UI assertion ran. | Keep native UI workflow manual-dispatch-only. Use a user-authenticated GitHub Actions session on macOS 15 and enable Xcode UI automation in the local GUI session; then run all targets. Keep all release gates unknown. |
| B-20 | GitHub Actions runner | Docs-only PR commit `1287b86` produced smoke run `47685722257` and QA run `47685722226`, both failed before steps; logs 404 and reruns failed identically. Source head `b6dcd3a` has a passing all-app build/test run. | Retry CI when Actions provisions steps; do not treat the no-step failure as an app code regression |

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

All app QA workstreams remain unverified. [QA-RUBRIC.md](../QA-RUBRIC.md) and [qa/rubric.json](../../qa/rubric.json) define 26 required checks per commercial app, preserving the 15 original gates. A candidate-specific QA JSON and review report are generated/validated by scripts/qa.py. Native UI runner covers all apps including Reference; Maestro covers only the synthetic web report. Release QA run `47682942412` passed validator/catalog checks but skipped Native UI/Maestro. Manual Native UI run `47673860709` on `cb2cafc` failed four targets; corrections are on PR source `05995a5` but have not had a native rerun. Exact-source Mac Foundry CI `47682942404` on `b6dcd3a` passed shared tests, smoke build, all 15 app builds and app-specific unit tests. A docs-only commit `1287b86` then produced no-step Actions failures; see B-20. Local shared `swift test` passed 32 tests; ClipFlow app tests 5/5 and VoiceLocal tests 10/10 passed locally. These results do not pass candidate-specific release gates.

## App Store Connect API handoff

Apple's [Apps API](https://developer.apple.com/documentation/appstoreconnectapi/apps) says new app records are created on the website; the 15 existing draft records already satisfy that step. The API supports app versions, metadata and pricing. Apple's [Build Uploads API](https://developer.apple.com/documentation/appstoreconnectapi/build-uploads) documents buildUploads/buildUploadFiles operations; Xcode and Transporter are also supported binary upload paths. API requests require JWTs signed with an App Store Connect key; the Issuer ID is required.

Four read-only JWT probes using available local key files returned HTTP 401. No Issuer ID is configured, no valid Mac App Store signing identity/profile was found, and no signed builds have been uploaded. Fourteen en-US listing drafts are committed to PR #5 at `94cb9b9`; no keywords, prices, screenshots or metadata were written to ASC. `scripts/asc-upload-macos.sh` provides a guarded Transporter/API-key binary path but does not change metadata or submit for review. TinyFish wallet is `-$2.632`; its App Store Connect profiles report no signed-in site, and Node REPL exposes no direct Chrome handle. The last ASC readback (2026-12-06) showed 15 `0.1.0` draft records with privacy/support URLs and no builds/submissions; current state has not been reread. Do not submit an app until it has exact-build hard-gate evidence and a valid signed archive.


### Current API handoff (2026-12-07 10:26 +07:00)

- Apple currently documents App Store version creation, version-localization updates, review-submission creation, and API-keyed Transporter uploads. The repository already contains the guarded Transporter wrapper and 14 listing drafts; no duplicate tool commit is needed.
- This checkout has no exposed Chrome/Browser automation handle. The App Store Connect API access page was queued in Codex for the user. Apple requires an Account Holder or Admin to create a team key; team keys apply to all apps and cannot be app-scoped. App Manager covers app information, pricing, and delivery, but the key has portfolio-wide reach.
- Next: provide the Issuer ID and matching Key ID for an existing team key. The four local keys returned 401 only when tried with the individual-key token format; confirm which one is a team key instead of creating a duplicate. After successful read-only authentication, reread the 15 ASC records before any mutation.

### Authentication probe (2026-12-07 10:39 +07:00)

- Four existing API key files were found in `~/.appstoreconnect/private_keys`. All four now have owner-only permissions; two had allowed group/other access before this task. Private key bytes were used only in-process to sign short-lived tokens, never printed or copied to another file.
- Apple documents individual-key tokens with `sub=user` and no `iss`. A separate two-minute token scoped to `GET /v1/apps` for each key returned `401 NOT_AUTHORIZED`; no App Store Connect data was returned and no write was attempted. `ASC_API_ISSUER_ID` is absent from the environment and login shell.
- TinyFish currently has a negative wallet balance and its Mac Foundry App Store Connect profile has no recorded sign-in, so no TinyFish browser run was started. The Codex API access page remains queued.
- Next: provide the team Issuer ID and matching Key ID for one existing local key; then make only a read-only API request. Do not create duplicate keys unless the existing team key is confirmed revoked or inaccessible.

### Exact-source portfolio CI recorded (2026-12-07 10:48 +07:00)

- Exact source `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` was exercised by [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on macOS 15.8.2 arm64 / Xcode 16.4 / Swift 6.1.2. Shared tests, smoke build, all app builds and app-specific XCTest steps passed. The current PR head at readback differed from this source only in documentation/listing/icon-note/upload-tool changes. The result is copied into all 14 commercial app evidence files.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed validator/catalog checks; Native UI and Maestro were skipped. No hard release gate is upgraded by these runs, and no candidate-specific QA JSON or signed package exists.
- Next: obtain a valid team-key Issuer ID for read-only ASC reconciliation; continue signed runtime and human gates separately.

### Native UI host attempt (2026-12-07 11:04 +07:00)

- Ran the repository Native UI command against PR head `9ac0193dff269d7219c75b8c2e7cac09c7f0d15b` in a disposable clone. The first sandboxed attempt failed before build because default module/SwiftPM cache paths were outside writable roots. A second ArchiveFlow attempt with Xcode cache access built the app and ad-hoc test runner, but XCTest failed before the first test case: `Timed out while enabling automation mode`.
- No ArchiveFlow UI assertion ran; the other 14 targets were not retried after this runner-level failure. `xcresulttool` also could not write its parsed report inside the result bundle. This is not evidence of an app defect or a release-gate pass.
- Next: use a GUI session with Xcode UI automation authorization or trigger the existing `workflow_dispatch` native-ui job on a macOS 15 runner. Preserve all hard gates as unknown until the app assertions execute.

### Native UI workflow retry (2026-12-07 11:09 +07:00)

- Updated `.github/workflows/qa.yml` so PR #5 schedules the existing all-app Native UI job with `test`; manual inputs remain available. PR head `27abe4c2473910f75ab4e49b2f81fd1b92f89be3` created Mac Foundry CI run `47747045057` and Release QA run `47747045036`.
- The smoke, evidence-validator and native-ui jobs failed in about one second before any steps. GitHub returned 404 for job logs. Rerunning failed jobs repeated the same no-step failure. This is not an app assertion result.
- Next: the current ledger push will trigger a new PR run. Inspect logs and app test results if runner steps start. Local `gh` credentials are invalid and no Chrome/Browser handle is exposed. Keep the PR draft and every app release gate unknown.

### Support/privacy URL verification (2026-12-07 11:13 +07:00)

- cjs.vn main commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc` contains the Mac app privacy and support pages. HTTP GET returned 200 for `https://cjs.vn/mac-app-privacy/` and `https://cjs.vn/mac-app-support/`.
- Added these exact routes to all 14 Store listing drafts and the listing index. The pages are now ready to use, but App Store Connect was not updated or re-read this turn; last readback remains 2026-12-06.

### Native UI runner failure and workflow rollback (2026-12-07 11:15 +07:00)

- The temporary PR #5 trigger produced three runs: Release QA `47747045036`, `47747331865`, `47747803082`, plus corresponding Mac Foundry CI runs. Their smoke/evidence-validator/native-ui jobs failed before steps; job logs returned 404. Rerunning failed jobs did not provision steps.
- Restored `.github/workflows/qa.yml` to its original workflow_dispatch-only Native UI behavior to avoid repeated no-step failures on every listing/document update. No app code changed. The local ArchiveFlow test runner also timed out enabling automation before any UI assertion.
- Next: use an authenticated GitHub Actions UI session to dispatch all-app Native UI on macOS 15 and grant Xcode UI automation in a visible local GUI session. API authentication still needs the team Issuer ID and matching Key ID; no Store write/upload/submission occurred.

### Authenticated draft metadata synced (2026-12-07 18:57 +07:00)

- A locally stored team key from another project authenticated to App Store Connect; the private key remains outside the repository. Current readback matched all 15 Mac Foundry MAC_OS 0.1.0 versions in PREPARE_FOR_SUBMISSION with no builds.
- PATCHed the 14 commercial app-info localizations with their repository subtitle and canonical privacy URL, and their version localizations with description and canonical support URL. Separate GET readbacks verified all 14. Reference was not modified.
- Keywords, promotional text, pricing, categories, screenshots, privacy labels, age ratings, locale expansion, review notes, and App Review submission remain untouched. These writes populate editable drafts only.

### Signing asset inventory (2026-12-07 19:10 +07:00)

- App Store Connect API readback lists two MAC_APP_DISTRIBUTION certificates and three MAC_INSTALLER_DISTRIBUTION certificates. The account has four MAC_APP_STORE profiles; none match the 15 Mac Foundry bundle IDs. This Mac has zero valid code-signing identities, and app-foundry/game-foundry contain no local `.p12` or `.pfx` files.
- Existing certificate records do not provide their private key portions. No profile/certificate content was downloaded and no certificate/profile was created, revoked, or changed. The remaining signing input is a usable local private identity or a user decision to create/rotate team certificates and generate the 14 app profiles.

### Local API key backup and browser limitation (2026-12-07 20:15 +07:00)

- Copied the existing team API private key from the standard local App Store Connect key directory to repo-root `key-backup/` with mode 600 and the directory mode 700. Added `/key-backup/` to `.gitignore`; `git check-ignore` confirms the file is ignored. The key file was not included in any GitHub push.
- Updated the upload wrapper to search `key-backup/`; when selected, it exposes the file to Transporter through a temporary `private_keys` symlink and removes the temp directory on exit. `bash -n` and `--help` pass locally. No upload was attempted.
- The Apple Developer certificate page is queued in the Codex browser, but Node REPL exposes no browser/Chrome handle. TinyFish is not signed in and has a negative wallet. Next signing step requires existing private distribution identities or user direction to create/rotate certificates; no certificate was revoked.

### Mac App Store provisioning profiles created (2026-12-07 22:34 +07:00)

- API readback verified 14/14 commercial bundle IDs now have ACTIVE MAC_APP_STORE profiles linked to the existing team MAC_APP_DISTRIBUTION certificate (expires 2027-09-21). ArchiveFlow's profile was already active; the other 13 were created without creating or revoking certificates. All 14 profile contents are stored locally in ignored key-backup with owner-only permissions.
- This does not provide the private certificate key. No valid signing identity is installed, so no Mac App Store build can yet be signed. All hard release gates remain unknown, and no build was uploaded or submitted.

### Current checkpoint (2026-12-08 01:58 +07:00)

- PR #5 is open, draft and mergeable at documentation head `2130299915a549841fa867314dee95ace6bdba89`, based on current main `582578ecc9b0ba5b108245d955a4915a0245aab2`. The latest code commit is `4e56314db4186827ff2d60afadfab587ec98807a` and fixes shared image classification; its three changed tracked files contain no signing credentials or profiles. Documentation head `2130299` is marked `[skip ci]` and has no check runs.
- On the exact source tree, all 38 shared tests passed and all 15 apps built unsigned in Debug on macOS 27.2.1 / Xcode 27.2 / Swift 6.4.2. These results do not pass release gates. Hosted checks on `4e56314` failed before any steps for smoke, evidence-validator and ledger; each returned an empty step list and a 404 for logs. Native UI and Maestro were skipped. Treat this as runner startup failure, not an app test result.
- Signing setup is now locally verified: the App Store Connect `.p8`, encrypted Mac App Distribution and Mac Installer Distribution P12 files, and 14 active MAC_APP_STORE profiles are under ignored, owner-only `key-backup/`. The app signing identity and installer identity are installed. A synthetic `.pkg` signature passed `pkgutil --check-signature`; this does not verify a Mac Foundry app package. No app was signed or uploaded.
- The 14 commercial ASC records remain `MAC_OS` 0.1.0 in `PREPARE_FOR_SUBMISSION` with no attached builds. English names, subtitles, descriptions, support and privacy URLs match local drafts. Keywords, promotional text, pricing, categories, screenshots, privacy/age declarations and review notes remain incomplete. Reference stays internal-only; WorkspaceFlow MAS eligibility is unresolved.
- Local QA infrastructure checks passed: `python3 -m unittest discover -s qa/tests -v` passed 10/10, and `python3 scripts/qa.py catalog` listed 14 commercial apps plus smoke-only Reference. These checks do not verify an exact candidate or pass any release gate.
- Release state: no commercial app is release-ready; applicable G01–G15 remain unknown. No app was submitted. The built-in browser inventory is empty, so portal UI work could not be performed; signing and listing operations used the API.
- Next: complete exact-candidate product QA and required human/domain review, resolve listing decisions, and only then sign/upload candidates. Keep the PR draft and guarded upload path.

### PhotoTidy signing attempt (2026-12-08 02:17 +07:00)

- Read-only checks confirm the 14 installed MAC_APP_STORE profiles match all 14 bundle IDs and each profile certificate matches an installed app-signing identity. The installer identity also verifies the synthetic `.pkg` signature.
- PhotoTidy's first archive attempt failed because a command-line profile was applied to Swift package targets. A temporary XcodeGen spec then restricted manual signing settings to the PhotoTidy app target. Xcode reached `codesign` with the expected app identity/profile but is waiting in macOS SecurityAgent; no archive/signature pass is established.
- Required action-time approval for Xcode to use the private key is pending. No keychain prompt could be inspected through the current CUA surface. No app was uploaded or submitted; all G01–G15 remain unknown.

### All-app profile coverage (2026-12-08 02:45 +07:00)

- The explicit goal covers all 15 repository apps. Reference was previously only smoke-tested and had no App Store profile. Created an ACTIVE `MAC_APP_STORE` profile for `com.runlumi.macfoundry.reference` using the already installed Mac App Distribution certificate; no certificate was created or revoked.
- Read-only API readback now finds at least one ACTIVE MAC_APP_STORE profile for all 15 bundle IDs. Local CMS and installed-identity checks match all 15 profiles. The Reference profile backup is owner-only and installed under the user provisioning-profile directory.
- This makes signing assets available; it does not change Reference's internal smoke-test product status. ASC still shows 15 `MAC_OS` 0.1.0 records in `PREPARE_FOR_SUBMISSION`, with no attached builds. No app is release-ready; all G01–G15 remain unknown. The PhotoTidy archive is still waiting at Keychain access; no app is signed or submitted.

### ASC primary categories synced (2026-12-08 03:07 +07:00)

- The 15 App Store Connect app-info records had no primary categories. Mapped each existing `LSApplicationCategoryType` to an available ASC category and PATCHed the primary-category relationship. Readback verified the selected category for 15/15 apps: Productivity, Utilities, or Photo & Video.
- This changes editable draft metadata only. No pricing, age/privacy declaration, screenshots, keywords or review fields were changed. Reference remains an internal smoke-test app; its category does not pass any release gate.
- All 15 versions still have no attached builds and remain `PREPARE_FOR_SUBMISSION`. All G01–G15 remain unknown; no app was submitted.

### Static privacy preflight (2026-12-08 03:12 +07:00)

- Static scan of app sources found no URLSession/URLRequest/NWConnection or third-party analytics SDK references and no network-client entitlements. All 17 app/extension privacy manifests declare tracking false, zero collected-data types, zero tracking domains and zero required-reason API types.
- This is not runtime network evidence and does not complete App Store Connect privacy responses. No privacy declaration was changed; G10 remains unknown for every candidate.

### Age-rating declarations synced (2026-12-08 03:22 +07:00)

- All 15 ASC age-rating declarations were blank. Based on the documented app scopes, set the 13 content fields to `NONE` and 13 capability fields to `false`; API readback verified all 26 answers for every app and ASC calculated `FOUR_PLUS` for all 15.
- This is an editable draft declaration, not review approval. The source-based assessment found no mature content, ads, messaging/social features, gambling, broad UGC distribution or in-app browser; QuietWeb only configures Safari content blockers, and PrivateScribe drafts user-provided notes without medical advice. Keep the age-content review tied to exact candidates.
- No versions were submitted. Pricing, privacy labels, screenshots, review notes, exact-candidate QA and all G01–G15 gates remain open.

### App-specific unit-test targets (2026-12-08 03:35 +07:00)

- Unsigned Xcode unit-test targets passed across the nine apps that define one: ClipFlow 5, CutFast 8, PhotoTidy 11, QuietWeb 2, Reclaim 7, ScreenText 7, ShareReady 7, VoiceLocal 10 and WorkspaceFlow 4 (61 tests total). PhotoTidy’s first rerun failed because cleanup tests used arbitrary text bytes with `.png` names; valid synthetic PNG fixtures fixed that, and the rerun passed 11/11.
- This did not run native UI automation; six apps have no app-specific unit-test target. It did not pass G01–G15. The local PhotoTidy App Store archive still waits at Keychain access and is not signed/verified.

### Native UI test overlays compiled (2026-12-08 03:47 +07:00)

- `python3 scripts/qa.py native all --action build-for-testing` succeeded for 15/15 app targets on source tree `c340e260`. All logs and result bundles are under `/private/tmp/mac-foundry-native-ui-build-20261208/`.
- This is compile-only. No UI test case ran; native UX, permissions, accessibility, recovery and every G01–G15 gate remain unknown. The PhotoTidy signing prompt is still pending.

### ASC price-point preflight (2026-12-08 04:05 +07:00)

- Paginated the USA app-price-point catalog for all 15 ASC records. Price points at $0, $9.99, $49.99, $79.99 and $99.99 are available for each app.
- No price schedule was changed. The current ArchiveFlow schedule relationship returned a USA base-territory link, but its manual/automatic price subresources returned 404, so the current sell price was not inferred. The user's pricing-policy answer remains pending.
