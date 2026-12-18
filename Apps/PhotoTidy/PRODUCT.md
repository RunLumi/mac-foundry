# PhotoTidy — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Find byte-identical images and review visually similar candidates in a chosen folder without silently deleting anything. Target ordinary Mac users with a high-intent, occasional need. Validate usefulness and willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Exact byte duplicates plus separate, bounded dHash visual candidate pairs with in-memory thumbnails (up to 1,000 images, 500 displayed pairs). Sensitivity thresholds are Strict 3, Normal 6 and Broad 10. A synthetic resize fixture appears only at Broad; rotation and real-world precision/recall are unvalidated. Similarity is a heuristic, not proof of duplication or a deletion recommendation. From the exact-duplicate tab only, the user may choose one file and confirm moving it to Finder Trash; the app rechecks size and SHA-256 under file coordination before that move. No automatic deletion or Photos library changes.

Next-version additions on main (2026-12-14, not yet in a store build): Review menu with ⌘1/⌘2, Rescan (⌘R), drop one folder to scan, closeness words and pixel-size facts on the Similar bench, VoiceOver sentences, and the interface in ten languages. Closeness words describe the fingerprint distance only; they are not a duplicate verdict.

Further next-version additions (2026-12-18, not yet in a store build): creation date per exact copy with an "Oldest copy" date label (a fact, not a recommendation), results kept after a Trash move (only the moved file leaves its group), pair stepping with ⌘[ / ⌘] and Reveal Both in Finder, plural-correct summaries, and six more interface languages (16 with English).

## Acceptance
Test exact and perceptual candidates on a representative labeled image corpus, measure false matches and recall at each threshold, skipped files and source hashes; review thumbnail orientation and accessibility. For cleanup, test cancellation, one-file selection, confirmation, stale-source/hash rejection and unchanged source bytes using a fake Trash mover. Separately validate Finder Trash behavior in a controlled macOS runtime before claiming cleanup acceptance. Existing synthetic checks are behavior tests, not accuracy estimates.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
