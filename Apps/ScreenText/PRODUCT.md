# ScreenText — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Extract editable text from a screenshot or still image on this Mac. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
User-selected still images or a pasted screenshot; no screen recording, global hotkey or direct screen-region capture. Vision OCR, up to 64 MiB input and 40 megapixels, downsampled to at most 4096 pixels on the long edge. The language picker offers Auto and only configured languages that the installed Vision request reports as supported. After recognition, a 1600-pixel-capped JPEG preview of the same oriented source appears beside editable text; it stays in memory and is cleared with the job/window. Reading order and accuracy may vary; no layout reconstruction or translation.

## Acceptance
Recognize a synthetic screenshot with known text, compare character errors, test orientation, malformed and oversized images and cancellation. Verify only explicit copy/export leaves the window.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.

Implementation update (mac-improve 20261216-0135): added the ScreenText menu/keyboard path, one-image drag-and-drop with explicit refusals, localized host chrome in nine languages, accessible status/preview/editor labels and a character/word/line counter. OCR accuracy, privacy and memory limits are unchanged; real-screenshot accuracy, signed runtime behavior and local-language review remain unverified.

Implementation update (mac-improve 20261220-0439): Join Lines (⌥⌘J) reflows wrapped OCR lines into paragraphs on request, and Revert to Recognized Text restores the exact Vision output. The recognition language picker names languages in the interface language and remembers the choice (falling back to Auto when Vision no longer offers it). Save text suggests a name from the source image. Interface languages: 13 (adds Dutch, Polish, Turkish, Swedish). OCR, privacy and memory limits are unchanged; translations are not native-reviewed.
