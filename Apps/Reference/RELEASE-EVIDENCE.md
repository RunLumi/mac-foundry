# Reference release evidence

Build: unsigned Debug build recorded below; worktree source ref 59939487a8e6644620f3292930eeed9d422df205
OS, hardware and distribution: macOS 27.2.1 / arm64; unsigned Debug only.
Reviewer/date: automated build record 2026-12-07; no human UI/domain review.

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Not validated |
| G02 | unknown | Not validated |
| G03 | unknown | Not validated |
| G04 | unknown | Not validated |
| G05 | unknown | Not validated |
| G06 | unknown | Not validated |
| G07 | unknown | Not validated |
| G08 | unknown | Not validated |
| G09 | unknown | Not validated |
| G10 | unknown | Not validated |
| G11 | unknown | Not validated |
| G12 | unknown | Not validated |
| G13 | unknown | Not validated |
| G14 | unknown | Not validated |
| G15 | unknown | Not validated |

## Primary workflow
Synthetic fixture, expected artifact, independent verification, actual time/error observations:

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: a2d50b0596ce254ecec2489cf12c731680c24b513ba48f6df4c6f880da20b34a.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build Reference (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.macfoundry.reference version 0.1.0 (1); executable SHA-256 ab69f83487d55ba7d044b5698d729fa40c5445ce491237bcecfdf8524f634f64; app bundle tree SHA-256 330400b7067e86ed7dca5b40de1b1e698046d00e3d02d023586bd08ede0d5252.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.
- Distribution: internal smoke target only; not a public App Store listing candidate.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `a2d50b0596ce254ecec2489cf12c731680c24b513ba48f6df4c6f880da20b34a`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build Reference` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.macfoundry.reference` version `0.1.0 (1)`; executable SHA-256 `ab69f83487d55ba7d044b5698d729fa40c5445ce491237bcecfdf8524f634f64`; app-tree SHA-256 `ec264926e37bf7a4ca6fc9e067efd40fe0e59d218176de0f9469cd0f17cfc347`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/Reference/project.yml` SHA-256 `ed64ce11edd0c2bc7bcf9beb48519197e6f7c2290dd04cb7307bd0a1ece02704`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.macfoundry.reference` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry Reference App Store`, UUID `514aff86-a76c-4186-87cc-41c630d7b461`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/Reference-export/Reference.pkg`, 554544 bytes; SHA-256 `1e11b707c8ba83a21efbe02a1535b8402abdec76fed190a4661723711490f032`; MD5 `69b77673684f365de200013dba1f9f74`.
- App Store Connect API readback: version `0.1.0` (`69ac7761-23dc-4837-98d6-d3022d3e9881`) is `PREPARE_FOR_SUBMISSION` with build `1` `570e963d-8fbe-409d-a687-27d68bee71aa`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

## App Store profile prepared — 2026-12-08

App Store Connect now has an ACTIVE `MAC_APP_STORE` profile for `com.runlumi.macfoundry.reference`. The CMS payload decodes, its application identifier matches the bundle ID, and its distribution certificate matches an installed Mac App Distribution identity. The owner-only profile backup is in ignored `key-backup/profiles/`; the installed profile is mode 600.

This is signing setup only. Reference remains an internal smoke-test app under its product contract. No exact candidate, public listing assets, signed app, native workflow or applicable G01–G15 gate is verified. No app was uploaded or submitted.

## Age-rating declaration — 2026-12-08

The App Store Connect age declaration now has all content-frequency answers set to `NONE` and capability flags set to `false`; ASC readback calculates `FOUR_PLUS`. Reference only opens user-selected PDFs and performs first-page OCR locally. This draft classification does not make the internal smoke-test app release-ready or pass any G01–G15 gate.

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The Reference overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/Reference/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.
