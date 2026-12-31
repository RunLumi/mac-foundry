# runlumi.app/mac-apps

Static Astro site served at <https://runlumi.app/mac-apps/> by the `runlumi-mac-apps` Worker (`wrangler.jsonc`).

## What is on it

| URL | Source |
| --- | --- |
| `/mac-apps/` | `src/pages/index.astro`: every app, grouped, with the live app featured |
| `/mac-apps/<slug>/` | `src/pages/[slug].astro`, one page per file in `src/data/facts/` |
| `/mac-apps/guides/<slug>/` | `src/pages/guides/`, listed in `src/data/guides.ts` |
| `/mac-apps/about/` | `src/pages/about.astro`: maker, publisher, how apps are built and tested |
| `/mac-apps/sitemap.xml` | every indexable URL with `lastmod` and screenshot images |
| `/mac-apps/llms.txt`, `llms-full.txt` | plain-text summaries for language-model crawlers |

Each page carries a self canonical, Open Graph and Twitter tags with a PNG share image, and JSON-LD (`src/lib/schema.ts`): Organization, WebSite, WebPage, BreadcrumbList, SoftwareApplication and FAQPage, plus TechArticle on guides. The root site's `robots.txt` already lists this sitemap.

## Where facts come from

- **`src/data/facts/<slug>.json`**: what each app does, drawn from `Apps/<App>/PRODUCT.md`, its entitlements, `project.yml` and shipped localizations. Each file lists its `sources`. Features must be in the build; anything planned goes in `limits` or nowhere.
- **`src/data/releases.json`**: the only place a price, store link or version may appear. An app without an entry is shown as in development, with no price, offer or store link (the tests enforce this).
- **`src/data/media.ts`**, **`public/shots/`**, **`public/icons/`**: captures of real builds on synthetic data and icons from each `AppIcon.appiconset`.
- **`src/data/sections.ts`**: links to the other runlumi.app sections, shown in every footer and in `llms.txt` (a test checks both).
- **`src/data/site.ts`**: publisher, support links and `CONTENT_UPDATED`. Bump the date when facts change.

Never add ratings, reviews, user counts, compliance claims or features that are not shipped.

## Commands

```bash
npm ci
npm run build          # writes dist/mac-apps
npm test               # facts rules and built-page checks (run after build)
npm run check:store    # compares releases.json with the public Mac App Store; run before every deploy
CHROME_BIN=/path/to/chrome npm run og   # re-render public/og/*.png after facts, releases or icons change
npm run images                          # write the -112.png icons and -800.jpg screenshots (macOS sips)
npm run indexnow                        # resubmit to Bing and other IndexNow engines (npm run deploy already does)
```

## When an app goes on sale

1. Add it to `src/data/releases.json` from the App Store lookup (`https://itunes.apple.com/lookup?id=<id>&country=us`), with the store's language codes.
2. Find the commit the released build came from (`docs/execution/SESSION-LOG.md`) and compare the app's sources with it. The facts file may list only what that version has; main is often newer. Put merged work it lacks in `notInThisVersion`: the tests keep those phrases out of the facts file. They do not read guides or pictures, so check those by eye.
3. `npm run og && npm run build && npm test && npm run check:store`.
4. Deploy (founder-approved): `npm run deploy` from this folder. It builds, tests and checks the store, deploys with the locally installed wrangler (it will not download one), then submits the sitemap to IndexNow once the key file is live, retrying for about 25 seconds.

`npm run check:store` fails when an app in `bundleIds` is on sale but missing from `releases.json`, or when a listed price, version, name or language list changed.
