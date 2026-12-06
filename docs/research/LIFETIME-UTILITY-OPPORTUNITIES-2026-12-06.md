# $9.99 lifetime Mac utility portfolio — research decision record

Date: 2026-12-06. Provenance: archived founder/assistant conversation; chart observations and prices below are reported in that conversation, not a fresh independently reproduced crawl in this commit. Preserve these as hypotheses; do not market them as measured sales. This is a second consumer utility track alongside the four professional-product experiments in PRODUCTS.md, not a replacement.

## Decision

Test broad, high-intent, local-first paid utilities at a US $9.99 one-time unlock. Optimize achievable paid units rather than theoretical total addressable market. No mandatory accounts or cloud backend; no subscriptions unless independently justified. Existing paid rankings are demand signals, not unit sales. A lower-priced incumbent's ranking does not establish demand at $9.99.

## Observed cross-market paid chart snapshot (reported)

| Product | US | UK | Japan | Canada | Australia | US price | Top 25 across 11 markets |
|---|---:|---:|---:|---:|---:|---:|---:|
| Shadowrocket | 1 | 2 | 2 | 1 | 1 | $2.99 | 11/11 |
| Keka | 6 | 7 | 4 | 6 | 7 | $6.49 | 9/11 |
| Jump Desktop | 4 | 15 | 3 | 21 | 10 | $34.99 | 10/11 |
| Things 3 | 5 | 4 | 19 | 9 | 3 | $49.99 | 9/11 |
| Wipr 2 | 8 | 9 | — | 4 | 9 | $4.99 | 5/11 |
| Magnet | 11 | 20 | 8 | — | 8 | $4.99 | 6/11 |
| DaisyDisk | 17 | — | — | 7 | 11 | $9.99 | 6/11 |
| PhotoSweeper | 15 | 19 | — | 8 | 16 | $14.99 | 7/11 |
| RAR Extractor Pro | 23 | 12 | — | 15 | — | $3.99 | 6/11 |

— means outside retrieved top 25; not absence from the market. Markets reported: US, GB, DE, JP, AU, CA, FR, SG, KR, IN, NZ. Some snapshots were cached up to a week; ranks changed between retrievals; China was inaccessible. No historical series or raw chart payloads were retained. Independent reproducibility is therefore incomplete.

Source entrypoints: Apple's live paid charts, [US](https://apps.apple.com/us/mac/charts/36?chart=top-paid), [UK](https://apps.apple.com/gb/mac/charts/36?chart=top-paid), [Japan](https://apps.apple.com/jp/mac/charts/36?chart=top-paid), [Canada](https://apps.apple.com/ca/mac/charts/36?chart=top-paid), [Australia](https://apps.apple.com/au/mac/charts/36?chart=top-paid), [Germany](https://apps.apple.com/de/mac/charts/36?chart=top-paid), [France](https://apps.apple.com/fr/mac/charts/36?chart=top-paid), [Singapore](https://apps.apple.com/sg/mac/charts/36?chart=top-paid), [Korea](https://apps.apple.com/kr/mac/charts/36?chart=top-paid), [India](https://apps.apple.com/in/mac/charts/36?chart=top-paid), [New Zealand](https://apps.apple.com/nz/mac/charts/36?chart=top-paid), [US utilities](https://apps.apple.com/us/mac/charts/6002?chart=top-paid), [Keka](https://www.keka.io/), [Maccy](https://maccy.app/), [Apple Small Business Program](https://developer.apple.com/app-store/small-business-program/), [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/). Live links do not prove past ranks. Revalidate each listing before pricing or positioning decisions.

## 25 candidate opportunities (qualitative ranking, not measured volumes)

1. Universal archive manager (Keka, RAR Extractor)
2. Remote desktop (Jump Desktop)
3. Duplicate photo cleaner (PhotoSweeper)
4. Storage recovery (DaisyDisk)
5. Rule-based proxy (Shadowrocket)
6. Safari ad/privacy blocker (Wipr)
7. Minimal task planner (Things)
8. Workspace manager (Magnet)
9. Clipboard manager (Maccy)
10. PDF compressor (PDF Squeezer)
11. Social distraction blocker (SocialFocus, UnTrap)
12. Screen OCR (TextSniper)
13. Universal file converter (Distill, PowerClick)
14. Offline transcription (Aiko, Whisper Notes)
15. Lossless video editor (LosslessCut)
16. iCloud photo/file backup (Parachute Backup)
17. Image upscaler (Upscayl)
18. Safari dark mode (Noir, Dark Reader)
19. Finder contextual toolbox (PowerClick, Command X)
20. Focus dimmer (HazeOver)
21. Network diagnostics (Network Radar)
22. Performance monitor (iStat Menus)
23. Media metadata editor (Mp3tag, MediaInfo)
24. Keyboard sounds (Klack)
25. Screen annotation (Presentify, Pro Mouse)

## Selected ten independent apps

| Priority | Working name | Job | First narrow proof |
|---:|---|---|---|
| 1 | ArchiveFlow | Archive manager | Create a ZIP and inspect entries |
| 2 | PhotoTidy | Photo cleanup | Identify duplicate images without deleting originals |
| 3 | Reclaim | Storage recovery | Find the largest files in selected folders |
| 4 | ShareReady | File compression | Make a JPEG fit an explicit byte budget |
| 5 | ClipFlow | Clipboard history | Opt-in, searchable in-memory text history |
| 6 | QuietWeb | Browser distraction blocking | Safari content-blocker extension |
| 7 | ScreenText | OCR | Extract text from screenshots locally |
| 8 | WorkspaceFlow | Workspace restoration | Capture and reapply accessible window geometry |
| 9 | VoiceLocal | Audio transcription | Imported audio, on-device-only recognition |
| 10 | CutFast | Lossless video trimming | Passthrough export for supported media |

Names are placeholders pending trademark, ASO and bundle ID review. Remote desktop and proxy have strong demand but maintenance/security/distribution costs; workspace automation also has accessibility and sandbox constraints. File utilities first: ArchiveFlow → ShareReady → PhotoTidy → Reclaim; do not equate concurrent coding with a commitment to launch everything.

## Economics and falsification

$9.99 x 0.85 = $8.4915 before tax/refunds/operating costs if eligible for Apple's 15% program. At 100/500/1000/5000 purchases per app per month across ten apps, annual proceeds are $101,898 / $509,490 / $1,018,980 / $5,094,900. At 10% conversion, proceeds per install are ~$0.85. These are scenarios, not forecasts. Prioritize organic App Store search, search engine pages, demos and cross-promotion.

Collect date-stamped raw top-200 chart data across 20 markets for 90 days if accessible; separate universal iOS purchases from Mac-native demand, compare persistent ranks by price, assess reviews and free substitutes, and preserve raw inputs and methodology. Test at least three landing pages with actual high-intent visitors; a provisional 5 paid/refundable commitments per 100 qualified visitors is a signal, not a guarantee. First launch experiment: 100 organic paid copies in 30 days, alongside impressions, conversion, refunds and support burden. Stop/narrow if qualified traffic and conversion evidence fail to justify work. Do not take payment before authorization and actual delivery/refund terms.

The strongest counterargument: incumbents' distribution and accumulated trust, free OS features, and hidden substitutes outside the App Store dominate feature parity. The largest market is not necessarily the largest *capturable* market. Confidence high in category-level demand, moderate in opportunity ordering, low in specific sales forecasts.
