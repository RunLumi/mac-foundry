# ScreenText release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `95e8f56bc370db94b5db02aea2aa61553d2225f647a4bf5aa84d816b0ed66abb` at `/private/tmp/mac-foundry-pr5-derived/ScreenText/Build/Products/Debug/ScreenText.app/Contents/MacOS/ScreenText`. Two ScreenTextPreviewTests passed for malformed input, preview decoding and the 1600 px cap. OCR accuracy and UI behavior were not measured.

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

Primary acceptance: Recognize a synthetic screenshot with known text, compare character errors, verify the 1600 px-capped source preview is decodable and orientation-correct, test malformed and oversized images and cancellation. Verify only explicit copy/export leaves the window. The current local preview tests do not establish OCR accuracy or visual/UI acceptance.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 3056c82b502c6d7cc0184d8131ab3308105b187c3817267c12f223d3be3944a0.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build ScreenText (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.screentext version 0.1.0 (1); executable SHA-256 19894376611d47d7b5ca065cdff93d5fdf0c4228a94b38d2f02630ddd483a47d; app bundle tree SHA-256 c3a994ba658d7863482fa4cc3eb38ab88d10e30aa2a6270d972b72021168f0cc.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `3056c82b502c6d7cc0184d8131ab3308105b187c3817267c12f223d3be3944a0`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build ScreenText` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.screentext` version `0.1.0 (1)`; executable SHA-256 `19894376611d47d7b5ca065cdff93d5fdf0c4228a94b38d2f02630ddd483a47d`; app-tree SHA-256 `09011948cf45998f537b183aa103b7c3e5027b9b9d5e9bc32afb00baef08a517`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/ScreenText/project.yml` SHA-256 `b19522e3387d0ef454d8e162e2605f1c1eb6eede642baf6c318ac32042660e10`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.screentext` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.screentext App Store 6XHCFMB9N9`, UUID `0d8eec03-ba48-46cd-b50f-4b412a45e431`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/ScreenText-export/ScreenText.pkg`, 424764 bytes; SHA-256 `0175410678e89555a51ee7c0f75919cbf0bc3d5b77f40762a106d4b9efb9dfd1`; MD5 `1b8b7cb9680fef5ed2138af336a7ca27`.
- App Store Connect API readback: version `0.1.0` (`5457957a-3612-4af0-8338-8c47a93aaf51`) is `PREPARE_FOR_SUBMISSION` with build `1` `090aa996-5a84-4baf-9e87-4a171c4b821e`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

## Hosted CI — 2026-12-06

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `ScreenText for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- ScreenTextPreviewTests passed 2/2. OCR accuracy and the full live image-to-text workflow remain unverified.
- Unsigned app build: passed. Executable SHA-256: `bcf2353f3680164f72808c7be71f3d74efa89645771888e99ce43164fbecd016`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/ScreenText/Build/Products/Debug/ScreenText.app/Contents/MacOS/ScreenText`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## App icon slice — 2026-12-06

Source commit: aec586c73eada5bc8560e847a2d9b0716c7d9e48. Three editable icon concepts were rendered with Pillow 12.3.0. The selected 1024 × 1024 RGB master and 10 macOS AppIcon images were reviewed; a manifest check confirmed all 10 image files exist at their declared pixel sizes. xcodegen generate --spec Apps/ScreenText/project.yml passed and set CFBundleIconName=AppIcon through the generated asset catalog.

Local app build attempt: xcodebuild -quiet -project Apps/ScreenText/ScreenText.xcodeproj -scheme ScreenText -configuration Debug -derivedDataPath /private/tmp/mac-foundry-pr5-derived/ScreenText CODE_SIGNING_ALLOWED=NO build. It stopped during Swift package dependency resolution before app compilation. Xcode could not write its Swift module cache under /Users/james/.cache/clang/ModuleCache or diagnostics under /Volumes/SSD/symlinks/swiftpm-cache (Operation not permitted). Only 218 MiB remained on the data volume after this attempt. No app build or test result is claimed for this icon commit; no hard gate passed.

The last hosted CI/QA pass predates this icon commit. Push and verify the exact-head CI before treating the asset catalog as build-validated. Finder/Dock/system appearance and independent design review remain open.


## ScreenText AppIcon build and preview tests — source `c452c8714931c95c7c01d64b859b5ee9ee463b23` (2026-12-06)

Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Debug, `CODE_SIGNING_ALLOWED=NO`. `xcodegen generate --spec project.yml` passed. ScreenText app XCTest passed 2/2 (`ScreenTextPreviewTests`: decoded/bounded preview and malformed-image rejection). The unsigned Debug build passed after routing DerivedData, SwiftPM packages, module caches and temporary files to the writable workspace volume.

- Icon source commit: `aec586c73eada5bc8560e847a2d9b0716c7d9e48`.
- `Contents.json` references 10 PNGs; each declared size exists and is square. Xcode `assetutil` read back 10 compiled `AppIcon` renditions from 16 px through 1024 px. `CFBundleIconName=AppIcon`; `CFBundleDisplayName=ScreenText for Mac`.
- Main executable SHA-256: `30ccf1e062cb4cde5cf01ee33a800840061a310c0259a5e90ab9b44af320beef`. `ScreenText.debug.dylib` SHA-256: `6ba79cd0ad14d800a6639fa71db5e7137240d5749564d4153a487d3be82fcd24`.
- Build artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/screentext-c452/derived/Build/Products/Debug/ScreenText.app`. Result bundle: `/Volumes/SANDISK-Data/mac-foundry/.build/screentext-c452/tests-rerun.xcresult`.
- Visual inspection covered the three-concept board, 16–1024 px size review, and extracted packaged `AppIcon.icns` at 256 px and 32 px. The Paper crop silhouette reads as crop corners around a text line at those sizes. Finder, Dock, system appearance and independent human review are not verified.
- These preview tests do not measure OCR accuracy. Recognition quality, orientation coverage, cancellation, accessibility, live UI and all release gates remain open.

## Synthetic OCR accuracy test attempt — commits `8510d5d` and `cb13d5c` (2026-12-06)

The new in-memory high-contrast fixture exercises the real `ScreenshotOCR.recognize` path, normalized character error rate with word-boundary spaces, EXIF rotation/upright preview, unsupported-language rejection and malformed input. Whitespace runs are normalized but word boundaries remain scored. The test does not represent real-world OCR accuracy.

Local XCTest reached the pure CER regression test, which passed. The EXIF OCR case then failed to load Vision's E5 model: the runtime reported `No space left on device` while creating its cache under the user's macOS cache directory and returned `CRImageReaderError`. I stopped the stalled test process. The OCR, EXIF, unsupported-language and malformed-input tests have no pass result on this host. The earlier ScreenText preview tests 2/2 and unsigned app build remain valid; they do not validate OCR accuracy.

## Synthetic OCR accuracy suite rerun — source tree `c1974d8108da3c5ac70f040da4d9d97e1c993520` (2026-12-07)

With 5.2 GiB free on the system volume, `xcodegen generate --spec Apps/ScreenText/project.yml` and the full `ScreenTextTests` Xcode suite passed on Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2: 7 passed, 0 failed, 0 skipped. The generated English fixture `ORDER 4821 PAID` met the suite's ≤10% character-error-rate bound in upright and EXIF-orientation-6 form, and the preview applied the orientation. Unsupported-language and malformed-image rejection, whitespace/CER behavior, and both preview tests passed.

Unsigned Debug app main executable SHA-256: `debb7df28cb4838cc37d5c680bfed2f03677a4f117b7b38ec4079ac510e45cd6`; `ScreenText.debug.dylib` SHA-256: `46d561e84d723638a8b2a6216e1e88f9c97a0d5f99fab59a3a325dbbb75975d4`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/screentext-resume/DerivedData/Build/Products/Debug/ScreenText.app`. Result bundle: `/Volumes/SANDISK-Data/mac-foundry/.build/screentext-resume/ScreenTextTests.xcresult`.

This is synthetic, high-contrast English fixture evidence only. It does not establish accuracy on real screenshots, other languages, varied fonts, low contrast, selection boundaries or live UI. All release gates remain unknown.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## Runtime-filtered language menu and synthetic locale OCR — source 1d63cf01fac6fdffdb6d268ba77d6b0a95e24bc6 (2026-12-08)

Environment: arm64 Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52). The XcodeGen spec used absolute local package and entitlement paths under /private/tmp/mac-foundry-screentext-locale-run; checked-in project files were not changed.

