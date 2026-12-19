# CutFast release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `fa375e4d6d0184020b125091224192ae26636379335ba486dbcc08007d22abcd` at `/private/tmp/mac-foundry-pr5-derived/CutFast/Build/Products/Debug/CutFast.app/Contents/MacOS/CutFast`. Eight TempRecoveryTests passed, including directory-swap/symlink defense; no actual force-quit/relaunch or media-output workflow was run.

Earlier header from the App Store checkpoint branch (`codex/portfolio-execution-checkpoint`), kept for history:
> Unsigned Debug and signed App Store candidate evidence are recorded below. Runtime, UI and release-gate acceptance remain unverified.

| Gate | Status | Evidence |
|---|---|---|
| G01 | unknown | Pending exact-build validation |
| G02 | unknown | Pending exact-build validation |
| G03 | unknown | Pending exact-build validation |
| G04 | unknown | Pending exact-build validation |
| G05 | unknown | Pending exact-build validation |
| G06 | unknown | Pending exact-build validation |
| G07 | unknown | Pending exact-build validation |
| G08 | unknown | Pending exact-build validation |
| G09 | unknown | Pending exact-build validation |
| G10 | unknown | Pending exact-build validation |
| G11 | unknown | Pending exact-build validation |
| G12 | unknown | Pending exact-build validation |
| G13 | unknown | Pending exact-build validation |
| G14 | unknown | Pending exact-build validation |
| G15 | unknown | Pending exact-build validation |

Primary acceptance: Use synthetic MOV with audio/video tracks, trim a known interval, independently check streams, timestamps, duration, playable output and unchanged input. Test incompatible codecs, cancellation, disk exhaustion and existing destination. Do not claim frame accuracy or universal losslessness.

## Local recovery implementation evidence

Source commit: `75988c24e0e1ec23321d5289312388389a6f3601`. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52). Builds were unsigned.

- `python3 scripts/foundry.py build CutFast` — passed.
- `xcodebuild -quiet -project Apps/CutFast/CutFast.xcodeproj -scheme CutFast -configuration Debug -destination platform=macOS -derivedDataPath /private/tmp/mac-foundry-cutfast-race-tests CODE_SIGNING_ALLOWED=NO test` — 8 tests passed, 0 failed.
- `swift test --cache-path /private/tmp/mac-foundry-cutfast-swiftpm --scratch-path /private/tmp/mac-foundry-cutfast-swift-build` — 30 tests passed, 0 failed.
- Synthetic filesystem tests cover stale cleanup, the 24-hour freshness boundary, active-process retention, malformed/unrelated names, unknown contents, symlinked job folders, symlinked outputs, unchanged source bytes, and a deterministic directory swap to a symlink between validation and deletion. Cleanup uses open directory descriptors plus `openat`, `fstatat(AT_SYMLINK_NOFOLLOW)`, and `unlinkat`; it never deletes target files through a swapped link.

