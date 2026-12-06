# Lifetime utility portfolio — implementation and release plan

Decision record: [market research](research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md). Separate from professional product hypotheses in [PRODUCTS.md](PRODUCTS.md).

| Priority | App | Implemented source slice | Next meaningful gate |
|---:|---|---|---|
| 1 | [ArchiveFlow](../Apps/ArchiveFlow/PRODUCT.md) | bounded ZIP32 STORE writer and central directory viewer | independently validate output; add real compression and safe extraction only after threat model |
| 2 | [PhotoTidy](../Apps/PhotoTidy/PRODUCT.md) | exact file duplicates grouped by SHA-256 and size | real-image fixtures, thumbnail comparison, perceptual matching |
| 3 | [Reclaim](../Apps/Reclaim/PRODUCT.md) | selected-folder largest-file table and Finder reveal | allocated-space accuracy, scan progress, explicit safe recovery workflow |
| 4 | [ShareReady](../Apps/ShareReady/PRODUCT.md) | still image to JPEG with explicit byte ceiling | independent byte/quality and orientation fixtures; PDF/video separately |
| 5 | [ClipFlow](../Apps/ClipFlow/PRODUCT.md) | temporary opt-in searchable text history | clipboard privacy fixture and lifecycle audit; persistence only after explicit user choice |
| 6 | [QuietWeb](../Apps/QuietWeb/PRODUCT.md) | host + embedded Safari content-blocker rules | signed extension integration and selector verification |
| 7 | [ScreenText](../Apps/ScreenText/PRODUCT.md) | Vision OCR from selected screenshot, review/copy/export | measured accuracy, screen capture only after permission review |
| 8 | [WorkspaceFlow](../Apps/WorkspaceFlow/PRODUCT.md) | session window geometry capture and best-effort restore | signed Accessibility and display/window fixtures; distribution decision |
| 9 | [VoiceLocal](../Apps/VoiceLocal/PRODUCT.md) | on-device-only short audio recognition, editable review/export | actual offline device/language availability and accuracy |
| 10 | [CutFast](../Apps/CutFast/PRODUCT.md) | selected-range AVFoundation passthrough export with duration readback | independent media integrity/keyframe fixtures, cancellation and temp cleanup |

All ten have independent bundle IDs and XcodeGen specs. No third-party dependency or mandatory backend added. Common bounded file scanning, ZIP parsing/writing, cancellation and picker semantics are shared only where useful. Not all work is fully cancellable: synchronous OS calls may finish before cancellation is observed, and window restoration is externally mutating and may be partial. Treat these as engineering previews, not polished commercial products. Full native builds, signed sandbox behavior, visual/runtime accessibility review, synthetic acceptance fixtures, icons, localization, App Store metadata, StoreKit or paid-download configuration, and legal/trademark review remain mandatory. Nothing is uploaded or published.

## Permission and distribution decisions

Default file tools retain the existing user-selected file sandbox. ClipFlow and QuietWeb host/extension need no user-selected file grant. VoiceLocal asks for speech-recognition permission, but requests on-device processing and fails closed when unavailable. WorkspaceFlow needs cross-app Accessibility APIs; it deliberately has a separate, unsandboxed direct-distribution engineering configuration, not a claim of App Store eligibility. It prompts only via an explicit user action. Review this exception before any release; do not weaken other apps' sandbox.

## Build and test

Run on macOS 15+ with Xcode and XcodeGen:

```sh
swift test
for name in ArchiveFlow PhotoTidy Reclaim ShareReady ClipFlow QuietWeb ScreenText WorkspaceFlow VoiceLocal CutFast; do
  python3 scripts/foundry.py build "$name" || exit 1
done
```

The existing CI workflow builds all committed apps on pull requests; source-level additions and synthetic tests are not proof of a successful build until CI reports it. Each app's RELEASE-EVIDENCE.md remains blocked until all applicable exact-build gates pass. Preserve original professional apps and their release policies.

## Prioritize market evidence over feature count

First make ArchiveFlow or ShareReady independently useful enough for a complete 30–60 second demo. A STORE-only ZIP builder is not competitive with Keka yet; a JPEG byte-budget tool is the narrower complete task. Choose the first paid launch using qualified user response, search intent, reliable output and support cost. Avoid launching all ten before validating the first. Capture organic impressions, product-page conversion, paid units, refunds and support requests. Continue only when user feedback justifies the next investment.

## Feature-completion revision (December 6, 2026)

All ten source workflows extended; the earlier preview table is historical. This revision requires its own CI and native runtime evidence. No production claims.

| App | New implemented workflow | Outstanding |
|---|---|---|
| ArchiveFlow | DEFLATE/STORE and bounded CRC-checked flat extraction; adversarial ZIP fixtures for CRC, symlink/FIFO, collisions, offsets, overlaps and expansion limit | Live extraction/cancellation review, nested/other formats, broader malformed/archive-bomb corpus |
| PhotoTidy | Visual candidate pairs and thumbnails | labeled corpus, false matches, safe cleanup |
| Reclaim | Explicit scan exclusions/bounds, type/size filters, logical-byte totals and RFC 4180 CSV; synthetic accounting tests | allocated-space accuracy, reversible cleanup, real-volume validation |
| ShareReady | JPEG, image-only PDF, short MP4 byte-budget output | video preview/fixtures, fidelity, malformed media, signed sandbox |
| ClipFlow | RAM-only opt-in process session, menu-bar recall, search/pinning/copy-back, 15-minute auto-pause; synthetic lifecycle tests | global shortcut, real pasteboard privacy review and menu-bar accessibility/runtime review |
| QuietWeb | Independent YouTube and social Safari rule packs | signed extension enforcement, selector review |
| ScreenText | Local OCR with a bounded in-memory source preview beside editable text; preview tests | measured OCR, global hotkey not implemented, native visual review |
| WorkspaceFlow | Versioned JSON import/export, unique matching and visible-display frame preflight; four pure frame tests | direct distribution, actual AX/display restore tests |
| VoiceLocal | Locale selection, source playback lifecycle and provisional timed SRT; three state tests | device-specific offline language support, audio-device behavior, timestamps, long recordings |
| CutFast | Player, in/out playhead marks, MOV/MP4 passthrough | codec/keyframe and cancellation fixtures |

On local app-code commit `6df2b60a11957bb5915a38b78a1864803e09782b`, `swift test` passed 32 tests; seven app-specific XCTest targets passed 26 tests total; all 15 app targets built unsigned on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Exact app hashes and synthetic-test limits are recorded in each app's release evidence. Hosted PR CI run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. These are engineering checks, not product acceptance; all release gates remain unknown. PR #5 is open and draft. The user has authorized the goal of publishing all 15 apps; this portfolio has no attached builds, usable local production-signing identity, final listing assets or verified hard gates yet, so submission is still blocked.
