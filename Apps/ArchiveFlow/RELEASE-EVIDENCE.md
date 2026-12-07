# ArchiveFlow release evidence

Unsigned Debug build evidence is recorded below. No signed build, macOS runtime or UI review has been verified.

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
