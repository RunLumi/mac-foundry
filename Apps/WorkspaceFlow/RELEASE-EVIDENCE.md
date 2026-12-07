# WorkspaceFlow release evidence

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

Primary acceptance: On a signed development Mac, explicitly allow Accessibility; capture two regular app windows, move them, restore and independently measure frames. Deny/revoke permission, change display geometry, close/reopen windows, use duplicate titles, and test unsupported apps. Report partial outcomes without claiming all restored.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 1dac1fd62cc37f2f3c0ad0962161ad9bb6b88d2a7f17fc4e81b0ae2dd8c91d22.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build WorkspaceFlow (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.workspaceflow version 0.1.0 (1); executable SHA-256 56ed6451f34d20faa5b7b30f1a6870674d1d4add393e0dd3f4518e84edf8f72e; app bundle tree SHA-256 3213edbf805bf7f10fb9f6d6649056d9c2a9e6cb80e62cbb3c5484a671665381.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.