- The menu now shows Auto plus configured identifiers that VNRecognizeTextRequest.supportedRecognitionLanguages reports. Vietnamese uses Vision's vi-VT identifier; the old vi-VN picker value was never in this host's supported list.
- On this OS, the menu listed seven configured locales and none were filtered: en-US, vi-VT, ja-JP, zh-Hans, fr-FR, de-DE and es-ES.
- The normal ScreenText Xcode suite passed 10/10 with no skips. The synthetic high-contrast 1400 × 320 text fixtures passed the 10% CER bound:
  - en-US: 0.000, ORDER 4821 PAID
  - vi-VT: 0.000, HÓA ĐƠN SỐ 4821
  - ja-JP: 0.077, 注文番号 4821 支払済
  - zh-Hans: 0.077, 订单编号 4821 已付款
  - fr-FR: 0.000, RÉSUMÉ DE COMMANDE 4821
  - de-DE: 0.000, BESTELLUNG NUMMER 4821
  - es-ES: 0.000, PEDIDO PAGADO 4821
- The seven generated fixture rasters were visually inspected; the text and accents rendered legibly and centered. This is fixture inspection, not app UI or human accessibility review.
- The first OCR test attempt failed three recognition cases with Vision E5RT model-bundle errors. A later same-host run passed all 10 tests with no skips, although E5RT bundle warnings remained in the log. The cause of the different runtime result is unknown; this does not establish stable behavior on other installs or OS versions.
- Vision inference failures now produce a plain local-recognition error that says the source image is unchanged. No cloud fallback was added. App UI behavior for this error is not runtime-tested.
- The Debug app build passed with strict local ad-hoc signature verification. Main executable SHA-256: 5a2e7d2f61218e77330b1c901de239f6b1941456161fa22ff070c013ebf7f3a3. Result bundle: /private/tmp/mac-foundry-screentext-locale-run/ScreenTextTests-default-final.xcresult. Shared Swift tests passed 34/34.

