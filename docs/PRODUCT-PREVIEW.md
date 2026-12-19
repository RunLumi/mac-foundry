# Four native product previews

All four are independently buildable targets by design. No production release, billing, security certification or real-customer processing is authorized. CI must prove compilation.

| App | Current vertical slice | Required next gate |
|---|---|---|
| PrintPreflight | multi-PDF geometry inspection, minimum bleed threshold, job review PDF | folder recursion, explicit/inherited box analysis, artwork bleed, color, spot colors, coverage, DPI, fonts, PDF/X and domain validation; no automatic fixes yet |
| LegalBinder | ordered PDF list, embedded-text identifier flags, Bates margin, exhibit bookmarks, PDF export | all-page OCR, name/account detection validation, secure redaction reconstruction and adversarial independent verification, annotations/form fidelity, court-specific rules; NEVER treat current output as redacted |
| PrivateScribe | consent, mic recording and imported audio, on-device-only English speech, conditional Foundation Models draft or manual template, editable notes, reviewed export | long-session segmentation, error/timeouts, recording lifecycle and crash recovery, per-language benchmarks, explicit deletion option on export, clinical and privacy review; no system-audio capture or EHR integration |
| StageCue | CSV import, cue selection, monotonic clock, pause/reset, blackout, speaker display, independent monitor window | display routing and hardware testing, alpha/NDI/OBS output, run-of-show persistence, operator ergonomics and failover |

## Important privacy boundaries

The previews use the network entitlement only for first-party usage telemetry (anonymous lifecycle events to our own server, on by default, off switch in Settings; see [TELEMETRY.md](TELEMETRY.md)). No content, audio or transcript leaves the Mac. Speech requests explicitly require on-device recognition and fail when unavailable. Foundation Models is conditional on SDK/runtime availability. Local processing is not a regulatory compliance certification. Audio created by the app is a temporary file; explicit deletion is available, not guaranteed secure erasure or crash cleanup. The user must not rely on automatic deletion. Test with synthetic material only until review.

## Build

Use python3 scripts/foundry.py build PrintPreflight (or LegalBinder, PrivateScribe, StageCue). The existing CI enumerates all committed targets. Run swift test for shared tests. Validate real signed sandbox workflows separately.
