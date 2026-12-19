# Traverse

Status: engineering preview (daily niche-app run, 2026-12-10). Not release-ready; see [RELEASE-EVIDENCE.md](RELEASE-EVIDENCE.md). Research: [2026-12-10-traverse.md](../../docs/research/daily-ideas/2026-12-10-traverse.md).

- **Buyer and payer:** title examiners and abstractors, real-estate attorneys and paralegals, landmen and right-of-way agents who work on a Mac and buy their own desk tools.
- **Expensive recurring job:** confirming that a metes-and-bounds legal description closes (its calls return to the point of beginning) and finding the call that is wrong when it does not, before the description goes into a deed, title commitment, lease or easement.
- **Current alternatives:** Net Deed Plotter ($200, Windows only), DeedMapper (Windows; Mac only under CrossOver/Parallels), Deed Reader Pro ($25/month, Windows), Sandy Knoll Metes and Bounds (Windows/macOS; closure analysis only in the $79.95 Pro edition), free cloud plotters that require uploading the description, or plotting by hand.
- **Frequency and cost of failure:** weekly to daily for examiners and landmen. A description that does not close, or one with a flipped quadrant, is carried into recorded documents and can cloud title or cause a boundary dispute.
- **Target price and willingness-to-pay evidence:** free tier plus a **$29.99 one-time Pro unlock** (hypothesis; the portfolio's lifetime-utility hypothesis is $9.99). Buyers already pay $79.95–$200 one-time or $25/month for plotters. No paid commitment from our own buyers yet.
- **Free tier (stated before work starts):** every check on every description: calls found, plat, closure error and precision, area, typo search and CSV export, plus **3 PDF closure reports per calendar month**. Pro: unlimited PDF reports. **Not implemented:** StoreKit needs explicit authorisation, so the limit is neither enforced nor shown in the app. The app must not be submitted with a Pro claim until it is.
- **Narrow MVP:** paste or import a description (text, RTF, Word .docx, PDF with a text layer); find quadrant-bearing and "due" cardinal calls in feet, meters, chains, rods or varas; separate commencement (tie) calls; block the verdict for unread courses or a second tract; plot to scale; closure error, precision ratio against a chosen threshold, area; single-call typo search (N/S, E/W, both, transposed digits, minutes/seconds swapped) with explicit, undoable apply; PDF closure report (read back and checked before saving) and CSV.
- **Excluded scope:** true curve geometry (curves plot only as chord bearing and distance, flagged; a curve without a chord is reported and blocks the verdict), azimuth-only calls, "northeasterly"-style courses (reported, not plotted), multiple tracts in one document, PLSS/aliquot descriptions, OCR of scans, multi-tract layers, georeferencing, DXF/KML, missing-call solving beyond showing the closing course, any claim of legal sufficiency.
- **Acceptance tests and stop conditions:** see [DESIGN.md](DESIGN.md#acceptance-and-validation) and the research note's "What would disprove the idea". Stop if most real descriptions from 5 buyers come out "Incomplete", or if the typo search proposes coincidental fixes on real descriptions.

## Data lifecycle

| Data | Where it lives | When it goes |
|---|---|---|
| Description text, threshold | The `.traverse` document the person saves (JSON), plus macOS autosave/versions for that document | When the person deletes the document |
| Imported source files (.txt/.rtf/.docx/.pdf) | Read once through the open panel; never written, moved or kept open | Unchanged; Traverse keeps only the extracted text in the document |
| Exported PDF reports and CSV | Where the person saves them | Under the person's control |
| Caches, temporary files, logs | None written by Traverse. No third-party analytics, no account | — |
| Anonymous usage statistics (TelemetryKit) | Lifecycle events (first open, session start and end, active day) with a random install ID, queued locally and sent to our own server. No file names, paths or content | On by default; turning it off in Settings erases anything not yet sent |

Descriptions and files never leave the Mac. The sandbox grants user-selected file read/write and outgoing network access, used only for the usage statistics above ([docs/TELEMETRY.md](../../docs/TELEMETRY.md)).
