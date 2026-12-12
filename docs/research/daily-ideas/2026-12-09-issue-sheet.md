# Daily idea — 2026-12-09: Issue Sheet (drawing register and transmittals)

Status: desk research by an automated session, not founder-reviewed. No buyer was interviewed, no payment taken. Scores are judgement against public sources, not measured demand.

## Candidates considered

Existing apps in `Apps/` and the 30 niches in [strategy/LEDGER.md](../../../strategy/LEDGER.md) were excluded. Scores 1–5; higher is better.

| Candidate | Pain | Frequency | Pays $29.99 | Local/offline | Differentiation | Total | Why not / why |
|---|---:|---:|---:|---:|---:|---:|---|
| **Drawing issue sheet + transmittal for small architecture practices** | 4 | 4 | 3 | 5 | 4 | **20** | Chosen. See below. |
| Sheet-goods cut-list optimiser for woodworkers | 4 | 4 | 4 | 5 | 2 | 19 | Real pain and Windows-only incumbents (CutList Plus fx, $89+), but the Mac App Store already has Offcuts, CutList and XyloKerf. |
| Audio stem delivery checker (length, sample rate, dual-mono, clipping) | 4 | 4 | 2 | 5 | 1 | 16 | A free Mac app, Stem Checker, already does this. Stop: free equivalent. |
| 96/384-well plate map designer for labs | 3 | 3 | 2 | 5 | 2 | 15 | Free browser and open-source tools (ConductScience, PlateEditor) cover it. |

## Chosen buyer and job

**Buyer:** principals, project architects and practice managers in 1–20 person architecture and interior practices, especially those on Archicad or Vectorworks on the Mac. They issue drawing sets to clients, planners, consultants and contractors and pay for their own tools.

**Painful job:** every time a set goes out, someone updates the drawing issue sheet (sheets down, issue dates across, revision letter in each cell) and writes a transmittal, usually by hand in Excel. The real risk is not the typing: it is a sheet that changed but kept its old revision letter, a sheet re-exported at the wrong revision, a revision that went backwards, or two files with the same sheet number. Those mistakes reach the contractor.

**Narrowest useful version:** drop the PDFs (or DWGs) you are about to send. Issue Sheet reads sheet number and revision from each filename, fingerprints each file, compares with everything issued before, and shows the next issue as a live column with a finding per sheet. Fix or accept the findings, press Issue, export the transmittal PDF and the issue sheet PDF/CSV. Fully offline.

**The wow:** it catches "A-103 changed but is still revision A" by comparing file contents, which no Excel template can do.

## Evidence (public sources, retrieved 2026-12-09)

1. Graphisoft Community, "Drawing Issue / Document Transmittal Sheet": Archicad users asking how to produce issue sheets and transmittals; one describes filling an Excel issue register by hand and wanting automation for fewer errors, and revision letters as the critical part. https://community.graphisoft.com/t5/Project-data-BIM/Drawing-Issue-Document-Transmittal-Sheet/m-p/286237
2. Graphisoft Community, "Automatic Drawing Issue Sheets": a user built a template that exports text files into Excel to fill the issue sheet, which took real effort to set up. https://community.graphisoft.com/t5/Project-data-BIM/Automatic-Drawing-Issue-Sheets/td-p/307088
3. Autodesk Revit forum, "Drawing Issue Sheet Revit": practices still use Excel spreadsheets for issue sheets even with Revit. https://forums.autodesk.com/t5/revit-architecture-forum/drawing-issue-sheet-revit/m-p/6718030
4. AUGI forum, "Automated Drawing Register/Issue Sheet in Revit?": long-running request for an automated register. https://forums.augi.com/archive/index.php/t-104639.html
5. Willingness to pay (indirect): a paid Revit add-in, "Drawing Register Exporter", sells exactly this for Revit (Windows) only: https://marketplace.autodesk.com/apps/9ff64059-1034-4132-a8c4-e8b633cfd9ac ; Total Synergy sells a Drawing Register & Transmittals module inside a practice-management subscription; Excel register/transmittal templates sell on Gumroad (https://stellainteriors.gumroad.com/l/DrawingsRegisterTransmittal). Prices for the add-in and Synergy were not verified.
6. Australian Design Review (vendor-leaning) says most practices track transmittals in a spreadsheet, email folders or not at all. https://www.australiandesignreview.com/?p=87701

Gap: no tool-agnostic Mac app found that builds the issue sheet from the exported files themselves and checks content against prior issues. Not verified exhaustively; App Store search for "drawing register" and "transmittal" should be repeated by a human before launch.

## Pricing

Follows [PRICING-MODEL.md](../../PRICING-MODEL.md): one binary, free tier completes the real job with a volume limit, Pro unlock.

- Free: every check and every export, up to **3 issues per register** (enough to run a small project's first stages and judge the tool). Stated in the app and listing before work starts.
- Pro: **$29.99 one-time** non-consumable unlock, unlimited issues. This hypothesis differs from the portfolio's $9.99 lifetime-utility hypothesis because the buyer is a business issuing professional deliverables, and competing options are paid add-ins or practice-management subscriptions.
- Not implemented yet: StoreKit/IAP needs explicit authorization (AGENTS.md). Until then the limit is not enforced and the app must not be submitted with a Pro claim.

## What would disprove the idea

- Interviews show small practices already get adequate issue sheets from Archicad Transmittal Sets / Vectorworks / Revit schedules and do not keep a separate register.
- Exported filenames in real practices do not carry sheet number and revision consistently (most rows would need manual typing).
- Practices are required by clients to use a cloud CDE (Aconex, Viewpoint, ACC) that already issues transmittals.
- Fewer than 3 of 20 qualified practices would pay $29.99 after trying the free tier.
- The "changed without a new revision" finding produces too many false alarms (e.g., exporters that stamp the date into every PDF so every re-export differs). This is a known risk: re-exports with embedded timestamps will read as changed. Must be tested with real Archicad/Vectorworks exports.
