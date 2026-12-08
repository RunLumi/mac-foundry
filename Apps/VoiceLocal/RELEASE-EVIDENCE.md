# VoiceLocal release evidence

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

Primary acceptance: Test known synthetic speech, denial, local-recognition unavailability, timeout, cancellation and final review/export. Verify signed offline behavior and no network fallback. Original audio remains unchanged.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 650b057127f21abb4a511e214b60ceb048ca5f2823606ec5c5fed6b0132033ca.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build VoiceLocal (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.voicelocal version 0.1.0 (1); executable SHA-256 d645462f83d2993b05289d6df5dedb76b127cfd134fe8335ced3aa7e5d2419ff; app bundle tree SHA-256 196b52be6d1627f36d7f076f811bad201d72cd0ccd91c83f3fff107381f7131b.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `650b057127f21abb4a511e214b60ceb048ca5f2823606ec5c5fed6b0132033ca`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build VoiceLocal` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.voicelocal` version `0.1.0 (1)`; executable SHA-256 `d645462f83d2993b05289d6df5dedb76b127cfd134fe8335ced3aa7e5d2419ff`; app-tree SHA-256 `eb85b51134ce1378550d9ff61c8815917297a8849c9cdcb5fba68dec65a7b7f1`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/VoiceLocal/project.yml` SHA-256 `1a04dfdbf2ef878a68f349fb0ed2f0c9a433d146b9fcd7096406455df319d13d`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.voicelocal` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.voicelocal App Store 6XHCFMB9N9`, UUID `805ceb19-c892-4676-9e0e-11360e2d37fc`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/VoiceLocal-export/VoiceLocal.pkg`, 452864 bytes; SHA-256 `95665e43c6f9280fcb27febf62151ae702c273cdf1a0e86975469e1fed5c3627`; MD5 `d6d0f120b5a8eabf1a732c15445aab5a`.
- App Store Connect API readback: version `0.1.0` (`5b74511f-0657-45d6-9efe-e55c9b062c15`) is `PREPARE_FOR_SUBMISSION` with build `1` `211ff5d0-c634-4d4c-ae6b-c9997e7450d4`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.
