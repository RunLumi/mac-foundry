# ArchiveFlow release evidence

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

Primary acceptance: Create a ZIP from two synthetic files; independently run unzip -t and compare extracted bytes. Reject duplicate names, malformed directory and oversized input; confirm originals and existing destinations unchanged.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: d820024b6ee1eee56c42b2beea76f45608a52ee5c516f90592bebb20f124814b.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build ArchiveFlow (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.archiveflow version 0.1.0 (1); executable SHA-256 5f16bdfcfd9a4dce1f7a4231a79ca27a68f130aa64e0e90584a3eb3c15de0639; app bundle tree SHA-256 1864c6e6597d262c4260d78b3f6cbd4257f0c3d4257b18ef7dff8f0cda96f35c.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `d820024b6ee1eee56c42b2beea76f45608a52ee5c516f90592bebb20f124814b`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build ArchiveFlow` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.archiveflow` version `0.1.0 (1)`; executable SHA-256 `5f16bdfcfd9a4dce1f7a4231a79ca27a68f130aa64e0e90584a3eb3c15de0639`; app-tree SHA-256 `900e6a16c9ad6345deb13e7ac88f62a5603dc1e00acba1e2ee84bb1fc4de6c15`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/ArchiveFlow/project.yml` SHA-256 `4c5d8754ba94499289a7a54ec8781febd9ec702453c3921ade5067d44f31ac8d`.
- Product: `com.runlumi.archiveflow` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.archiveflow App Store 6XHCFMB9N9`, UUID `3a28ac42-b763-4cda-b7e3-a6d79a6b1685`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/ArchiveFlow-export/ArchiveFlow.pkg`, 432,492 bytes; SHA-256 `9d759cc571a2f439f75978307fe489060481c40b188e3196a1baab91ee0803c4`; MD5 `e3369a72a0ca9c53ed13d0b63f3c6a22`.
- App Store Connect API readback: version `0.1.0` (`10f520d3-df9a-44dd-a61e-6dcd2d5db0fc`) is `PREPARE_FOR_SUBMISSION` with build `1` `9825d585-ece6-46f7-ae3f-ee0eaadd365b`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime and applicable G01–G15 evidence remain open; release remains blocked.
