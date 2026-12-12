# CutFast — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Export a selected time interval of a supported video using AVFoundation passthrough. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Passthrough MOV export only for compatible files; 2 GiB source cap, 4-hour duration cap. No re-encoding fallback, multi-cut editing, player or frame-accurate guarantee. Actual cut boundaries may differ due to codecs/keyframes. Each temporary export uses a private, app-named system-temp folder and is removed after a normal finish or failure. An abrupt exit can leave a clip there. A later app launch removes only recognized job folders older than 24 hours whose recorded process is no longer active and whose contents are known regular files; fresh, active, malformed, unrelated, or symlinked folders are retained. Cleanup is not secure deletion, and an orphan can remain until a later launch.

## Acceptance
Use synthetic MOV with audio/video tracks, trim a known interval, independently check streams, timestamps, duration, playable output and unchanged input. Test incompatible codecs, cancellation, disk exhaustion and existing destination. Do not claim frame accuracy or universal losslessness.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
