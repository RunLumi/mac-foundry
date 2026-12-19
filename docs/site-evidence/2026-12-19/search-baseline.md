# runlumi.app/mac-apps: search baseline, 2026-12-19

Recorded the day the redesigned site went live (PR #108, deployed 2026-12-19),
before any search engine could have recrawled it. Re-run the same queries
later and compare.

## Method

Web search (US index), standard mode, 2026-12-19, signed-out tool search, not
Google Search Console. One run per query; positions in a single search are
noisy and personalised results are not represented.

| Query | runlumi.app/mac-apps in results? | What ranked instead |
|---|---|---|
| compare two contracts offline mac app | No | Mac App Store listings (DocCompare, PDF Diff, Text Compare, Compare, FileDuel), flaviocopes.com PDF Change Finder, SpotDraft help |
| compare PDF and Word documents on Mac redline | No | Microsoft Word "Compare and merge" help, Litera Compare (AppSource), Draftable, PDFelement, UPDF, Smallpdf, TidBITS forum |
| runlumi mac apps | No | Unrelated "Lumi" products (MacUpdate, WebCatalog) |
| "Redline: Compare Documents" Mac App Store | No; the Redline store listing itself did not surface either | DocumentCompare, Delta, Text Compare, PDIFF, PDiff Express 2 |

## What this means

- The site and the Redline listing have no measurable search visibility yet.
  Nothing on this page is a ranking claim.
- The comparison set for Redline's primary query is mostly Mac App Store
  listings priced USD 11.99-39.99 and Word's built-in Compare.
- Whether any app becomes users' first choice can only be judged from data
  collected after indexing: Search Console and Bing Webmaster impressions,
  clicks and average position per query, and App Store Connect product-page
  views, conversion and units for Redline.

## Steps taken the same day

- `robots.txt` on runlumi.app already lists `https://runlumi.app/mac-apps/sitemap.xml`.
- IndexNow submission of the 25 sitemap URLs (`npm run indexnow`), result
  recorded in PR #111's comments.

## Not done (founder decisions)

- Google Search Console and Bing Webmaster Tools verification for
  runlumi.app: both need the account owner to sign in.
- A link to /mac-apps/ from the runlumi.app homepage and a Mac apps line in
  its llms.txt: that site's positioning is governed by its own strategy,
  and a merge there is a production release.
