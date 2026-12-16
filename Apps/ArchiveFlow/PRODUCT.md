# ArchiveFlow — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Create a portable ZIP or inspect its directory without opening its contents. Target ordinary Mac users with a high-intent, occasional need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Bounded ZIP32 STORE/DEFLATE creation, central directory preview and CRC-checked extraction of flat regular files into a new folder. Rejects path traversal, nested paths, special files, duplicate names, encrypted/unsupported entries, oversized expanded data. No RAR/7z, ZIP64, directory archives, encryption or claims of untrusted archive safety beyond these checks.

Since 2026-12-13 (source, not yet in a store build): files can be dropped onto the window (one ZIP is inspected instead), the list is appended to and edited, and each file is checked before Create with the writer's own rules. Interface in English plus de, es, fr, it, ja, ko, pt-BR, zh-Hans and vi (machine-drafted, not native-reviewed).

Since 2026-12-16 (source, not yet in a store build): Quick Look (Space/⌘Y) and Show in Finder on list rows, a suggested Save name, a read-back of the saved ZIP (byte comparison and CRC check), Create's reason on hover and to VoiceOver, and six more interface languages: zh-Hant, nl, pl, tr, sv, id (machine-drafted, not native-reviewed).

## Acceptance
Test with independent unzip, corrupt CRCs, traversal, symlinks, ambiguous Unicode names and expanded-size caps; verify no overwrite and cancellation.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
