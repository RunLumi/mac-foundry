# VoiceLocal — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Turn an imported audio recording of up to two hours into an editable transcript using on-device speech recognition. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Imported audio only. On-device recognition is required for the selected locale; there is no cloud fallback. Input is capped at 512 MiB and two hours. The app exports one 55-second M4A segment at a time to a 0700 temporary workspace, caps each temporary segment at 64 MiB, recognizes it, then removes that segment. Source playback remains capped at 64 MiB in this preview. The segment length stays below Apple’s documented one-minute Speech request guidance ([SFSpeechRecognizer](https://developer.apple.com/documentation/speech/sfspeechrecognizer)). Users can pause after a segment and resume in the same open session; completed text is kept in memory only and is lost when the app closes. Cancel stops the current segment and keeps completed segments resumable in that session. Segment boundaries and temporary M4A encoding may affect recognition; review against the source audio. No diarization, microphone recording or offline model downloads. Locale availability is checked at runtime and is not yet validated across devices.

## Acceptance
Test chunk planning and time offsets, a synthetic source longer than two segments, bounded temporary export/readback, pause/resume and source-identity recheck, cancellation and cleanup. Measure character error on a labeled synthetic speech corpus without generalizing it to customer accuracy. Test denial and on-device unavailability. Verify the source hash is unchanged. Signed offline behavior, supported-locale coverage and no-network behavior require runtime verification.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
