# ShareReady release evidence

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

Primary acceptance: Use synthetic PNG/JPEG/HEIC fixtures, check output decoding, exact byte budget and source hashes. Test alpha, orientation, corrupted and oversized inputs, and existing destination refusal.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: d6db973b3962ea81439d110636bccb6a33ff01d9897ba4fd1dc9626aefde3f88.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build ShareReady (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.shareready version 0.1.0 (1); executable SHA-256 ca0d004b13c00a6b6f436573d0869028942dbe9789a7b6adaa678a99d6b63e03; app bundle tree SHA-256 f42b048ba2c5ba2e9815e1b3205f47bb54e64c4c25b5e68a06967e7dac204a8f.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `d6db973b3962ea81439d110636bccb6a33ff01d9897ba4fd1dc9626aefde3f88`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build ShareReady` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.shareready` version `0.1.0 (1)`; executable SHA-256 `ca0d004b13c00a6b6f436573d0869028942dbe9789a7b6adaa678a99d6b63e03`; app-tree SHA-256 `73fd1488dd8a72edfe1e1f3f31416f64754ba0e7c2567a34dd5270b124ad9ef1`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/ShareReady/project.yml` SHA-256 `3f12431f88fd825c7ea6d7143068b029f97d44ad0b4b5d1057f97a5d251140fa`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.shareready` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.shareready App Store 6XHCFMB9N9`, UUID `8f56a320-f8e4-477f-a2c2-34fc4f868e84`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/ShareReady-export/ShareReady.pkg`, 445918 bytes; SHA-256 `de92b907698ca7d3197b801244d02772457c211265d3cbd28bca420091ebb782`; MD5 `5c3ac4a945c3b77419eb8b3bfc02bad2`.
- App Store Connect API readback: version `0.1.0` (`f7027a71-b956-40eb-a013-2b32f1a0e5d7`) is `PREPARE_FOR_SUBMISSION` with build `1` `1da0f0aa-6e4e-46c2-a9b2-cd7b7c919c12`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.
