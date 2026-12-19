# Reclaim — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Locate the largest ordinary files inside an explicitly selected folder. Target ordinary Mac users with a high-intent, occasional need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Selected-folder logical-size analysis with file-extension and largest-subfolder summaries, name/type/size/folder/"untouched for" filters, sortable columns, Quick Look and explicit CSV export (with a `last_modified` column, ISO 8601 UTC). Also shows file-system-reported allocated blocks when available for regular files. APFS clones may share blocks, so per-file allocation can overlap; it is not a recoverable-space estimate. No automatic deletion. Paths in CSV are sensitive; export only on request.

## Acceptance
Compare counts and logical bytes to independent fixtures. Test regular and sparse-file allocation, unavailable allocation metadata, APFS sharing indications and source changes during scan; inspect CSV escaping and formula-like basenames. Never present per-file allocated bytes as recoverable space.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.

Implementation update (mac-improve 20261216-0035): the host now has menu/keyboard actions, folder drag-and-drop with explicit refusals, localizable UI copy in nine languages, accessible row sentences and deterministic type-ranking summaries. Reclaim still never deletes files and presents logical bytes separately from optional reported allocation. Full-volume accuracy, APFS shared-block totals, signed runtime behavior and local-language review remain unverified.
