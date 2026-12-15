# WorkspaceFlow — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Capture and reapply the positions and sizes of eligible running app windows. Target ordinary Mac users with a high-intent need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Session snapshots of current running regular apps, same display geometry, maximum 20 apps and 60 windows. A snapshot can be explicitly exported/imported as user-owned JSON; ClipFlow does not retain layouts. Requires macOS Accessibility authorization. Only titled, uniquely matched, non-minimized windows; app processes must still be running. Before Accessibility calls, imported frames are checked against visible display bounds; fully off-screen frames are skipped, partly visible edge frames remain eligible. Does not launch apps, move Spaces or restore fullscreen windows. Some apps reject positioning. Distributed by Developer ID only, without App Sandbox, because Apple forbids Accessibility control of other apps from sandboxed apps; not eligible for the Mac App Store (decision 2026-12-08, see RELEASE-EVIDENCE.md).

## Acceptance
On a signed development Mac, explicitly allow Accessibility; capture two regular app windows, move them, restore and independently measure frames. Deny/revoke permission, change display geometry, close/reopen windows, use duplicate titles, and test unsupported apps. Report partial outcomes without claiming all restored.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.
