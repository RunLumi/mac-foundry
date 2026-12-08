# ClipFlow release evidence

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

Primary acceptance: With synthetic clipboard strings, test opt-in, deduplication, secret-marker exclusion, search, copy-back, pause and clear. Confirm no history files or network traffic and no capture after window closes.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 75d62a9c0e0e70f8d30a7d337490a59aca7232fc6c8f11f1e31ee5bf95e44cb7.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build ClipFlow (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.clipflow version 0.1.0 (1); executable SHA-256 734b58068d8a327bb2f064df2cc90e02348a28243b435c03b05770d9c8555d98; app bundle tree SHA-256 6835c2a7a98a17dd06fb02d2f6f5a4ec1b6fef4ced58c2f721501171cf3890e7.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `75d62a9c0e0e70f8d30a7d337490a59aca7232fc6c8f11f1e31ee5bf95e44cb7`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build ClipFlow` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.clipflow` version `0.1.0 (1)`; executable SHA-256 `734b58068d8a327bb2f064df2cc90e02348a28243b435c03b05770d9c8555d98`; app-tree SHA-256 `3010677be3ebb3863d099f9cbf8e2d041dd68a42bf119dcbb54347e9e5d332b9`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/ClipFlow/project.yml` SHA-256 `1720761cd009ae3260169680a2f84e067882e7e421c8dd0b64026de3e50589a0`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.clipflow` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.clipflow App Store 6XHCFMB9N9`, UUID `b8845ccc-14d6-464b-96cd-698c2f9a23a3`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/ClipFlow-export/ClipFlow.pkg`, 477205 bytes; SHA-256 `ea4dcf7f485ce4446ebed91fa4ab015faeeff33d282300f27865f572a09d8cea`; MD5 `611f7615fe4d8b85baa48d1f3eea50c4`.
- App Store Connect API readback: version `0.1.0` (`986694c8-625b-4e9e-a769-c96e44d4a5a0`) is `PREPARE_FOR_SUBMISSION` with build `1` `a26a4581-ea1e-4c43-becb-e32895cb6665`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.
