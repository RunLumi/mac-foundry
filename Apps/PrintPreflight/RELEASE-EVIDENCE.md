# PrintPreflight release evidence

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
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 843eef6f565f9ca3220dce357c2369b63e2f94786bbf912eddf6273ad7b5dabf.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build PrintPreflight (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.printpreflight version 0.1.0 (1); executable SHA-256 383293795c5d29b526eafad69623faf1ff177954cc2f7aee8afbc5f92044ff41; app bundle tree SHA-256 addfc3c5fc7e2bb98713c8f29ca31759ca8914f8e9dcacbff51d165360600a5f.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `843eef6f565f9ca3220dce357c2369b63e2f94786bbf912eddf6273ad7b5dabf`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build PrintPreflight` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.printpreflight` version `0.1.0 (1)`; executable SHA-256 `383293795c5d29b526eafad69623faf1ff177954cc2f7aee8afbc5f92044ff41`; app-tree SHA-256 `c88b8cddec6e82399763d146d510fe4b40abf11198e78eec359a37a23cc32389`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/PrintPreflight/project.yml` SHA-256 `3b02b3515146aa2d909bda0c8c14c31f91e9ab93397b0f5dd6e00ac2adbd1274`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.printpreflight` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.printpreflight App Store 6XHCFMB9N9`, UUID `2d5f3cce-2e11-449f-af92-69a5d3ff716a`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/PrintPreflight-export/PrintPreflight.pkg`, 591072 bytes; SHA-256 `e98d1f905331f70e8ca67b0f08958a948d6d465a8aafe574a13f927e54055dba`; MD5 `7e691348d930499a1a317efd4cc794d3`.
- App Store Connect API readback: version `0.1.0` (`f13c36eb-3537-4669-9151-1fb608324799`) is `PREPARE_FOR_SUBMISSION` with build `1` `3fd27b22-fc14-40a7-945a-74ee5a6a9e9f`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.
