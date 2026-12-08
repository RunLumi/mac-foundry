# QuietWeb release evidence

QuietWeb’s corrected signed package is `VALID` and attached. Safari runtime behavior remains unverified.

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

Primary acceptance: Install signed host and embedded extension on a clean Mac; enable in Safari settings; verify status and rule loading; check homepage, Shorts links and related videos with synthetic browsing, search and normal playback remain usable; disable and confirm recovery. No activity logging or network entitlement.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: ced5afd3a1d2e25ed5a4ff77b1e56343eb2bdd86f51d4baba93210eb1a6d9720.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build QuietWeb (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.quietweb version 0.1.0 (1); executable SHA-256 e73e325858bb4c59ce3460841e27f9829b0233e977707a343a688f98e3bf52c3; app bundle tree SHA-256 0058efecb6410a62059ab2de82824499e7248ed39d49689d0b772237b21c7e4c.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `ced5afd3a1d2e25ed5a4ff77b1e56343eb2bdd86f51d4baba93210eb1a6d9720`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build QuietWeb` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.quietweb` version `0.1.0 (1)`; executable SHA-256 `e73e325858bb4c59ce3460841e27f9829b0233e977707a343a688f98e3bf52c3`; app-tree SHA-256 `77ba73ea8c0693620cb5b71d2adc3b0c10012ac412176bc478ae86c52be8e19c`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Initial signed candidate: `com.runlumi.quietweb` version `0.1.0 (1)`, host profile UUID `2d8db055-b88c-4c66-9e3f-1f6b2ffa56b0`, extension profile UUID `b4ce1e5f-2b19-4bcc-8008-63768b4855b7`, both Team ID `7MBXZKYSY4`. Local nested app signature and installer signature checks passed.
- Initial package: `/private/tmp/mac-foundry-signed-candidates/QuietWeb-export/QuietWeb.pkg`, 418,924 bytes; SHA-256 `b7ab23f0e1686870a671f1abf7c01feb31db574712c64f0d86dc011236556fb0`; MD5 `1a9be157cc9dc115e81fd3b1ebbc86eb`.
- Apple Transporter rejected reservation `6d10d493-654c-45cb-aa3d-2969e12069b8`: Safari extension is missing `NSHumanReadableDescription` in its Info.plist.
- Source correction: added a description limited to QuietWeb's existing selected YouTube homepage, Shorts and related-video rules. `plutil -lint Apps/QuietWeb/Blocker/Info.plist` passed. The corrected candidate `/private/tmp/mac-foundry-signed-candidates/QuietWeb-corrected-export/QuietWeb.pkg` is 419,078 bytes, SHA-256 `562255e5ce7d3e5ac3b76f4c5375c1b395b2a3e117eae5e2a1cd092bd73c9022`, MD5 `b924db108579469a95983bb715aea856`; host profile `2d8db055-b88c-4c66-9e3f-1f6b2ffa56b0`, extension profile `b4ce1e5f-2b19-4bcc-8008-63768b4855b7`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- App Store Connect API readback: upload `6d10d493-654c-45cb-aa3d-2969e12069b8` is `COMPLETE`; build `1` is `VALID`, audience `APP_STORE_ELIGIBLE`, attached to version ID `31f78d73-73c7-4b83-926b-e0329cd9cfb6` (`0.1.0`, `PREPARE_FOR_SUBMISSION`). The earlier missing-description rejection was corrected before this upload.
- Limits: no review submission or public release. Safari enable/disable, rule loading, and the primary browsing workflow remain unverified; applicable G01–G15 gates remain open.
