# Typecase

Status: Stage C demonstration build ([decision 0002](../../strategy/decisions/0002-build-top-five-before-gate.md)). Not released, not signed, not paid, not legally reviewed. Niche: [`font-management`](../../strategy/LEDGER.md#font-management), desk score 52, 0 paid commitments. There is no validation brief for this niche yet.

**Job:** activate the right fonts per project, and know which licences cover which client.

- **Buyer and payer:** designers and boutique agencies. A solo designer can buy alone; in an agency, font compliance usually needs a named owner.
- **Current alternatives:** Font Book (free, built in), RightFont ($59 one-time per Mac, vendor page), FontBase (free tier; paid tiers), Typeface, Extensis/Monotype Connect (subscription), spreadsheets or Notion for licences. Prices are from the ledger's research and are unverified for this product.
- **Complaints we target (from the ledger, not our own research):** slow with large libraries, failed imports of 2,000+ fonts, no licence management.
- **Wedge:** licence records tied to projects and clients, a coverage check per project, and fast per-project activation.
- **Price hypothesis:** $49.99 one-time Core. This is a hypothesis to test with buyers, not a validated price. No subscription: nothing here is a recurring service.

## Implemented in this build

- Add folders or files; a recursive scan finds .otf, .ttf, .ttc, .otc and .dfont files and skips hidden files and package contents. The scan runs with bounded parallelism, shows real progress, can be stopped (finished files are kept and the rest are counted as not scanned), and hashes files in 1 MB chunks. Unreadable files are listed with a reason. Font files are only read.
- Problems: conflicts (same PostScript name, different bytes), plain duplicates (identical bytes), clashes with installed fonts (including the macOS system copy), heuristic family gaps, unreadable files.
- Projects ("drawers") with an optional client and intended use. Drag faces onto a drawer, use Add to Project, or Library ▸ Add Selection to Project from the keyboard. Activation registers the project's files for the login session; deactivation keeps files that another active project still uses. Each file's CoreText result is shown, and Check What Apps Get reports which file actually answers to each PostScript name.
- Licence records: vendor, families, type (desktop, web, app, ePub, broadcast, other), seats, licensee (studio or a client), covered clients, a "studio licence allows client work" flag, purchase date, order reference, a linked EULA or receipt (path and bookmark only, never a copy), and notes.
- Coverage check: each project font is Covered, Not covered or Unknown, with a symbol, a word and a reason. Export a client handoff report as a PDF (multi-page) and CSV, with a disclaimer.
- Library search and filters by text, family, style, project and licence status.
- Local only: no account; fonts and the library never leave the Mac. The library is saved as JSON in Application Support. Anonymous usage statistics (lifecycle events only) go to our own server; on by default, off in Settings ([docs/TELEMETRY.md](../../docs/TELEMETRY.md)).

## Excluded scope

No cloud or team sync, no shared libraries, no Adobe (or other) app plugin, no auto-activation when a document opens, no font installation into ~/Library/Fonts, no font editing or conversion, no EULA reading or interpretation, no font store or marketplace, no Google/Adobe Fonts integration. Licence tracking is record-keeping, not legal advice.

## Acceptance tests

1. Scan a 2,000+ file library on a supported Mac: it finishes or can be stopped; counts are exact; unreadable files are listed; no font file's hash changes. (Engine-tested on 120 files only; large-library run not done.)
2. A .ttc yields one row per face. (Engine test passes.)
3. Two files with the same PostScript name and different bytes show as a conflict; identical copies as a duplicate. (Engine test passes; conflict logic tested on metadata records.)
4. Activating a project makes its fonts available to another app (e.g. TextEdit) and deactivating removes them; per-file errors are shown. (Process scope engine-tested; session scope probed outside the app, see RELEASE-EVIDENCE.md; not tested in the app UI.)
5. Coverage matrix: covered / not covered / unknown, client match, covered-client list, studio-licence client-work flag, intended use. (Engine tests pass.)
6. Handoff PDF and CSV list every font with file, status and licence references, plus the disclaimer, and use file names rather than local folder paths. (Engine tests pass.)
7. Filter 10,000 faces interactively. (Engine test on synthetic records passes; UI not measured.)
8. Keyboard-only and VoiceOver completion of add folder, create project, add fonts, record licence, export report. (Not run.)

## Stop conditions

- Fewer than 3 independent paid commitments after showing this demo to qualified designers or agencies: no further engineering beyond defect fixes (decision 0002).
- Buyers say licence coverage is not worth paying for over a spreadsheet, or they only want Adobe auto-activation: stop or reframe.
- Session activation from the signed, sandboxed app cannot reach user-selected font folders reliably: do not sell activation until solved; the coverage check alone would need its own validation.
- Any buyer reads the coverage status as a legal opinion despite the notices: change the wording before showing it further.

Implementation update (mac-improve 20261216-0200): localized the core library shell, filters, project drawer and licence ledger chrome in nine languages, and localized accessibility labels for specimen/removal actions. Font scanning, activation, licence coverage and PDF/CSV engine behaviour are unchanged; signed runtime, large-library 2,000+ scan, manual VoiceOver and local-language review remain unverified.
