# CutFast — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Export a selected time interval of a supported video using AVFoundation passthrough. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Passthrough MOV export only for compatible files; 2 GiB source cap, 4-hour duration cap. No re-encoding fallback, multi-cut editing, player or frame-accurate guarantee. Actual cut boundaries may differ due to codecs/keyframes. Each temporary export uses a private, app-named system-temp folder and is removed after a normal finish or failure. An abrupt exit can leave a clip there. A later app launch removes only recognized job folders older than 24 hours whose recorded process is no longer active and whose contents are known regular files; fresh, active, malformed, unrelated, or symlinked folders are retained. Cleanup is not secure deletion, and an orphan can remain until a later launch.

## 2026-12-14 improvements (mac-improve, proposal not user-validated)
Trim menu and bracket shortcuts, drag and drop to open, timecode range track and timecode entry, derivative file names with a length readback comparison, nine UI languages. Scope unchanged: one interval, passthrough only, no re-encoding, no frame-accuracy claim. See [ideas](docs/improvements/ideas-20261214-0446.md) and the [run log](../../docs/mac-improve-runs/20261214-0446-CutFast.md).

## 2026-12-17 improvements (mac-improve, proposal not user-validated)
Play Range (⌘↩) to check the cut before saving, 1 s / 0.1 s bracket nudges from the Trim menu and VoiceOver adjust, a free-space check before export, a scrolling workspace for the minimum window, and six more UI languages (zh-Hant, nl, pl, tr, sv, id). Scope unchanged: one interval, passthrough only, no re-encoding, no frame-accuracy claim. See [ideas](docs/improvements/ideas-20261217-1038.md) and the [run log](../../docs/mac-improve-runs/20261217-1038-CutFast.md).

## Acceptance
Use synthetic MOV with audio/video tracks, trim a known interval, independently check streams, timestamps, duration, playable output and unchanged input. Test incompatible codecs, cancellation, disk exhaustion and existing destination. Do not claim frame accuracy or universal losslessness.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
