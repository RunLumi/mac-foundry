# Lifetime utility portfolio — implementation and release plan

> Status: parked by [decision 0001](../strategy/decisions/0001-adopt-strategy-v1-1.md) (proposed). No launch work; open PRs are finished or closed on their merits. See [strategy/README.md](../strategy/README.md).

Decision record: [market research](research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md). Separate from professional product hypotheses in [PRODUCTS.md](PRODUCTS.md). Packaging: free download with in-app Pro unlock, see [PRICING-MODEL.md](PRICING-MODEL.md).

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

All ten have independent bundle IDs and XcodeGen specs. No third-party dependency or mandatory backend added. Each app sends anonymous usage statistics to our own server through TelemetryKit (on by default, off switch in Settings, see [TELEMETRY.md](TELEMETRY.md)); no app depends on that server to work. Common bounded file scanning, ZIP parsing/writing, cancellation and picker semantics are shared only where useful. Not all work is fully cancellable: synchronous OS calls may finish before cancellation is observed, and window restoration is externally mutating and may be partial. Treat these as engineering previews, not polished commercial products. Full native builds, signed sandbox behavior, visual/runtime accessibility review, synthetic acceptance fixtures, icons, localization, App Store metadata, StoreKit or paid-download configuration, and legal/trademark review remain mandatory. Nothing is uploaded or published.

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
| ShareReady | JPEG, image-only PDF, short MP4 byte-budget output; native AVKit preview and synthetic H.264/WAV output checks | broader codec matrix, perceptual fidelity, live playback/audio review, force-quit recovery, signed sandbox |
| ClipFlow | RAM-only opt-in process session, menu-bar recall, search/pinning/copy-back, 15-minute auto-pause; synthetic lifecycle tests | global shortcut, real pasteboard privacy review and menu-bar accessibility/runtime review |
| QuietWeb | Independent YouTube and social Safari rule packs | signed extension enforcement, selector review |
| ScreenText | Local OCR with a bounded in-memory source preview beside editable text; preview tests | measured OCR, global hotkey not implemented, native visual review |
| WorkspaceFlow | Versioned JSON import/export, unique matching and visible-display frame preflight; four pure frame tests | direct distribution, actual AX/display restore tests |
| VoiceLocal | Locale selection, source playback lifecycle and provisional timed SRT; three state tests | device-specific offline language support, audio-device behavior, timestamps, long recordings |
| CutFast | Player, in/out playhead marks, MOV/MP4 passthrough | codec/keyframe and cancellation fixtures |

On local app-code commit `6df2b60a11957bb5915a38b78a1864803e09782b`, the shared suite passed 32 tests, seven app-specific targets passed 26 tests total, and all 15 apps built unsigned. ShareReady source `a1d5100fbd6a9f071dcabe1c7d9ad4d167ba58fc` now adds video preview plus a synthetic H.264/WAV output check; its seven app tests and unsigned build pass. The local shared suite still has 13 failures in unchanged scan tests. Hosted run `47651104168` passed on remote head `771ecb7`, before source `a1d5100`. Fresh CI is pending. These are engineering checks, not product acceptance; all release gates remain unknown. PR #5 is open/draft. The user authorized the goal of publishing all 15 apps; submission remains blocked by missing builds, signing, listing assets and exact-build hard gates.

## Latest local PR #5 checkpoint — 2026-12-06

ShareReady source `43dafd8` includes the synthetic H.264/WAV fixture and corrected audio-review copy; local tests passed 7/7 and unsigned build passed. ScreenText icon source `aec586c`, tested on app tree `c452c87`, passed XcodeGen, unsigned build and preview tests 2/2; ten AppIcon renditions compiled and packaged 256/32 px samples were visually inspected. Synthetic OCR accuracy tests `f7327bf`/`a671ff9` exist in the local integration branch; the CER normalization regression passed, but Vision E5 model compilation failed locally with `ENOSPC`, so no OCR accuracy result is established. PR #5 remains open/draft at remote head `d7d9c54`; Mac Foundry CI `47669135409` passed shared tests, all 15 app builds and app-specific tests; Release QA `47669135410` passed validator/catalog checks. Native UI and Maestro were skipped. Local WorkspaceFlow, Reclaim, PhotoTidy and VoiceLocal workstreams are not yet integrated. All release gates remain unknown.
