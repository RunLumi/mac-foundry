# VoiceLocal — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

## Buyer and job
Turn a short imported audio file into an editable transcript using on-device speech recognition. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Imported audio only, English (US) recognition, on-device service availability required, no cloud fallback. 64 MiB input and 180-second recognition timeout; partial/cancelled results are not final. Source playback is available; natural completion returns to idle and releases scoped access, with lifecycle logic covered by unit tests but real device output unverified. No diarization, timestamps, microphone recording, long-file chunking or offline model download. Permission and consent required.

## Acceptance
Test known synthetic speech, denial, local-recognition unavailability, timeout, cancellation and final review/export. Verify signed offline behavior and no network fallback. Original audio remains unchanged.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
