# WorkspaceFlow release evidence

Unsigned Debug evidence and a signed candidate rejection are recorded below. Apple rejected the package because the app sandbox entitlement is missing; runtime and UI review remain unverified.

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

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `1dac1fd62cc37f2f3c0ad0962161ad9bb6b88d2a7f17fc4e81b0ae2dd8c91d22`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build WorkspaceFlow` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.workspaceflow` version `0.1.0 (1)`; executable SHA-256 `56ed6451f34d20faa5b7b30f1a6870674d1d4add393e0dd3f4518e84edf8f72e`; app-tree SHA-256 `f9ea61929891f25159183c7f798ea9491ef386b2feada9729e3c87a4c740a33b`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Product: `com.runlumi.workspaceflow` version `0.1.0 (1)`; Team ID `7MBXZKYSY4`; profile UUID `2e3006bb-45f1-4bea-96dc-1387b2a56160`.
- Signed candidate: `/private/tmp/mac-foundry-signed-candidates/WorkspaceFlow-export/WorkspaceFlow.pkg`, 467,539 bytes; SHA-256 `c1659fce7a1d8f89805dd04381cc9b497d816475bb4392f1a6776172f0fe3e3b`; MD5 `1d5aed75600e84f1c093a5d51bb10230`. Local app and installer signature checks passed.
- Apple Transporter rejected upload reservation `e0ec4cbe-3342-411a-a4fb-7729e5678bcc`: the app executable is missing `com.apple.security.app-sandbox=true`.
- Eligibility evidence: `Apps/WorkspaceFlow/Sources/App.swift` uses `AXUIElementCopyAttributeValue`, `AXUIElementSetAttributeValue`, and `AXIsProcessTrusted` to inspect and move/resize other apps' windows; `project.yml` sets `ENABLE_APP_SANDBOX: NO`. Apple requires App Sandbox for Mac App Store apps and lists Accessibility API use in assistive apps among sandbox-incompatible activities ([App Sandbox](https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox)). Apple Developer Technical Support states that Accessibility APIs are not supported in sandboxed apps, including for a window-management use case ([DTS response](https://developer.apple.com/forums/thread/810677)). No supported exception preserving arbitrary cross-app window restoration is established.
- Limits: this package cannot be made eligible by setting one Boolean while retaining the verified current behavior. Do not add sandboxing or change Accessibility behavior without a supported architecture. G01–G15 remain unknown; Mac App Store release is blocked for this design.
