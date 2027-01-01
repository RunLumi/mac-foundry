# Mac Foundry agent contract

## Major updates and honest reviews

Every existing and new product must pass the review check before release. Include prototypes when they graduate to distribution. A shared suite uses one budget. Run `python3 review_check.py --all` for inventory, or pass one product directory to check a release. A source check cannot prove UX. Run the product's tests and verify the upgrade on device.

- Ship a localized, accessible, dismissible What's New sheet for substantial user-visible improvements a few times a year. Use a monotonically increasing curated milestone ID, independent of patches. Seed the current ID silently on first install or unknown history. On upgrade show only the newest unseen milestone once, at a safe resting screen. Persist the seen ID separately. Never cover a deep link, active work or play.
- Dismissal returns to the product. Only consider a native request after a subsequent saved task or finished round and an idle foreground transition. Require three completions on three distinct local days. Count losses equally. Suppress while any UI competes, during sensitive flows, onboarding, errors and purchases. Atomically reserve before calling, once per version and at least 120 days apart across updates. No retry on failure or suppression. Never infer a rating or submission.
- Keep Send feedback available independently in Help or Settings. Include a user-initiated Write a review link to the correct store listing where allowed. No custom pre-prompt, testimonials, sentiment filter, incentives or score target. Child-directed and unsupported channels skip solicitation and use permitted support only.
- Compare aggregate ratings and written reviews per 1,000 downloads across similar release windows alongside retention and complaints. Stop intrusive prompts if experience worsens. Never log individual ratings.

Record evidence in each product's `review.json`. Keys are channel names (apple, play, microsoft, child, direct). Include every shipped channel. Each value maps whatsNew, feedback, tests and, for store channels, native and writeReview to repository-relative source paths. Include wiring as a path inside the product. For child/direct include reason explaining the exception. Tests must cover first install, patch, upgrade, restart, suppression and cooldown. Reviewers must verify channel coverage, evidence and accessibility.

## Submit after the automated tests (owner, 2026-12-25)

The owner's words, in chat on 2026-12-25: "submit all games", then "update agents.md files to submit apps/games into store after automation test, after apps are reviewed by app/android to check for complaint we will continue upgrade and test the app in testflight".

**This section comes before every release gate below and in the release documents where they differ.**

- **Submit once the automated tests pass.** A product goes to the App Store and Google Play as soon as this repo's automated checks pass on the exact commit and a signed build of that commit is uploaded. This holds for new products and updates, apps and games. No further word from the owner is needed.
- **Not needed before submission any more:** a screen check on a simulator or device by an agent, physical-device QA, rubric scores, player or user tests, native review of translations, and side-by-side runs against rivals. Record each as "not checked" in the product's `publishing_status.json` and release record. Never record it as passed.
- **Testing continues after the store's answer.** Read what Apple and Google say first. Then keep improving and testing the product in TestFlight (and Play's test tracks) and ship the fixes as updates.

What this does not change (the agent's reading of the owner's words; ask the owner if a case is unclear):

- Store answers stay truthful: privacy labels match the telemetry in the build, age rating and declarations match what the product does, and the listing claims nothing the build lacks.
- Screenshots come from the real build, made by this repo's own scripts. No invented screens.
- A failed automated check, a failed build or a known crash still blocks the submission.
- No near-copies of our own or other products, and no fake reviews, ratings, evidence or test results.
- Signing in, passwords, 2FA codes, CAPTCHAs, payments and new account agreements stay with the owner.
- Tell the owner about every new rejection or account warning. Resubmit a rejected product only with a changed build or changed store information that answers the store's point.

## App Store banners and screenshots must be superb (owner, 2026-12-31)

The owner's words, in chat on 2026-12-31: "ios app have new banners in app connect, please note into agents.md files to MUST HAVE these banners , make sure banners and screenshot are superb, insanely beautiful , using codex img gen skill . visual are keys to have good download".

Apple shows these banners only for iPhone and iPad apps (iOS 27 and iPadOS 27 or later). So the banner rule applies here to any product with an iPhone or iPad version. The picture quality rules below apply to every Mac listing too.

**Every iPhone and iPad listing must have both banners: the product page header and the search results image.** Apple treats them as optional. We do not.

- **New products and updates:** add both banners to the version before you submit it. A missing banner blocks the submission.
- **Products already live:** no new version is needed. Upload the banners to Asset Library in App Store Connect and submit them for review on their own. Once approved, choose them for the live version under Header and Search Results.

| Banner | Size in pixels | Safe area for key art | File |
| --- | --- | --- | --- |
| Product page header | 3840 x 1646 | 1646 x 661 at x 1097, y 493 | PNG |
| Search results | 1920 x 1280 to 3840 x 2560 | 2168 x 1030 at x 836, y 765 (at the largest size) | PNG or JPEG |
| Universal (one file for both) | 5244 x 2950 | 1402 x 962 at x 1921, y 660 | PNG |

