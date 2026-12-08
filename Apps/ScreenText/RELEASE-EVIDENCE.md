# ScreenText release evidence

Unsigned Debug and signed App Store candidate evidence are recorded below. Runtime, UI and release-gate acceptance remain unverified.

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

Primary acceptance: Recognize a synthetic screenshot with known text, compare character errors, test orientation, malformed and oversized images and cancellation. Verify only explicit copy/export leaves the window.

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
