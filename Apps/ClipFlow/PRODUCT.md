# ClipFlow — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Recover recently copied text from an explicit, temporary clipboard history. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Opt-in process-session text capture, at most 100 entries of 32,768 characters each, with up to 20 pins. The menu-bar icon shows capture state; capture can continue after the main window closes and auto-pauses after 15 minutes. History stays in memory until cleared or ClipFlow quits. No launch agent, cloud, images, files, persistence, global shortcut or reliable password detection. Known concealed/transient markers are skipped; other secrets may still be captured. Pause or clear from the menu bar at any time. Since 2026-12-13 (next version, not yet shipped): History menu and keyboard recall, reading-pane facts, single-item undo of a removal, Clear Unpinned, minutes left in the session, VoiceOver row sentences and announcements, and a nine-language interface. Since 2026-12-17 (next version, not yet shipped): ⌘1–⌘9 quick recall, Copy Trimmed, copy-back status with the character count (announced), state-aware empty states with one next action, and six more interface languages (15 plus English).

## Acceptance
With synthetic clipboard strings, test opt-in, deduplication, secret-marker exclusion, menu-bar search/copy-back, pause and clear. A uniquely named system pasteboard test exercises the AppKit adapter with synthetic text without touching the general clipboard. Confirm an explicit session persists after main-window close, auto-pauses after 15 minutes, stops on pause/quit, and creates no history files or network traffic.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
