# CutFast — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Export a selected time interval of a supported video using AVFoundation passthrough. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Passthrough MOV export only for compatible files; 2 GiB source cap, 4-hour duration cap. No re-encoding fallback, multi-cut editing, player or frame-accurate guarantee. Actual cut boundaries may differ due to codecs/keyframes. Temporary export in app temp storage is removed after success/failure, but abrupt process exit may leave data; launch recovery pending.

## Acceptance
Use synthetic MOV with audio/video tracks, trim a known interval, independently check streams, timestamps, duration, playable output and unchanged input. Test incompatible codecs, cancellation, disk exhaustion and existing destination. Do not claim frame accuracy or universal losslessness.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