Commands run from /private/tmp/mac-foundry-evidence-clean:

```sh
xcodegen generate --spec /private/tmp/mac-foundry-screentext-locale-run/project.yml \
  --project /private/tmp/mac-foundry-screentext-locale-run/project \
  --project-root /private/tmp/mac-foundry-evidence-clean/Apps/ScreenText

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-screentext-locale-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-screentext-locale-run/modules \
xcodebuild test \
  -project /private/tmp/mac-foundry-screentext-locale-run/project/ScreenText.xcodeproj \
  -scheme ScreenText -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-screentext-locale-run/derived \
  -resultBundlePath /private/tmp/mac-foundry-screentext-locale-run/ScreenTextTests-default-final.xcresult \
  -packageCachePath /private/tmp/mac-foundry-screentext-locale-run/package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-screentext-locale-run/source-packages \
  -parallel-testing-enabled NO \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-screentext-locale-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-screentext-locale-run/modules \
xcodebuild build \
  -project /private/tmp/mac-foundry-screentext-locale-run/project/ScreenText.xcodeproj \
  -scheme ScreenText -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-screentext-locale-run/derived \
  -packageCachePath /private/tmp/mac-foundry-screentext-locale-run/package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-screentext-locale-run/source-packages \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-screentext-locale-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-screentext-locale-run/modules \
swift test --disable-sandbox --manifest-cache=local \
  --scratch-path /private/tmp/mac-foundry-screentext-locale-run/shared-swift-scratch

codesign --verify --deep --strict /private/tmp/mac-foundry-screentext-locale-run/derived/Build/Products/Debug/ScreenText.app
```