No transparency or alpha channel. Two separate banners usually do each job better: the header sets the mood, and the search image shows at a glance what the product does. Check [Apple's sizes](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications/) before exporting, because they can change.

**How to make them**

- Make the banner art with the Codex `imagegen` skill, in its built-in `image_gen` mode. Send it no personal data.
- Start from the product's own `DESIGN.md`: its palette, type and signature object or moment. No two products may share a banner composition, and none may look like a stock template.
- Show one clear idea with one focal point inside the safe area. Let the background art fill the rest.
- Generate several different directions, compare them side by side and refine the best one. Do not ship the first result.
- Prefer art without words, so that one file works in every language. If words help, use one short phrase, set it in the product's own font (not drawn by the image model) and localize it.
- If the generated image is smaller than Apple's size, upscale it, then check it at 100% for blur, artifacts, broken shapes and false lettering.

**Screenshots**

- The screen inside every screenshot comes from the real build. Use `imagegen` only for the background and art around it. Never use it to draw, repaint or improve the app's interface.
- Lead with the strongest real moment. The first three matter most, because they can show in search results. Keep captions short.
- Icon, banners and screenshots must look like one family.

**Before submitting**

- Look at every picture at full size and at search-result size. Then use Preview in App Store Connect for iPhone and iPad, both orientations, light and dark. Redo anything that is cropped, hard to read, generic or merely acceptable.
- Leave out prices, discounts, web addresses, copyright symbols, awards, Apple badges, other platforms' logos and claims the build does not support. Pictures must suit a 4+ rating, whatever the product's own rating ([guideline 2.3](https://developer.apple.com/app-store/review/guidelines/), [Apple's asset advice](https://developer.apple.com/app-store/asset-best-practices/)).
- Keep the prompt, the source image and the final export in the product's store folder.
- The repo's store scripts do not upload these banners yet (checked 2026-12-31). Use App Store Connect in the browser, or add support through the App Store Connect API.

## First priority: complete the 250-app queue

Founder direction, 2026-12-23: working through the [250-app research queue](ideas/top-250.md) ([CSV](ideas/top-250.csv), [comparison research](ideas/research-250.md)) is the studio's first priority. It takes precedence over other portfolio work, new utility scope and site polish when choosing what to do next.

- **Work in rank order.** Start at the lowest-ranked entry that is not yet resolved. Rank 1 is [CueSheet](strategy/decisions/0004-build-cuesheet-before-gate.md), which stays the active validation candidate until a recorded decision moves it on.
- **Resolve every entry.** Each of the 250 ends in exactly one recorded disposition: shipped as a standalone app, folded into an existing app or suite as a mode or activity, parked with the reason, or rejected with the evidence. Update `disposition` in `ideas/top-250.csv` and the matching row in `ideas/top-250.md` in the same PR as the work.
- **Use the existing path for each entry:** overlap check against the [idea registry](ideas/README.md) and `Apps/*/PRODUCT.md`, DISCOVERY.json and validation brief, competitor comparison, then the production gate, then build and release under the gates below.
- **Batch the research, not the builds.** Agents may run discovery, competitor research and validation briefs for several upcoming entries in parallel so the queue keeps moving while one product is in launch development.
- **Track progress** at the top of `ideas/top-250.md`: counts per disposition, the current entry and the next three.
- Queue rank confers no approval and no measured demand. The rules below (production gate, one active launch product, founder-only offers and payments, release gates) still apply to every entry.

## Strategy first

Use the [Rogue Amoeba operating model](strategy/STRATEGY.md#operating-model-for-the-next-250-opportunities) and the 250-app queue above for portfolio decisions. Keep [CueSheet](strategy/decisions/0004-build-cuesheet-before-gate.md) as the sole next-app validation candidate until a recorded decision changes it.

Read [strategy/STRATEGY.md](strategy/STRATEGY.md) and [strategy/README.md](strategy/README.md) before choosing what to build. Where any other document disagrees on product, price, segment or scope, the strategy wins ([decision 0001](strategy/decisions/0001-adopt-strategy-v1-1.md)).

- Demand before invention. Do not scaffold a new app or start new feature scope for an unvalidated product. A niche earns engineering only by passing the production gate in [strategy/LEDGER.md](strategy/LEDGER.md): score ≥ 70 and ≥ 3 independent paid commitments. Demo work for a shortlisted niche is allowed when it is limited to what its [validation brief](strategy/validation/) needs.
- At most one product in active launch development.
- Record demand only as real events in `strategy/evidence.json`. Never fabricate commitments, sources, volumes, CPCs or prices, and never upgrade a research hypothesis into a fact. Use pseudonyms; no customer PII in the repo.
- Price per strategy §7: one-time Core; subscriptions only for genuinely recurring service after the §9 gate.
- Agents prepare research, demos and drafts. Only the founder sends offers, quotes a price to a named person, spends ad budget or takes payment.
- After editing the ledgers, run `python3 scripts/strategy.py ledger --write` and `python3 -m unittest discover -s strategy/tests`.

## Long-tail publishing and offline ASO

Plan toward **500 distinct experiences across four Foundries**, including substantive activities inside suites. The provisional share here is 50 experiences. Track standalone store listings separately. Follow the [portfolio roadmap](docs/EXCELLENCE-ROADMAP.md#long-tail-portfolio-plan) before selecting work, changing a title or preparing a store update. Existing approval and release requirements apply.

- For each listing, record market, locale, one primary search phrase, buyer or player, competing alternative and the specific job or mechanic that earns a separate product. Check existing listings for overlap. Consolidate variants that serve the same intent.
- Use DISCOVERY.json and the existing discovery portfolio. Lead with the input and deliverable. Compare “offline” with “on-device” or “local” where confidentiality matters. Keep the one-active-product limit and paid validation gates.
- For every title review, record the current name, a natural localized challenger, why offline use matters and where the term belongs. Use the title only when it improves clarity. Otherwise use a supported secondary field, screenshot or description, or omit it. Avoid repeated keywords, cloned listings and literal translations. Check each store’s current metadata rules.
- Demonstrate the advertised task disconnected on the release build, including restart and recovery. State any required initial download or activation. Preserve product identity and IDs. Record proposed edits and evidence before publishing through the normal release process.

### Search intent and direct competition

Apply this review to every new concept and every material product or listing update. Start with the most frequent, costly or frustrating problem the target user can demonstrate. Use the phrases below as search hypotheses. Choose one primary intent per locale and only supporting terms that describe the actual experience.

| Intent | Example searches | What the product must deliver before claiming it |
| --- | --- | --- |
| Offline | Offline Chess, Offline Canasta | Complete, save and resume the core activity disconnected. Disclose setup downloads. |
| No WiFi | Solitaire No WiFi | Play with Wi-Fi and cellular disabled, including a cold start. |
| No ads | Sudoku No Ads | Verify all advertised modes and tiers. If only a paid tier removes ads, name that tier explicitly. |
| Large print | Large Print Word Search | Keep the grid, clues and controls legible at larger sizes on the smallest supported screen. |
| Seniors | Card Games for Seniors | Observe older players starting, playing and recovering from mistakes without assistance. |
| Two players | Two Player Checkers | Two people can finish a match. Name the mode, such as pass-and-play, local network or online. |
| No timer | Sudoku Without Timer | Let people finish without a countdown, timeout or time penalty. |
| Travel | Airplane Games Offline | Test airplane mode, interruptions, restart and recovery during a trip. |
| Privacy | Private Offline Journal | Verify storage, backups, deletion and outbound traffic. Explain any optional sharing. |
| Professional | Offline Temperature Log | Complete a real shift offline and produce a usable record. Avoid unsupported compliance claims. |
| Local AI | Offline Voice Transcriber | Run inference disconnected on supported hardware. State model size, setup and device limits. |
| Ownership | PDF Editor No Subscription | Verify purchase terms, ongoing access and export. Name any separately billed services. |

### Product, ASO and offline acceptance tests

For each product and locale, choose **2–4 relevant modifiers** below around one unbranded task. Record the exact query, the reason someone would switch, and a build test for each promise. Lead with the natural local phrase in the title where it fits. Use the subtitle or short description to explain the benefit and screenshot one to show it. Avoid repetition, keyword stuffing and claims the shipped tier cannot prove.

| Search modifiers | Evidence required |
| --- | --- |
| offline, no wifi, no internet, works offline | From a fresh install with radios off, cold-start, complete every core flow, save, relaunch, restore and export without an account. Separately disclose and test optional downloads. Label LAN dependencies explicitly. |
| no subscription, one time purchase, no account, buy once | Keep basic local work free of recurring cloud gates. Where paid access is authorized, prefer a transparent one-time unlock and test continued offline use. |
| no ads, ad free, minimal, no bloat, fast | Open directly into a usable action in under 3 seconds on the slowest supported device. No onboarding carousel, login wall or forced interstitial. Verify ad-free claims across the promised scope. |
| private, local only, no cloud, encrypted, on device | Store locally by default. Exclude third-party ad tracking. Check traffic, logs, backup destinations and encryption boundaries. |
| offline ai, local ai, on device ai, private ai | Test inference disconnected and inspect traffic when connected. No silent remote fallback. Measure model size, latency, memory and unsupported-device behavior. |
| log, tracker, inspector, calculator, offline report | Complete a real field task and generate a usable local PDF or CSV where records are needed. |
| large print, for seniors, big buttons, high contrast, simple | Offer a preset with body text at least 18 pt or platform equivalent, generous targets and a mode meeting WCAG AAA text contrast. Check scaling and clipping. |
| no timer, untimed, relaxed, calm | Make countdown challenges opt-in for relaxed modes. Avoid energy gates and artificial waits. |
| airplane, flight, road trip, travel offline | Aim for a base download below 50 MB where feasible. Measure battery use and test preloaded packs without service. |
| two player, 2 player, same device, pass and play | Start a local round without signup or a lobby. Test private handoff and resume for both players. |

For every product with saved user data or progress, ship offline backup, tested restore and human-readable export (CSV, JSON, PDF or Markdown). Protect sensitive backups and require explicit user action for readable exports. Never dump secrets by default. Record when a stateless tool has nothing to export.

### Choosing what to build or improve

1. **Rank demand before coding.** Compare the proposed work with improving an existing title for the same audience. Record the storefront, locale, date and sources in the product brief. Favor repeated user problems with evidence of search demand, repeat use or spending. Seek two independent signals such as store acquisition data and recent reviews across competing products. Mark missing data unknown. Autocomplete, chart rank and a launch spike alone cannot establish demand.
2. **Compete with current leaders.** Before feature coding, compare 3–5 leading direct competitors. Use dated top-grossing evidence for the category and storefront where available. Otherwise mark grossing rank unknown and cite observable proxies such as charts and recent review activity. Group recent 1–3 star reviews by repeated complaint, record sample sizes and dates, and choose the most consequential recurring pain. Benchmark the frequent task in taps, time or errors and define the improvement that would justify switching. If evidence is sparse, test with users before treating the pain as established. Include the strongest free or built-in alternative and a paid leader where relevant. Record names, links, versions, prices and why each is comparable. Keep competitor names out of keyword fields. Use original branding, assets and interactions.
3. **Win a task users care about.** Reproduce a recurring complaint on the current rival where possible. Before building, write down the user, task, baseline, target improvement and stop condition. Run the same task on comparable devices and record failures as well as wins. Keep untested comparisons labeled as hypotheses. If users see no meaningful advantage, narrow the scope, improve an existing product or park the idea.
4. **Measure the result.** Compare search discovery, completion, repeat use and net contribution against the previous listing and sibling titles. Check displacement across the portfolio. Expand only when the gain persists beyond launch and meets the existing Foundry gates. Avoid separate releases for synonymous keywords.

For FormMerge, compare a 50-row batch with two invalid entries against the leading Mac alternative. Measure correction time and wrong outputs.

### Standalone listing or suite

Apply this decision to every existing product at its next update and to new proposals before scaffolding. Compare the closest sibling and a current category leader side by side. Default to an existing app, mode or themed suite when the audience, core interaction and return reason overlap. A standalone release needs an independent user need, substantial distinct functionality, a recognizable experience and an owner who can support it. A new keyword, skin, difficulty, region or rules toggle alone fails. Keep a suite coherent with shared progress or work history, direct entry to favorites and offline resume. Make it easy to reach each activity without browsing a catalog.

Record the decision, alternatives, evidence, cost and review date in the product brief. For live titles, preserve access, purchases, saves, files and accessibility. Require an explicit migration and rollback plan before consolidation. Never delist automatically. Review [Apple 4.3 and 5.6.1](https://developer.apple.com/app-store/review/guidelines/) and [Google Play repetitive content](https://support.google.com/googleplay/android-developer/answer/9899034) where applicable. Verify current SDK, privacy, ratings, testing and submission requirements per account and channel before each release.

### Product-specific design and store art

- Every app, game and suite activity needs its own design direction. Document the audience, visual reference, signature interaction, screen hierarchy and one unconventional choice that improves the job or play. Define typography and scale, contrast, spacing, controls, icons, illustration, feedback, motion and reduced motion. Reuse engines, accessibility primitives and platform conventions. Keep suite navigation predictable while giving each activity its own visual logic.
- Review first use, active work or play, completion, interruption, error and return on real target devices. Hide names, logos and color in side-by-side captures. If reviewers cannot recognize the product by layout and behavior or explain why the design helps, revise it. Benchmark time to first useful action and unaided completion against the leading alternative. Reject novelty that harms readability or recovery.
- Art-direct an original icon, screenshot sequence and every applicable banner, feature graphic, preview and promotional crop. Lead with the real outcome or playable moment, then show the distinctive interaction and a verified benefit. Use current build captures with realistic synthetic data. No invented UI, generic device mockups, placeholder art, copied trade dress or unsupported claims.
- Review each localized asset at search-thumbnail and full size, on narrow and wide surfaces. Check focal point, legibility, safe crops, contrast, text expansion and consistency with the shipped experience. Retain editable sources, rights, build ID and approved exports. Compare conversion and first-task completion after changing one asset at a time.

### Required review feature for returning users

Every eligible store build must implement a native review request at a natural pause after repeat use. Define a meaningful completion event per product. Default to three completed tasks or rounds across at least three distinct local days. Count every completed round regardless of outcome. Wait until work is saved and the user is idle. Use one shared budget across a suite, never one per mode.

- Persist only local day counts, completion count, last attempt date and version. Reserve the attempt atomically before invoking the API. Allow at most one attempt per version and one per 120 days across updates, whichever is stricter. Respect platform suppression. Never retry on dismissal, failure or an invisible prompt. A new attempt requires a later qualifying session after both limits expire.
- Never interrupt launch, onboarding, active tasks, purchases, sensitive workflows, errors or permission dialogs. Never use notifications, custom rating dialogs, satisfaction screening, rewards, positive-only selection or requests for a specific score. Keep support available to everyone. Suppress requests in child-directed contexts and where channel rules prohibit them. Record channel exceptions and use optional user-initiated feedback for unsupported builds.
- Document the trigger, platform integration and suppression cases. Verify fresh install, eligible return, loss or win, duplicate events, restart, update, offline operation and unavailable API. A request is neither a guaranteed display nor a submitted review. Use aggregate store reports for ratings and written reviews per 1,000 first downloads over comparable periods. Monitor return rates and complaints. Disable intrusive triggers if experience deteriorates.

Use [StoreKit RequestReviewAction](https://developer.apple.com/documentation/storekit/requesting-app-store-reviews) for Mac App Store distribution. FormMerge should pair the field mapping with a live document proof. Ask after a completed batch when the user has returned to the project list.

## Offline-first product strategy

Choose recurring jobs where working locally removes a real obstacle such as an upload restriction, poor connectivity, latency or loss of access. In the validation brief and discovery record, name the user, current workaround, local input, expected result and measurable advantage over the best alternative. Reject a proposal whose only advantage is an offline badge.

- Keep launch, the core task, saving, reopening and applicable export or recovery usable without connectivity, a service account or a live license check after documented setup. Disclose any initial activation or asset download before users commit. Test first launch separately.
- Prefer deterministic local code, then on-device inference where it improves outcomes. Document device limits, model size and recovery from interrupted downloads. Never silently switch to remote processing.
- Keep network features optional and isolated. Document the destination, purpose, data sent and failure behavior. Require informed opt-in before sending content. Usage telemetry follows the [usage telemetry rule](#telemetry-how-to-set-it-up-the-right-way); nothing else is sent by default. Respect the sandbox. A timeout, revoked permission or unavailable service must leave local work intact.
- Before release, run the [offline checks](docs/EXCELLENCE-ROADMAP.md#offline-release-checks) on the shipping build. Record missing evidence as unverified. Block release for a broken core path, data loss or undisclosed transmission. Limit public claims to the tested scope.

## Idea intake registry

Use the shared [idea registry](ideas/README.md) for incoming concepts. Keep new entries unvalidated, retain their source IDs, and link any overlap to `strategy/opportunities.json` or an existing `Apps/*/PRODUCT.md`. The registry does not change opportunity scores, recorded evidence, the one-active-product limit, the 70-point gate or the requirement for three independent paid commitments.

## Offline-first long-tail SEO / GEO / ASO (2026-12-10)

Read [The Long Tail of Professional Workflows](strategy/OFFLINE-DISCOVERY.md) before scope, naming, marketing or release. Register existing/new projects in strategy/discovery/portfolio.json and create app-owned DISCOVERY.json using the template before new scope. Exact query, market, language, evidence source, competitor gap, buyer outcome and falsifiable test precede code. Distinguish Mac demand from iOS or web proxies. Offline/local claims require actual signed-build tests and documented exceptions; do not imply compliance. Map reviewed local-language metadata, real screenshots and public product facts to the tested workflow. One primary intent owner per market/locale/channel; no duplicate apps or doorway sites. Run python3 scripts/discovery.py and strategy tests; commercial QA also checks the discovery record. Preserve score ≥70, three independent paid commitments, at most one active product, parked lifetime track, one-time Core and all founder approval/security gates. No new spend, outreach, payments, store submission or public deployment. Usage telemetry is mandatory, not optional: see [usage telemetry](#telemetry-how-to-set-it-up-the-right-way).

## Telemetry: how to set it up the right way

Founder decision, 2026-12-19: [decision 0004](strategy/decisions/0005-default-on-telemetry.md) (the file is numbered 0005). What is sent and how the client behaves: [docs/TELEMETRY.md](docs/TELEMETRY.md). Cross-repo checklist: https://github.com/RunLumi/telemetry/blob/main/docs/ADOPTING.md.

**Policy**
- Mandatory in every app. On by default with no prompt in a configured build. Settings has "Share anonymous usage statistics"; turning it off persists and erases the unsent queue and install id. A build without configuration stores and sends nothing and the switch says so.
- Anonymous, first-party only, no content (file names, paths, text, titles, clipboard, audio, OCR, browsing data, hardware or advertising ids). No third-party analytics, crash or attribution SDK. Never remove TelemetryKit from an app.

**Wire a new app**
- `python3 scripts/foundry.py new <Name> --bundle-id com.runlumi.<name>` wires it. There is no skip flag. It generates:
  - in `project.yml`: the `TelemetryKit` package product and `configFiles: Telemetry.xcconfig`;
  - `Telemetry-Info.plist` (the four `FoundryTelemetry*` keys) and `Sources/Telemetry.swift` (`TelemetryPolicy`, `TelemetryRuntime`, `TelemetrySettingsPane`);
  - `TelemetryRuntime.start()` in `App.init()` and `Settings { TelemetrySettingsPane() }`;
  - `com.apple.security.network.client` in `App.entitlements`, and the collected-data entries in `Resources/PrivacyInfo.xcprivacy`.
- By hand:
  - Add the app to the `network-entitlement` list in `docs/TELEMETRY.md`. A test compares it with the real entitlements.
  - Declare any extra event and its enumerated string values in `Telemetry.swift`, call `TelemetryRuntime.controller.track(...)`, and update listing, privacy and in-app text in the same PR.
  - Replace "no network" and "no analytics" claims. Keep "no account", "no ads", "your files stay on your Mac".
- An existing app: `python3 scripts/foundry_telemetry.py wire <App>` does the project files. Add `start()` and the Settings pane to its App by hand.
- A sandboxed app needs `network.client`. An unsandboxed app (`ENABLE_APP_SANDBOX: NO`, like WorkspaceFlow) needs none.
- Extensions (Safari content blockers) get no network entitlement, no TelemetryKit link, no telemetry code and an empty `NSPrivacyCollectedDataTypes`. Only the host app sends (QuietWeb).

**Configuration**
- Three variables: `TELEMETRY_ENDPOINT` (base URL, `https://telemetry.runlumi.app`), `TELEMETRY_KEY` (shared ingestion key, base64url, 43 characters), `TELEMETRY_KID` (key id, currently `v1`). `scripts/telemetry_config.py` validates them and never prints them.
- Local release: with the three exported in the shell, `python3 scripts/telemetry_config.py write` creates the gitignored `Telemetry.local.xcconfig` at the repo root (mode 0600). Every app's `Telemetry.xcconfig` includes it with `#include?`.
  - The file holds a bare host, because `//` starts a comment in xcconfig. The script normalizes the URL.
  - `telemetry_config.py check [App]` exits 1 when unconfigured. `verify <App.app>` checks a built bundle without showing values.
- `python3 scripts/foundry.py archive <App> --team <ID>` stops with "No telemetry configuration" when the endpoint or key is missing. The only opt-out is `--without-telemetry`. Use it only when the owner says so: that build sends nothing.
- Release CI: `.github/workflows/release-build.yml`, manual dispatch only.
  - It reads the repository secrets `TELEMETRY_ENDPOINT`, `TELEMETRY_KEY`, `TELEMETRY_KID` in its "Write telemetry configuration" step, builds unsigned Release apps, runs `verify`, then deletes the file.
  - No other workflow may read `secrets.TELEMETRY_*`. A test enforces it.
- Release builds report `production`, Debug builds `development`; the config files never set the environment. CI, previews and tests get no real key. Unit tests hosted by the app get an inert controller.

**Guard tests**
- `python3 -m unittest discover -s scripts/tests -v` runs `scripts/tests/test_telemetry_wiring.py` (22 tests, under a second).
  - It checks every app and a fresh scaffold for wiring, entitlements, extensions, the docs list, translations of the switch and the privacy manifest. It also checks for no analytics SDK, secrets read only by the release workflow, and config validation.
  - No CI workflow runs it. Run it before every PR that touches an app, an entitlement, a workflow or `docs/TELEMETRY.md`.
- `swift test` covers `TelemetryKitTests` (CI step "Shared package tests").
- The `smoke` job in `.github/workflows/ci.yml` builds every app and runs every app's `bundle.unit-test` target. An app test that still pins the old "no network" claim fails it. QuietWebRuleTests did, fixed in #115: the host expects `network.client`, the two extensions expect none. Search `Apps/*/Tests` for entitlement and network assertions when you add the entitlement.

**Identity and disclosure**
- App id is `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml`, lowercased by TelemetryKit. One per app; a new id is a new app on the service. Existing apps use `com.runlumi.<name>`.
- `Apps/<App>/Resources/PrivacyInfo.xcprivacy`: tracking false; Product Interaction and Device ID, not linked, purpose Analytics.
- Mac App Store "App Privacy" answer: "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)", not used to track.
  - Record it in the app's listing file (`STORE-LISTING.md`, `APP-STORE.md` or `APP-STORE-SUBMISSION.md`, whichever the app has) and in its `RELEASE-EVIDENCE.md`.
  - Portfolio notes: `docs/APP-STORE-LISTINGS.md`, `docs/APP-STORE-SUBMISSION.md`, `docs/execution/APP-PRIVACY-DRAFT.md`.
  - Re-run G10 in `docs/RELEASE-GATES.md` on the signed build. The owner enters App Store Connect forms by hand.

**Do not**
- Print, log, echo, paste or commit the endpoint, key or key id, or `Telemetry.local.xcconfig`. Tests use made-up values. Never put the admin token in an app, a script argument or a log. If a real value is missing, stop and ask the owner.
- Read the owner's key backup.
- Send an event, property key or string value outside the app's `TelemetryPolicy` allowlist, or add one, without the owner's approval. Expose no general `track(anything)`.
- Bypass the package age guard (the owner's machine blocks packages published in the last 7 days); ask the owner. Add no dependency, entitlement or network destination silently.
- Call telemetry done without saying what was not checked: a real send to the live service, signed or sandboxed builds, real devices, store form entry, native review of translations.

## Required for every change

These are required, not recommended. A change that skips one is not done and must not be merged; say which one is missing and why.

1. **Skills: load the right ones first.** Before writing or reviewing code, load the skills that fit the task from [Skills for Mac Foundry work](#skills-for-mac-foundry-work). The taste skill is required for every UI change. Name the skills used in the PR description.
2. **Unit tests: write and run them.** Every new or changed behaviour gets unit tests in the same PR: `swift test --enable-code-coverage` for shared modules, and the app's `<App>Tests` target for app code. Every app has a unit test target. All tests pass. Report coverage measured with `scripts/measure_coverage.sh`. Coverage never drops, and the target is 100% ([docs/COVERAGE.md](docs/COVERAGE.md)).
3. **UX tests: run them on the real build.** Every UI change runs the app's XCUITest suite, including the accessibility audit, in light, dark and empty states (`scripts/run_accessibility_audits.sh`). Flagged contrast is measured with `scripts/measure_contrast.swift`. A new workflow or interaction gets an XCUITest that drives it end to end, keyboard path included. Capture before and after screenshots of what changed.
4. **Report results honestly.** Put the actual commands, pass and fail counts, coverage numbers and screenshots in the PR. Anything not run (VoiceOver, Increase Contrast, light mode on a dark-mode machine, missing hardware) is listed as unverified, never implied as passed.
5. **Merge without waiting for CI.** Once the checks above have run locally on the final commit, review is done and the PR has no conflicts, merge it (`gh pr merge <n> --squash --match-head-commit <sha>`). Do not wait for GitHub CI to finish, and do not hold a merge for queued, slow or runner-starved jobs. Check CI on the merged commit afterwards and fix any real failure on `main` with a follow-up PR. Record in the PR which CI checks were still pending at merge. CI never replaces the local evidence above, and a CI result never passes a release gate ([docs/RELEASE-GATES.md](docs/RELEASE-GATES.md)).

## Premium feel is required

Follow the [premium design standard](DESIGN.md#0-premium-feel-is-mandatory) before designing, building or reviewing UI. Load the taste skill and apply its principles through native macOS conventions. Use Apple’s Human Interface Guidelines and a relevant best-in-class reference for the workflow. Record the principle adopted and how the app expresses it in its own design.

- **Before changing UI**, update or confirm the app’s DESIGN.md with its primary work object, signature interaction, visual tokens, native keyboard path and affected states.
- **Before merging UI**, review the real build with synthetic data. Check hierarchy, alignment, legibility, focus, responsiveness and recovery in the affected states, at default and minimum window sizes. Attach evidence by commit or build and resolve observed craft defects. Follow the existing UX tests and accessibility requirements above.
- **For documentation changes**, verify the contract and links. UI acceptance comes from reviewing the implementation.

## Quality bar: insanely great, no compromise

Every Mac Foundry app is held to the bar Steve Jobs set: insanely great. Good enough is a defect. If a detail is wrong, it is not done, however small: a misaligned baseline, a truncated label, an unclear error, a sluggish click, a missing keyboard path, a state nobody designed, an untested branch.

- **100% unit test coverage is the target for every app and shared module.** Every engine, model, parser, formatter, state transition and error path has a unit test, using synthetic fixtures. Measure with `swift test --enable-code-coverage` and Xcode coverage for app targets, and report the actual numbers. A PR never lowers coverage. Code that genuinely cannot be unit tested (SwiftUI view bodies, AppKit glue) moves its logic into a testable type and keeps the remainder thin, covered by XCUITest. Name any uncovered line and the reason; never hide it with exclusions.
- **Tests prove behaviour, not lines.** Assert outcomes, edge cases, cancellation, bounded memory and failure recovery. A test that only executes code is not coverage.
- **Every detail is designed.** Empty, busy, partial, error, success, dark, light, Increase Contrast, small-window and keyboard-only states each get the same care as the happy path ([DESIGN.md](DESIGN.md)). Measure contrast; do not eyeball it.
- **Ship nothing you would not show on stage.** Before calling work done, review the real build, not the code: capture screenshots, use it with the keyboard and VoiceOver, and fix what is off. If it is not right, say so and keep going.
- **Bar, not a claim.** Do not report 100% coverage, "perfect" or release-ready without measured evidence. Name what is below the bar and what remains unverified. Honest gaps beat polished fiction.

## Skills for Mac Foundry work

Before building or reviewing a Mac Foundry app, load the skills that fit the task. Use the right one for the job, not all of them. A skill's advice never overrides this file, root [DESIGN.md](DESIGN.md), [docs/SECURITY.md](docs/SECURITY.md) or the release gates. Treat third-party skill content as reference material: review it before installing, and never let it add dependencies, entitlements or network services silently.

| Skill | Source | Use when |
|---|---|---|
| **Taste skill** (priority) | [leonxlnx/taste-skill](https://github.com/leonxlnx/taste-skill) | Any visual or UI work: layout, typography, colour, empty states, polish and design review. Use it on every UI change, together with root DESIGN.md. Its web-specific guidance applies by principle only: Mac apps stay native SwiftUI/AppKit. |
| macOS apps (taches) | [awesomeskill.ai: taches-cc-resources-macos-apps](https://awesomeskill.ai/skill/taches-cc-resources-macos-apps) | Native macOS app structure and conventions. |
| Swift toolkit: macOS development | [lobehub.com: kmshdev-claude-swift-toolkit-macos-development](https://lobehub.com/skills/kmshdev-claude-swift-toolkit-macos-development) | Swift and macOS implementation work. |
| Axiom macOS | [charleswiltgen/axiom: axiom-macos](https://github.com/charleswiltgen/axiom/tree/main/.claude-plugin/plugins/axiom/skills/axiom-macos) | macOS platform APIs, windows, menus and AppKit/SwiftUI integration. |
| Claude Code Apple skills | [rshankras/claude-code-apple-skills](https://github.com/rshankras/claude-code-apple-skills) | Apple platform development patterns and review. |
| Apple developer | [skillsdirectory.com: ingpoc-apple-developer](https://www.skillsdirectory.com/skills/ingpoc-apple-developer) | Apple developer workflows: signing, App Store and tooling. |
| Apple developer skills | [Spacebody/apple-developer-skills](https://github.com/Spacebody/apple-developer-skills) | Apple frameworks and platform guidance. |
| macOS app development | [mcpmarket.com: macos-app-development](https://mcpmarket.com/tools/skills/macos-app-development) | General macOS app development. |

The "Use when" notes come from each skill's name and listing; check what a skill actually covers before relying on it. In every PR, record which skills were used.

## Engineering contract

Outcome: independently profitable, trustworthy native professional tools. First prove a buyer's painful job, then ship the narrowest reliable solution.

- **Beat the market:** When developing any app, it must be better than similar apps in the market. Research the competing apps, identify where they fall short, and make ours demonstrably superior for the buyer's workflow; do not ship a worse or merely equal alternative.
- Read root DESIGN.md, the app's PRODUCT.md and DESIGN.md, and docs/SECURITY.md before changes. Root DESIGN.md is the studio-wide desktop design contract.
- Each app must have a distinct working metaphor, signature interaction, icon and task-specific layout; reuse native interaction semantics, not a generic dashboard. Follow the root design evidence, accessibility and release gates. Never claim visual or runtime validation without actual evidence.
- Swift 6 strict concurrency, SwiftUI first; AppKit when native behavior demands it. SPM modules with explicit ownership. Never add dependencies, entitlements or services silently.
- Build an app-specific vertical slice before generalizing. Extract shared code only when two products actually need it.
- Keep sensitive inputs, OCR, model prompts, logs and temporary files local. Do not overwrite originals. Never commit customer data, credentials or certificates.
- Every feature has cancellation, bounded memory, errors, accessibility and offline tests appropriate to its risk. Use synthetic fixtures.
- Redaction, preflight and clinical notes are high-consequence workflows: no unsupported compliance claims, destructive silent fixes or unchecked AI output. Require verified export and human approval.
- Each app has independent bundle ID, SKU, versions, permissions and distribution. Always auto-release each app immediately after review passes and all applicable hard release gates have recorded evidence; do not pause for additional release authorization. Keep signing credentials scoped to the release pipeline and never committed. Never release past failed or unknown hard gates.
- **Always set automatic release, never manual (owner, 2026-12-23).** Every store submission, first release or update, goes live by itself once the store approves it. This sets the release type only: any approval an app needs still comes before submission.
  - **App Store (Mac, iPhone and iPad):** set `releaseType` to `AFTER_APPROVAL` ("Automatically release this version"), never `MANUAL`. Use `SCHEDULED` only when the owner gives a date.
  - **Google Play, if an app ships there:** keep Managed publishing off (Publishing overview) and commit the production release as `completed`. Use a draft release only where Play requires one for an app that has never been published, then send it for review from Publishing overview.
  - Read both settings back before submitting and record them. Do not use a manual release to hold a version whose checks are still open: finish the checks, then submit.
- Read docs/research/MAC-APP-EXCELLENCE-2026-12-06.md for evidence and docs/EXCELLENCE-ROADMAP.md for priorities. Keep the skill gradient, recoverability, explicit data lifecycle, and independent artifact checks central. Share engines, not generic product experiences.
- Apply docs/RELEASE-GATES.md and record exact-build evidence in each app's RELEASE-EVIDENCE.md. Unknown applicable hard gates block release; a successful CI build alone does not pass them. Do not mark any gate passed without evidence.
- Build on the external SSD, never the internal disk. Pass `-derivedDataPath /Volumes/SSD/mac-foundry-build/<task>` to xcodebuild, `--scratch-path /Volumes/SSD/mac-foundry-build/<task>-spm` to `swift build`/`swift test`, and keep worktrees, result bundles and test output under `/Volumes/SSD` too. The repository scripts default to `/Volumes/SSD/mac-foundry-build` (override with `FOUNDRY_BUILD_ROOT`). On 2026-12-08, Xcode build folders under `/private/tmp` filled the internal disk (63 GB, 136 MB free) and broke builds for every session. Delete your own build output when the task ends.
- Run swift test (with coverage) and the app build. Report actual results, coverage and missing checks; do not call scaffolding production-ready.
- Prefer small PRs with real tests, benchmark evidence and clear rollback. No placeholder features marketed as working.
- For every game, keep upgrading localization toward more than 30 languages for both in-game content and store metadata (title, description, keywords), aiming to support every language each game can reasonably support. Verify localized text renders correctly and never ship unchecked machine translation as final copy.

## Browser use

- For interactive website work, use Codex's built-in browser. Do not use TinyFish.
- Open the target site in the built-in browser and let the user sign in there when needed. Never ask for passwords, session cookies or authentication tokens in chat.
- If built-in browser controls are unavailable, use the site's API when it supports the task and the user authorized the change. Otherwise stop the browser-dependent step and report the exact blocker and required user action; do not switch to another browser automation service.

## Long-horizon lifetime utility completion

Decision 0001 proposes parking this loop: finish or close open PRs on their merits, and do not start new utility scope. Do not delete or rewrite other workers' branches.

For work on the ten lifetime utilities, read [docs/execution/MASTER-PROMPT.md](docs/execution/MASTER-PROMPT.md), [docs/execution/PROGRESS.md](docs/execution/PROGRESS.md), and the latest [docs/execution/SESSION-LOG.md](docs/execution/SESSION-LOG.md) entry before beginning. Reconcile against actual Git/PR/CI state. Follow the checkpoint and ownership protocol: claim scoped work, update ledger and exact-build evidence at meaningful checkpoints and before handoff/context loss, append observed results and failures, and leave a specific next executable action. No false completion, repeated planning in place of implementation, or unverified release claims. The lead integrates at most five concurrent workers and preserves unrelated work. Existing DESIGN.md, SECURITY.md and hard release gates remain authoritative.

## Mandatory release QA

For every commercial app, apply [docs/QA-RUBRIC.md](docs/QA-RUBRIC.md) and the canonical machine-readable [qa/rubric.json](qa/rubric.json). Preserve G01–G15 and complete Q01–Q08 plus app-specific cases. Generate exact-candidate evidence with scripts/qa.py; run validator, shared tests and native UI tests. Do not confuse passing schema checks or compile-only tests with runtime or release readiness. Native macOS uses XCTest/XCUIAutomation; Maestro is restricted to supported mobile/web targets and the local synthetic QA report. Record actual failures, skips, screenshots, artifacts and independent reviewer evidence. No release-ready label until mandatory gates, applicable rubric score and defect criteria are satisfied. Human release authorization remains separate; it is settled before submission and is never a reason to choose a manual release. See [qa/README.md](qa/README.md).