These tests do not force-quit a real AVFoundation export or relaunch the app. G03 remains **unknown**; no runtime recovery, signed-sandbox, or secure-deletion claim is made.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 73f15abe0eb66a8628dce83ced6ae7dc726de78c08408e6a0e97bb8367c2d37f.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build CutFast (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.cutfast version 0.1.0 (1); executable SHA-256 14737a8c7146a03de22469c411d0e5082f1ed647ce3fc0dd8dec650232e0e191; app bundle tree SHA-256 e37a5ec8243ff910d37f60a0cfe72f72a3c35592f79293989678bcfe63659c7c.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `73f15abe0eb66a8628dce83ced6ae7dc726de78c08408e6a0e97bb8367c2d37f`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build CutFast` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.cutfast` version `0.1.0 (1)`; executable SHA-256 `14737a8c7146a03de22469c411d0e5082f1ed647ce3fc0dd8dec650232e0e191`; app-tree SHA-256 `85cf3cf08108b30a0befdb4d24793c16dbcb2417c29d7e9f91abc2abe3585249`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/CutFast/project.yml` SHA-256 `9195edefc42d80ce0f0f3e53cc653bc7755d18a50022e9858bc98ec68e7b9aed`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.cutfast` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.cutfast App Store 6XHCFMB9N9`, UUID `2fc9a10f-362a-4463-bb65-0756a8892420`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/CutFast-export/CutFast.pkg`, 472223 bytes; SHA-256 `a0c43d50f74187004e4cc48b5df93ebd9d9e9c75f1cb11dac475927967711028`; MD5 `a609dd367e93137a8057b158d326628f`.
- App Store Connect API readback: version `0.1.0` (`e8557f41-77f8-4f33-8491-c3acee53f132`) is `PREPARE_FOR_SUBMISSION` with build `1` `fa89f1ea-34c8-4171-b04e-d8df985e5b21`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

## Hosted CI — 2026-12-06

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `CutFast`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- TempRecoveryTests passed 8/8. They exercise filesystem recovery and symlink/race cases, not force-quit during a real AVFoundation export.
- Unsigned app build: passed. Executable SHA-256: `e3f451b12cfd6789e69c25a769df21c771b0c73a41ab9928f11dba2c9a64086a`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/CutFast/Build/Products/Debug/CutFast.app/Contents/MacOS/CutFast`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## App icon slice — 2026-12-06

Source commit: 6afc1928aa8e4152edf1a8f11b295867bad78e08. Three editable icon concepts were rendered with Pillow 12.3.0. The selected bracketed-frame master is RGB, 1024 × 1024 and text-free. A manifest check confirmed all 10 AppIcon images exist at their declared pixel sizes. xcodegen generate --spec Apps/CutFast/project.yml passed; the target names AppIcon in its XcodeGen settings.

A local app build was not run: the ScreenText build in this worktree had already stopped before compilation because shared Swift caches were not writable, and only 320 MiB remained on the data volume. Hosted Mac Foundry CI run 47673843359 passed shared tests, all 15 app builds and app-specific unit tests on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c, including this icon source. This is compile and unit-test evidence only; native runtime and hard release gates remain open. Finder/Dock/system appearance and independent review remain open.

## Hosted build validation — 2026-12-07

Icon source commit: 6afc1928aa8e4152edf1a8f11b295867bad78e08. Hosted Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) passed on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c: shared tests, smoke build, all 15 app builds and app-specific unit tests. This includes the AppIcon catalog and target setting. It is engineering build/test evidence only; no hard release gate passed. Native UI, signed distribution, system appearance and independent icon review remain unverified.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.

## Passthrough trim media verification — source `8132b3aa02195c5580432ba47fc933d816112506` (2026-12-07)

CutFast now checks that a source audio track remains in the output before publishing; video track presence and positive output duration remain required. Xcode 27.2 arm64 XCTest passed 11/11 with no skips: eight temp-recovery cases and three media cases.

Synthetic media cases create a four-second H.264 MOV with a WAV tone, request the 1–3 second interval, then verify output duration within 0.5 seconds of the requested two seconds, output video and audio tracks, a decoded video frame, a decoded PCM audio sample, and unchanged source hash. The MOV and compatible MP4 containers both pass. A separate case verifies an existing destination remains byte-for-byte unchanged and export fails.

Full Swift package tests passed 34/34. `xcodebuild test` result bundle: `/private/tmp/mac-foundry-cutfast-tests-all.xcresult`; log: `/private/tmp/mac-foundry-cutfast-xcodebuild-all.log`. Separate Debug `xcodebuild build` passed; log: `/private/tmp/mac-foundry-cutfast-build-final.log`. Strict ad-hoc app signature verification passed. Main executable SHA-256: `686a6f801cfccfc6fb32ba43e814a2dd45f26c0b153c4ec705ed371a0a5208ee`. Test executable SHA-256: `abfe5031383e1619789370ecda3c2aa0b8a4dcdacf8da7acdc8a211e86c61b29`. Artifacts are under `/private/tmp/mac-foundry-cutfast-derived/Build/Products/Debug/`.

Commands (temporary XcodeGen spec used absolute local package and entitlement paths):

```sh
xcodegen generate --spec /private/tmp/mac-foundry-cutfast-project.yml \
  --project /private/tmp/mac-foundry-cutfast-project \
  --project-root /private/tmp/mac-foundry-evidence-clean/Apps/CutFast

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-cutfast-module-cache \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-cutfast-module-cache \
xcodebuild test -project /private/tmp/mac-foundry-cutfast-project/CutFast.xcodeproj \
  -scheme CutFast -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-cutfast-derived \
  -resultBundlePath /private/tmp/mac-foundry-cutfast-tests-all.xcresult \
  -packageCachePath /private/tmp/mac-foundry-cutfast-package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-cutfast-source-packages \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-cutfast-module-cache \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-cutfast-module-cache \
xcodebuild build -project /private/tmp/mac-foundry-cutfast-project/CutFast.xcodeproj \
  -scheme CutFast -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-cutfast-derived \
  -packageCachePath /private/tmp/mac-foundry-cutfast-package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-cutfast-source-packages \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-cutfast-module-cache \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-cutfast-module-cache \
swift test --disable-sandbox --manifest-cache=local \
  --scratch-path /private/tmp/mac-foundry-cutfast-swift-scratch-final
```

The fixture uses synthetic H.264/audio only. No real-media codec matrix, keyframe behavior across inputs, listening/visual fidelity, signed sandbox flow, force-quit recovery or native accessibility review is established. The product still disclaims frame-accurate cuts; applicable release gates remain unknown.

## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.cutfast`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.cutfast.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The CutFast overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/CutFast/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

### mac-improve source evidence — 2026-12-14 04:46 (branch `feat/mac-improve-CutFast-20261214-0446`, base `8fa3879`)
- Unsigned local checks only, Mac mini M4, macOS 27.2.1, Xcode 27.2: CutFast unit tests **54/54 passed** (`-skip-testing:CutFastUITests`, DerivedData on the internal disk); Release build succeeded with nine `.lproj` folders; repo-root `swift test` exit 0; no network APIs in `Apps/CutFast/Sources`.
- New behaviour covered by unit tests: `TrimRange` clamp/swap rules and the 0.1 s minimum, drop acceptance and refusals, timecode formatting/parsing, derivative names, readback assessment at the 0.1 s boundary, catalog coverage in nine languages. The existing source-unchanged hash test still passes.
- Not run: UI walkthrough, accessibility audit (CI runs it), manual VoiceOver/Full Keyboard Access, minimum-window layout with a result, signed sandbox drag and drop, physical-device QA and independent review (not run, founder waiver 2026-12-12). No build number is claimed for these changes. G01–G15 remain **unknown**.

### mac-improve source evidence — 2026-12-17 10:38 (branch `feat/mac-improve-CutFast-20261217-1038`, base `b0474b4`)
- Unsigned local checks only, Mac mini M4, macOS 27.2.1, Xcode 27.2: CutFast unit tests **79/79 passed** (`-skip-testing:CutFastUITests`, DerivedData on the internal disk); CutFast.app line coverage 61.91 % (base 55.32 %); Release build succeeded with 15 `.lproj` folders; repo-root `swift test` exit 0; catalog 63/63 keys in 15 languages; no network APIs in `Apps/CutFast/Sources`.
- New behaviour covered by unit tests: bracket nudges (clamps, 0.1 s minimum, no swap, non-finite steps), the playback window, no-op nudge/play without a video, free-space estimate and refusal (boundaries, overflow, unknown space, message), 15-language catalog coverage.
- Not run: UI walkthrough, accessibility audit and screenshots (screen locked), Play Range on a real file, manual VoiceOver/Full Keyboard Access, free-space refusal on a full volume, physical-device QA and independent review (not run, founder waiver 2026-12-12). No build number is claimed for these changes. G01–G15 remain **unknown**.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
