# Reclaim release evidence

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

Primary acceptance: Compare ranked sizes to synthetic fixtures including hidden files and links; check ordering, cancellation and source hashes; do not present summed bytes as recoverable disk space.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 059717e228b9b2d6d38892b31711dfd93bed08be94c8d29fcdabe93a0eb9acbe.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build Reclaim (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.reclaim version 0.1.0 (1); executable SHA-256 d4fa1a7e942d5d4b86b610fc034922556d3cfdab3930c225fa356a90d543f78e; app bundle tree SHA-256 995ecc871c4e52e2a423f7207d44239f1e314fa7d4b30ab23ffc1f06aaff4a9e.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `059717e228b9b2d6d38892b31711dfd93bed08be94c8d29fcdabe93a0eb9acbe`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build Reclaim` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.reclaim` version `0.1.0 (1)`; executable SHA-256 `d4fa1a7e942d5d4b86b610fc034922556d3cfdab3930c225fa356a90d543f78e`; app-tree SHA-256 `7d1032724cb675e00772c4f06a1e8b75a1cc4b8500e3b7c60aac5fea54438680`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/Reclaim/project.yml` SHA-256 `0fda7444e8dba5226807f929ca1fe33bde3e43d65a690071f7d55646565da018`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.reclaim` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.reclaim App Store 6XHCFMB9N9`, UUID `a0272ba7-5367-4f52-ba33-46479628ba89`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/Reclaim-export/Reclaim.pkg`, 468227 bytes; SHA-256 `0e3b2de99200f559e95458896b6438723268ecfa397bf17c58284cefe8c0c206`; MD5 `0071d3e7c2a93a3d598990875862f658`.
- App Store Connect API readback: version `0.1.0` (`585ae77a-e770-401e-810b-69a2b48746f0`) is `PREPARE_FOR_SUBMISSION` with build `1` `48311af7-7474-447d-998c-63b347ef2e13`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.
