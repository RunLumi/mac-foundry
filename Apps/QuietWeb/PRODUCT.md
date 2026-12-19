# QuietWeb — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job

Give Safari users a small, reversible way to hide selected discovery links and recommendation areas on a few distracting sites. The buyer is a Mac user who wants to keep search and intentional browsing available while reducing prominent shortcuts into feeds. Validate willingness to pay against Safari's built-in controls and free extensions before broadening scope.

## Current source scope

QuietWeb embeds two independent Safari content-blocker extensions:

- **YouTube:** CSS rules target the home recommendation grid, Shorts shelf/navigation link, and related-video panel on `youtube.com`, `www.youtube.com`, and `m.youtube.com`.
- **Social shortcuts:** CSS rules target Instagram Reels/Explore links, X/Twitter Explore/trending links, and Reddit Popular/All links on the declared site domains.

Both packs use static `css-display-none` rules. They do not block general ads, network requests, video playback, search, or whole sites. They have no user-authored rules, timers, cross-browser support or account. The extensions collect and send nothing; the host app sends anonymous usage statistics (lifecycle events only) to our own server, on by default and off in Settings. Safari must enable each extension separately. The host can ask Safari whether an extension is enabled and request a rule reload; that status does not prove that a selector still matches the site. Site markup changes may make a rule ineffective.

The app and extensions do not read or store browsing history. Static source inspection and JSON tests do not establish Safari rule compilation or page behavior.

## Acceptance

Statically validate both JSON lists, their target domains, extension identifiers, manifests, and sandbox entitlements. Then, on a clean Mac with a locally signed test build, enable each pack separately in Safari, check extension status and reload, inspect representative pages, verify expected links are hidden while search/playback/ordinary navigation still work, and disable each pack to confirm recovery. Record Safari rule compilation and observed behavior separately. If signed Safari testing is unavailable, keep the enforcement gate blocked.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.

Implementation update (mac-improve 20261215-QuietWeb): the host now exposes the Rule Pack menu shortcuts, localized chrome in nine languages, and explicit VoiceOver labels for Safari-reported state and status text. The static rule packs still hide only the declared selectors; Safari enforcement remains unverified until a signed test build is enabled, checked, reloaded, inspected on representative pages, and disabled on a clean Mac.

Implementation update (mac-improve 20261219-0438): the host can ask Safari to open a pack's extension settings (`SFSafariApplication.showPreferencesForExtension`; unverified for content blockers on a signed build). It shows both packs' last Safari-reported state, re-checks when the user returns from Safari, and ships host chrome plus extension descriptions in 15 languages. No network, account or data collection was added; rule scope is unchanged. (Later the same day, 2026-12-19, the host app gained default-on usage statistics; the extensions are unchanged. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).)
