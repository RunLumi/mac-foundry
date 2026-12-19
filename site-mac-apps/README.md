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
npm run indexnow                        # after a deploy: tell Bing and other IndexNow engines what changed
```

## When an app goes on sale

1. Add it to `src/data/releases.json` from the App Store lookup (`https://itunes.apple.com/lookup?id=<id>&country=us`).
2. Check its facts file lists only features in the released version.
3. `npm run og && npm run build && npm test && npm run check:store`.
4. Deploy (founder-approved): `npx wrangler deploy` from this folder.

`npm run check:store` fails when an app in `bundleIds` is on sale but missing from `releases.json`, or when a listed price, version or name changed.
