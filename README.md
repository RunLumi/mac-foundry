# Mac Foundry

A private studio for native, local-first professional Mac applications. Our business is solving expensive, recurring problems for small audiences—not shipping generic AI wrappers.

## Strategy

Start with [strategy/](strategy/README.md). [STRATEGY.md](strategy/STRATEGY.md) is the operating doctrine: professional Mac tools for independent professionals and boutique agencies, demand before invention, profitable first purchase. [LEDGER.md](strategy/LEDGER.md) ranks 30 researched niches; [evidence.json](strategy/evidence.json) records real paid commitments and experiments. Nothing is built for launch until a niche passes the production gate: rubric score ≥ 70 and three independent paying customers for the same job.

```sh
python3 scripts/strategy.py check
python3 scripts/strategy.py economics --price 29.99 --cpc 0.60 --cvr 0.04
```

### Top five demo builds ([decision 0002](strategy/decisions/0002-build-top-five-before-gate.md))

The five shortlisted niches each have a working, tested demo build. None is released or validated by paying customers; the production gate still controls launch.

| App | Niche | Engine | Job |
|---|---|---|---|
| [Legal Binder](Apps/LegalBinder/PRODUCT.md) | `bates-exhibit-binder` | FoundryDocuments | Folder of PDFs → Bates-numbered, labelled, indexed, bookmarked exhibit binder |
| [Redline](Apps/Redline/PRODUCT.md) | `document-compare` | FoundryCompare | Two contract versions (PDF, Word, text) → local word-level redline PDF |
| [Form Merge](Apps/FormMerge/PRODUCT.md) | `pdf-mail-merge` | FoundryMerge | Fillable PDF + spreadsheet → one filled PDF per row |
| [Billable](Apps/Billable/PRODUCT.md) | `time-to-invoice` | FoundryInvoice | Time-tracker CSV export → invoice PDF, with double-billing warnings |
| [Typecase](Apps/Typecase/PRODUCT.md) | `font-management` | FoundryFonts | Font library, per-project activation and licence coverage reports |

Each app's `RELEASE-EVIDENCE.md` records exactly what was tested and what was not.

## Organic distribution

[The Long Tail of Professional Workflows](strategy/OFFLINE-DISCOVERY.md) makes search intent, local-first reliability, SEO, GEO and Mac ASO product requirements. [Discovery registry](strategy/discovery/portfolio.json) is a research inventory, not new launch scope. Run `python3 scripts/discovery.py`; before a commercial release also run `python3 scripts/discovery.py --release <App>`. The strategy's paid production gate still applies.

## Quick start

Requirements: Apple Silicon Mac (Intel support is per product), latest stable Xcode compatible with your Mac, Python 3, and XcodeGen (`brew install xcodegen`). The compatibility baseline is macOS 15 and Swift 6 language mode, not a claim about the latest SDK version.

```sh
xcodebuild -version
swift --version
swift test
python3 scripts/foundry.py list
python3 scripts/foundry.py generate Reference
open Apps/Reference/Reference.xcodeproj
# Generate a new independently shippable app:
python3 scripts/foundry.py new PrintPreflight --bundle-id com.runlumi.printpreflight
python3 scripts/foundry.py build PrintPreflight
```

The reference app imports a PDF, reads its page count and runs local OCR on its first page. It is a smoke-test app, not a commercial redaction or preflight engine.

## Layout

- `Sources/` and `Tests/`: shared Swift Package Manager modules and tests.
- `Apps/<Name>/`: independent app, XcodeGen spec, entitlements, privacy manifest, product brief, design and release checklist.
- `templates/App/`: repeatable app scaffold.
- `scripts/foundry.py`: new, list, generate, build, test.
- `docs/`: architecture, security, distribution, and product validation.

No account, ads, third-party analytics or customer document upload. Every app sends anonymous usage statistics (app opens, session length) to our own server, on by default with an off switch in Settings; see [telemetry](docs/TELEMETRY.md). The `network.client` entitlement exists for that only (VoiceLocal also uses it for its optional model download), and the apps work fully offline. Add dependencies or permissions only when a product needs them. Never claim regulatory compliance merely because processing is local.

Read the [Mac Foundry design standard](DESIGN.md) before designing or changing any app. Each product has its own design contract, signature workflow and release evidence.

See [architecture](docs/ARCHITECTURE.md), [security](docs/SECURITY.md), [distribution](docs/RELEASE.md), [opportunities](docs/PRODUCTS.md), and [pricing and packaging model](docs/PRICING-MODEL.md).

## Building Mac apps people love

Read the [research playbook](docs/research/MAC-APP-EXCELLENCE-2026-12-06.md), [execution roadmap](docs/EXCELLENCE-ROADMAP.md), and [hard release gates](docs/RELEASE-GATES.md). Each app records actual evidence in RELEASE-EVIDENCE.md. Research is not implementation or a commercial release approval.

## $9.99 lifetime utility track

Parked by [decision 0001](strategy/decisions/0001-adopt-strategy-v1-1.md) (proposed). At $9.99 a paid-acquired customer loses money (strategy §8), and general consumers are the lowest-priority segment. The apps remain engineering IP; their engines may be reused for a shortlisted professional niche.

See [market research and ranked opportunities](docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md) and [implementation status](docs/LIFETIME-UTILITY-PORTFOLIO.md). These ten separate engineering previews complement the original four professional products; they are not approved for sale. Build with the existing `scripts/foundry.py build <Name>` command. WorkspaceFlow requires separate direct-distribution and Accessibility review; QuietWeb requires a signed Safari extension.

### Long-horizon Codex execution

Start with [the master completion prompt](docs/execution/MASTER-PROMPT.md), then inspect the [living progress ledger](docs/execution/PROGRESS.md) and [session log](docs/execution/SESSION-LOG.md). Every execution session reconciles actual repository state, claims work, records validation and leaves a resumable handoff. Status is evidence-based, not a count of commits or planned features.

### Release quality and UI testing

Use the [master QA rubric](docs/QA-RUBRIC.md), [QA commands](qa/README.md), and [machine-readable checklist](qa/rubric.json). Run `python3 -m unittest discover -s qa/tests -v` for the evidence validator, and `python3 scripts/qa.py native ArchiveFlow --action test` on a suitable Mac for actual UI testing. Maestro is integrated for the synthetic local HTML QA report and future supported mobile/web targets; native Mac coverage uses XCUIAutomation. All commercial releases require independent exact-candidate evidence and human authorization.
