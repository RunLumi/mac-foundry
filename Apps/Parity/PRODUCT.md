# Parity

Status: engineering preview (daily niche-app run, 2026-12-13). A Stage C demonstration build, not in launch development and not release-ready; see [RELEASE-EVIDENCE.md](RELEASE-EVIDENCE.md). Research and the strategy-gate note: [2026-12-13-parity.md](../../docs/research/daily-ideas/2026-12-13-parity.md).

- **Buyer and payer:** freelance translators, revisers and small translation agencies who work on a Mac and buy their own tools.
- **Expensive recurring job:** the QA pass before delivery: numbers, inline tags, untranslated segments, links, required terminology and consistency across bilingual files, with a QA report for the client or agency.
- **Current alternatives:** ApSIC Xbench (€99/year, Windows only), Verifika (Windows), QA Distiller (Windows), Okapi CheckMate (free, Java), the QA built into the CAT tool, or reading the files by eye.
- **Frequency and cost of failure:** every job, several times a week. A wrong number or broken tag ships in the client's published document; agencies deduct or return work that fails their QA.
- **Target price and willingness-to-pay evidence:** free tier plus a **$29.99 one-time Pro unlock** (hypothesis; the portfolio's lifetime-utility hypothesis is $9.99). Buyers already pay €79–99 per year for Windows QA tools. No paid commitment from our own buyers yet.
- **Free tier (stated before work starts):** every check on any number of files, the proof sheet, "Not an error" marks and CSV export, plus **3 PDF QA reports per calendar month**. Pro: unlimited PDF reports. **Not implemented:** StoreKit needs explicit authorisation, so the limit is neither enforced nor shown in the app. Do not submit with a Pro claim until it is.
- **Narrow MVP:** read XLIFF 1.2 (including `seg-source`/`mrk` segmentation as in .sdlxliff and .mqxliff) and XLIFF 2.x, read-only; skip `translate="no"` units; ten checks — untranslated (missing or empty target), numbers (any grouping or decimal notation, any Unicode digits), inline tags (by kind and id, order-free), links and emails, terminology from an optional CSV/TSV glossary, inconsistent target, inconsistent source, target same as source, end punctuation (across scripts), spaces; findings grouped Errors / Check / Style; "Not an error" marks that survive a re-check and are undoable; re-check after fixing in the CAT tool; PDF QA report verified by read-back, and CSV with formula-safe cells.
- **Excluded scope:** editing or writing XLIFF (fixes happen in the CAT tool; originals are never touched), TMX/TBX/DOCX bilingual tables, spelling and grammar, regex custom checks, number-format rules per locale, key-term morphology, saved projects or profiles, batch folders, Shortcuts, any machine translation or AI.
- **Acceptance tests and stop conditions:** see [DESIGN.md](DESIGN.md#acceptance-and-validation) and the research note's "What would disprove the idea". Stop if false alarms on 10 real client files make the proof sheet slower than reading the files, or if 0 of 10 interviewed Mac translators run a separate QA pass.

## Data lifecycle

| Data | Where it lives | When it goes |
|---|---|---|
| XLIFF files | Read through the open panel or a drop; never written, moved or kept open between checks | Unchanged; Parity keeps parsed segments in memory for the window |
| Glossary CSV/TSV | Read once per check | Unchanged |
| "Not an error" marks, selection, filter | Memory, for the life of the window | When the window closes (not saved) |
| Exported PDF reports and CSV | Where the person saves them | Under the person's control |
| Caches, temporary files, logs | None written by Parity. No third-party analytics, no account | — |
| Anonymous usage statistics (TelemetryKit) | Lifecycle events (first open, session start and end, active day) with a random install ID, queued locally and sent to our own server. No file names, paths or content | On by default; turning it off in Settings erases anything not yet sent |

Files and their content never leave the Mac. The sandbox grants user-selected file read/write (write is for saving reports) and outgoing network access, used only for the usage statistics above ([docs/TELEMETRY.md](../../docs/TELEMETRY.md)).
