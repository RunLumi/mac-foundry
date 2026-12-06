# Mac Foundry — execution ledger

Canonical resumable state for the ten lifetime apps. Read the [master prompt](MASTER-PROMPT.md) and [session log](SESSION-LOG.md). Update this ledger in the same reviewable increment as the work. Keep the canonical view concise; detailed evidence belongs in app files, tests, CI and the session log.

## Verified starting point (2026-12-06)

- Main baseline: [23bdddea55c4c6c25fbc77de7e9ecc47c626ce24](https://github.com/RunLumi/mac-foundry/commit/23bdddea55c4c6c25fbc77de7e9ecc47c626ce24). Ten initial engineering previews are present. [PR #4](https://github.com/RunLumi/mac-foundry/pull/4) merged; [main CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623237105) succeeded for that exact baseline.
- [PR #5](https://github.com/RunLumi/mac-foundry/pull/5) expands all ten workflows. Head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 was open and unmerged at initialization; [CI](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) was in progress. Recheck instead of assuming either result. Do not duplicate its changes.
- No current app-specific signed runtime, visual, accessibility, full locale, icon, store, or commercial acceptance evidence established here. The baseline is an engineering preview, not a release.
- Distribution risks: WorkspaceFlow Accessibility/direct distribution; QuietWeb signed Safari extension; recognition engines have device/locale limits; archive and media/file transformations require independent checks.
- Initial highest-value action: reconcile PR #5 against latest main and CI, then validate an end-to-end workflow on a Mac for each affected app. After resolving baseline build defects, prioritize ArchiveFlow and ShareReady as first product-quality slices while other independent tasks proceed.

## Latest reconciliation (2026-12-07)

- `origin/main` remains `e6f34b7428c28530cf338db4ed447f8d81186cc8`. PR #5 is open/draft and unmerged at remote head `cb2cafc6b5998fef916fa766dfd95bcb8cdf826c`; latest GitHub readback reports `mergeable_state=clean`. On that exact head, smoke run `47673843359` passed. Release QA `47673860709` passed its evidence validator, failed Native UI, and skipped Maestro. The failure detail has not been retrieved; this run predates the local app slices below.
- The isolated integration branch `/private/tmp/mac-foundry-evidence-clean` contains source through `c1974d8108da3c5ac70f040da4d9d97e1c993520` atop fetched PR head `cb2cafc`; it is not pushed. It includes the latest PhotoTidy, Reclaim and VoiceLocal fixes plus ScreenText OCR and the WorkspaceFlow icon. The original checkpoint checkout remains dirty and untouched.
- Shared `swift test --disable-sandbox --manifest-cache=local` passed 32/32 at source `987837d` on Apple Silicon, macOS 27.2.1, Xcode 27.2. `python3 Scripts/qa.py catalog` passed for 14 commercial apps; Reference remains smoke-only. `git diff --check` passed.
- PhotoTidy XcodeGen, unsigned app build and Xcode tests passed at source `c8e0c4a`: 11/11, including sibling preservation, parent-symlink swap rejection and the production `NSFileCoordinator` with a mover that relocates a synthetic file into a temporary test folder. The CLI harness also passed 11/11. Main executable and debug dylib hashes are in app evidence. Actual Finder Trash and restore behavior remain untested.
- Reclaim XcodeGen and unsigned app build passed; a CLI harness passed 7/7, including sparse metadata and CSV disclosure. Its Xcode test host remained in dyld `open` before XCTest loaded and was stopped. No Xcode test result is claimed.
- VoiceLocal's app and test targets compile with `xcodebuild build-for-testing`; its CLI harness passed 7/7, including audio segment export/readback and source preservation. The Xcode host also remained in dyld before XCTest loaded and was stopped. No Xcode test result is claimed.
- ScreenText's full Xcode test target passed 7/7. Both generated high-contrast English screenshot cases met the test's ≤10% CER bound, including EXIF orientation 6; malformed input, unsupported language, whitespace/CER and preview checks passed. This is fixture evidence, not real-world or multilingual accuracy evidence.
- All 14 commercial apps now have icon source in the local branch, including WorkspaceFlow. App Store eligibility for WorkspaceFlow remains blocked by cross-app AXUIElement behavior under the current sandbox route. Actual system-surface icon review, listing screenshots, signed builds, accessibility/localization reviews and release gates remain open. The prior readback showed 15 draft store records without builds or submissions; that state has not been rechecked.
- Compile, synthetic-test, and icon-source results do not pass any release gate.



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
| PORT-INTEGRATION-03 | Codex | `foundry/utility-feature-completion` · `/private/tmp/mac-foundry-evidence-clean` | P | Local source `c1974d8` is atop PR head `cb2cafc`; PR remains open/draft and GitHub reports clean mergeability. Latest smoke passed, Release QA validator passed, Native UI failed, Maestro skipped. Local branch includes all five scoped slices and is not pushed. | Retrieve Native UI failure detail, then update the existing draft PR without force and poll exact-head checks |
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
| VL-CORE-03 | Codex | local source `c1974d8` | I | Sequential ≤55-second on-device segments, bounded input/workspace, refreshed source metadata, timestamp offsets and pause/resume are integrated. CLI tests pass 7/7 and `build-for-testing` passes; Xcode host did not reach XCTest. | Re-run where XCTest launches; validate real recordings, supported locales and interruption/cleanup |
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
| B-04 | PR #5 integration | Remote head `cb2cafc` is open/draft and GitHub reports clean mergeability. Smoke passed, QA validator passed, Native UI failed, Maestro skipped. The local integration branch is unpushed. | Retrieve the failed job details; keep PR draft and merge neither code nor apps |
| B-05 | All fifteen STORE/QA | Prior readback showed 15 `0.1.0` drafts, no builds or submissions; not rechecked. All 14 commercial apps have icon source locally, but system appearance review, listing screenshots, copy, pricing, privacy declarations and exact-build gates remain. No valid signing identity/profile was found; Reference is internal-only. | Complete accurate metadata/assets and establish a valid signing path; keep records unsubmitted |
| B-06 | ShareReady video | Synthetic H.264/WAV output fixture passes track, decode-sample, duration, byte-ceiling and source-hash checks. Live playback/audio, perceptual fidelity, broad codec coverage and force-quit cleanup remain unknown | Review the real preview/audio path and test interruption recovery |
| B-07 | App Store Connect API uploads | Fifteen app records already exist. Apple’s API requires JWT auth and an Issuer ID; none is configured. Local private-key files exist but no signing identity/profiles were found. TinyFish wallet is -$2.632 and Node REPL exposed no direct Browser context. | Provide the Issuer ID only or fund Browser access; establish signed archives and app gates before uploads. Never request private-key contents. |
| B-08 | ScreenText visual acceptance | Unsigned build, two preview tests, ten compiled AppIcon renditions and packaged icon inspection pass locally. Finder/Dock/system appearance and independent review remain unknown | Review the app icon in system surfaces before marking ICON verified |
| B-15 | ScreenText OCR acceptance | Synthetic Xcode suite passes 7/7, including ≤10% CER for generated English upright/EXIF images. One high-contrast fixture does not establish real-world or multilingual accuracy. | Evaluate a labeled screenshot corpus and validate supported locales and capture workflow |
| B-16 | PhotoTidy Finder Trash | All 11 Xcode cleanup tests pass, including the production coordinator with an isolated test mover. Actual `FileManager.trashItem`, restore behavior and Finder presentation are unverified. | Exercise only a synthetic fixture through Trash and restore it; do not touch user photos |
| B-17 | PR #5 Native UI CI | Check `146159007012` failed on exact remote head `cb2cafc`; diagnostics tool did not return and `gh` could not connect to GitHub API. Failure cause is unknown. | Retrieve Actions job log through the connected CI diagnostics when available and fix only a confirmed in-repo defect |
| B-18 | Reclaim/VoiceLocal Xcode test hosts | Both app/test targets compile; Reclaim CLI tests pass 7/7 and VoiceLocal CLI tests pass 7/7. Their Xcode hosts remain in dyld `open` before XCTest loads; no host test result. | Use exact-head hosted CI after push and investigate local test-host launch if hosted jobs reproduce it |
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

All QA workstreams remain at their prior evidence-backed status. [QA-RUBRIC.md](../QA-RUBRIC.md) and [qa/rubric.json](../../qa/rubric.json) define 26 required checks per commercial app, preserving the 15 original gates. A candidate-specific QA JSON and review report are generated/validated by scripts/qa.py. Native UI runner covers the app inventory including Reference, while Maestro covers only the local synthetic web report. PORT-QA-01: the QA framework is integrated on PR head `d7d9c54`; validator tests passed 10/10 locally and exact-head Release QA `47669135410` passed. Mac Foundry CI `47669135409` passed all shared/app tests. Native UI and Maestro were skipped; candidate-level UI and release evidence remain pending. Do not mark app QA verified from framework installation.

## App Store Connect API handoff

Apple's [Apps API](https://developer.apple.com/documentation/appstoreconnectapi/apps) says new app records are created on the website; the 15 existing draft records already satisfy that step. The API supports app versions, metadata and pricing. Apple's [Build Uploads API](https://developer.apple.com/documentation/appstoreconnectapi/build-uploads) documents buildUploads/buildUploadFiles operations; Xcode and Transporter are also supported binary upload paths. API requests require JWTs signed with an App Store Connect key; the Issuer ID is required.

No Issuer ID is configured, no signed Mac App Store identity/profile was found, and no signed builds have been uploaded. Browser automation is unavailable while the TinyFish wallet is negative; the direct Browser context was not exposed by Node REPL.
