# Offline Voice Transcriber (VoiceLocal) — engineering preview

Founder-requested price: **US$29.99 one-time paid download**, all models included, no account, subscription or cloud inference. Preserve existing VoiceLocal project/bundle ID and existing App Store Connect draft; no store metadata or price changed. Mobile counterpart: [App Foundry](https://github.com/streamentry/app-foundry/pull/53), $19.99.

Target job: professionals, students and interviewers turn audio they have permission to process into editable text/SRT on a Mac, without an internet connection. This is a demo exception requested by founder; production gate and no-release authorization remain. Do not claim validated paid demand.

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md). **Unresolved:** the founder-requested $29.99 paid download above conflicts with this packaging rule; decide one before any store change.

## Buyer and job
Turn an imported audio recording of up to two hours into an editable transcript using on-device speech recognition. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Proposed implementation (unverified)
Replace locale-dependent Apple Speech service with whisper.cpp 1.8.3 linked binary XCFramework. Bundle multilingual Tiny, Base, Small quantized weights; Auto chooses Base below 11 GiB RAM, Small above. Tiny remains available for speed, Turbo optional at 15 GiB+. Thresholds are conservative hypotheses, not benchmarks. Model weights pinned to immutable upstream revision and SHA-256, verified before activation. Explicit HTTPS download of model weights only; removal and cancellation, previous selection retained on failure. No audio upload. Existing import, consent, source fingerprint, chunk boundaries, bounded temporary audio, playback, pause/resume, review and export behavior retained. Whisper produces segment timestamps, not word-level alignment. Current input limits 512 MiB / 2 hours; playback 64 MiB; no microphone recording or persistent transcripts yet. Silence and hallucination need testing.

## Build
Run `python3 Apps/VoiceLocal/prepare_models.py` before XcodeGen. Then generate and build on an external SSD; SwiftPM resolves the pinned XCFramework checksum. The generated binaries are ignored in Git. Include upstream MIT notices with distributed runtime and weights. Test exact signed artifact first launch with networking disabled; confirm model resources copied to bundle. Do not submit or merge without Mac Foundry QA evidence.

## Validation
Run 10–20 interviews with qualified high-intent customers, collect ≥3 independent paid commitments and score the production gate. First paid conversion hypothesis 100 organic purchases in 30 days, not a forecast. Compare free system transcription, MacWhisper and competitors. Measure English/Vietnamese WER, peak memory, RTF, battery, cancellation latency, thermal limits; require source unchanged, no audio network traffic, exact-build accessibility, and signed offline first launch. No production approval.