All gates remain unknown. The synthetic fixtures do not establish accuracy on real screenshots, mixed layouts, varied fonts, low contrast, small text, or captures with artifacts. The native UI, accessibility and disclosure workflow remain unreviewed.

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.screentext`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.screentext.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Shared clipboard copy confirmation — source `eb478ee` (2026-12-08)

- The copy button now displays success only when `UtilityPicker.copy` verifies the text by reading it back. A failed write displays a plain error while the recognized text remains available in the editor.
- Shared `swift test` at helper source `282d8cf` passed 52/52, including three FoundryUI tests for failed-write recovery and concurrent-owner preservation. The tests use a fake pasteboard; they do not touch `NSPasteboard.general`.
- A temporary SwiftPM executable target compiled the ScreenText sources. Its Mach-O executable SHA-256 is `37f5756e792ab174848edb7625096923f8c41b49c42e53499eaf9602d35f9e1f`; this is not a packaged app, signed build or UI validation.
- An earlier configured Xcode attempt stopped before package resolution because the host's shared SwiftPM manifest cache was unwritable. The later QA-only Xcode run below passed the app test target. Real clipboard behavior, copy feedback in a running window, accessibility and all G01–G15 gates remain unverified.

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The ScreenText overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/ScreenText/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

## App XCTest after copy-feedback change — source tree `bb32a50406ed499dd47e6e0e37c4ab9dbf624487` (2026-12-08)

- Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). A temporary XcodeGen overlay used app/test bundle IDs `com.runlumi.qa.screentext` and `com.runlumi.qa.screentext.tests`; generated project/spec files were removed after testing.
- The `ScreenTextTests` target passed **10/10** with ad-hoc test signing. The generated OCR fixtures measured CER 0.000 in en-US, vi-VT, fr-FR, de-DE and es-ES, and 0.077 in ja-JP and zh-Hans. The app executable SHA-256 is `448da4792871401a94a692d9adb95c5a976b66f258974cafb92322bab8884d54`.
- Vision logged E5RT model-bundle warnings during the generated OCR cases; the assertions passed. The run used generated image data and did not request screen recording or read user screenshots. The app test host reported new saved state under the QA-only container; existing state was not touched.
- Logs and `.xcresult` are under `/private/tmp/mac-foundry-screentext-unit-run-20261208/`. This is app XCTest evidence only; it did not exercise the copy button or verify a running window, accessibility, screen-capture permission flow or any G01–G15 gate.

## mac-improve 20261216-0135 — local evidence (2026-12-16 +07)

Source base: `200b421` (origin/main) plus the ScreenText improvement edits in this PR. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.3 (27C47), Swift 6.4.2. Builds stayed on `/Volumes/SSD/mac-foundry-build/improve/ScreenText-20261216`.

- **Unit tests:** `xcodebuild build-for-testing` succeeded, but the console reported `CGSSessionScreenIsLocked = true`, so the `xcodebuild test` host was not used. The same instrumented Debug app plus `ScreenTextTests.xctest` was launched directly with Xcode's test-injection environment: **27 executed, 0 failures** (ImageDrop 6, Localization 4, ScreenTextCommands 4, ScreenTextOCRAccuracy 8, ScreenTextPresentation 3, ScreenTextPreview 2). The Vision synthetic tests ran and passed in 0.7 s on the rerun; no test was skipped. This is real XCTest-host execution but not an `xcodebuild test` launcher result.
- **Coverage:** instrumented Debug build (`-enableCodeCoverage YES`), `llvm-profdata` + `llvm-cov export`: ScreenText app sources **322/588 lines, 54.8%**. Per file: `ImageDrop.swift` 30/30 (100%), `ScreenTextPresentation.swift` 16/16 (100%), `ScreenTextCommands.swift` 37/43 (86.0%), `App.swift` 239/499 (47.9%, SwiftUI bodies and Vision pipeline closures). New model logic is covered; SwiftUI and Vision/ImageIO closures account for most uncovered lines.
- **Shared suite:** not rerun in this app pass because no shared module changed; the previous Reclaim-pass shared run exited 0 (61 XCTest cases + Swift Testing runs). Strategy/QA/discovery files are unchanged.
- **Release build:** `xcodebuild build -project ScreenText.xcodeproj -scheme ScreenText -configuration Release -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/ScreenText-20261216/release-dd CODE_SIGNING_ALLOWED=NO` — **BUILD SUCCEEDED**. Host executable SHA-256 `c6993b1de19ccdebd3b1636ea4e2182470beaa0ca44868a98dc4f2fe6a5de813`. Nine `.lproj` directories ship (`de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans`) with `CFBundleDevelopmentRegion=en`; 38 catalog keys compile with no missing/extra keys.
- **Localization:** 38 host keys in nine languages, including the local Vision error string; compiled tables and placeholder parity tested. Language picker option names remain the configured English labels (English, Vietnamese, etc.), and shared `UtilityJob` status + engine `UtilityError` strings remain English.
- **Static network check:** `grep -rnE "URLSession|NWConnection|https?://" Apps/ScreenText/Sources` found no matches. Entitlements unchanged (no screen recording, network or telemetry).
- **UI tests / visual review:** **not run**. `CGSSessionScreenIsLocked = true`; the updated window-targeted ⌘S walkthrough and three accessibility audits exist in source for an unlocked run. No post-change screenshot, dark mode, Increase Contrast, VoiceOver, minimum-size localized layout, Finder/Dock icon, signed sandbox run or independent review was obtained.
- **Unverified:** real-screenshot OCR accuracy beyond synthetic fixtures, mixed layouts/low contrast/small text, cancellation UI, signed clean-Mac runtime, native-speaker review, physical-device QA and independent review. G01–G15 remain unknown; no gate is promoted.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.

## mac-improve 20261220-0439 (source evidence, no build uploaded)

Source base `b9bdca6` (origin/main) plus this PR. Mac mini, macOS 27.2.1, Xcode 27.3, Swift 6.4.4. Build output under `/Volumes/SSD/mac-foundry-build/improve/ScreenText/20261220-0439`.

- **Unit tests:** `xcodebuild test -project ScreenText.xcodeproj -scheme ScreenText -destination platform=macOS -derivedDataPath …/dd -enableCodeCoverage YES -skip-testing:ScreenTextUITests CODE_SIGNING_ALLOWED=NO` — **53 executed, 0 failures**, TEST SUCCEEDED (main: 27). Includes the 8 Vision synthetic OCR tests and 4 localization tests over 13 languages.
- **Coverage (xccov):** ScreenText.app **58.71% (445/758)**; same command on `b9bdca6`: 55.39% (334/603). Not lowered.
- **Root `swift test`:** exit 0, 0 failures (111 XCTest + 322 Swift Testing cases across bundles).
- **Release build:** `xcodebuild build … -configuration Release CODE_SIGNING_ALLOWED=NO` — BUILD SUCCEEDED; executable SHA-256 `45520ced6ae7b0e41ce72a6dfec55d41fd59d89be190f1055abaf0d64296d63a`; 13 `.lproj` folders ship.
- **UI tests, accessibility audit, screenshots:** not run (screen locked: `CGSSessionScreenIsLocked = true`).
- **Telemetry:** unchanged from 2026-12-19 (TelemetryKit on by default). This PR adds no network, event or entitlement. The App Store privacy answer for the next build must be "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)" (founder declaration, queued).
- **Not verified:** physical-device QA and independent review (not run, founder waiver 2026-12-12), native-speaker review of nl/pl/tr/sv, real-screenshot OCR beyond synthetic fixtures, signed sandboxed runtime. No gate promoted.
