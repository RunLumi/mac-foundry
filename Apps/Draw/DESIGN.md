# Draw — Product design contract

Inherits [Mac Foundry DESIGN.md](../../DESIGN.md) and [security contract](../../docs/SECURITY.md).

## Identity
- **User, context and pressure:** a sub's owner or office manager at month end, with the GC's deadline close, entering progress from a field report. Short sessions, money on every line, no tolerance for a number that moves unexplained.
- **Primary job, working object and valuable output:** the continuation sheet is the working object; a correct, verified application PDF is the output.
- **Emotional promise:** exact, calm, unhurried.
- **Working metaphor / desktop archetype:** a bound ledger sheet beside an adding-machine tape. The sheet is where you work; the tape at the right is the running total, always showing where the amount due lands.
- **Signature interaction:** each line's bar. It shows work before this month (dim), this month (bright) and stored materials (pale). Drag the bar, or type `60%` (complete to date) or `$12,000` (this period). The tape's **current payment due** moves with it, and a line that would pass 100% is stopped and outlined in red with its name and the amount over. Dragging can never over-bill; a credit must be typed on purpose.
- **Unique icon silhouette, accent and motif:** a paper tape torn from a roll carrying three progress bars and a ruled-off total on ledger green (#1B6B4B light, #6FD0A4 dark). Siblings use blues, teals and reds.
- **Anti-reference:** a construction-management dashboard with cards and charts; an accounting package; a PDF form filler.
- **Direct competitors and transferable design references:** PayAppHub (web, subscription), Levelset's Excel template, Pay Application Generator (web). Transferable: carry-forward from the previous application (PayAppHub), nothing else. Draw differs by being a local document, one-time priced, and by stopping a bad number at the line.

## Workspace
- **Default/minimum window sizes, panes and responsive behavior:** 1240×740 default; 1180×540 minimum. The sheet takes the remaining width; the tape is a fixed 300 pt column. Below the minimum width the sheet would clip a column, so the window cannot be made narrower (checked in the offscreen render only).
- **Primary task flow:** open or create a job → import the schedule of values (⌘I) → set Job Details (⌘J: contract sum, retainage) → fill "This period" per line → read the tape → fix any line marked with a red symbol (⌘G jumps to the next) → export PDF (⌘E) → next month, ⇧⌘N.
- **Secondary windows and restoration:** standard document windows; one window per job; macOS restores open documents. Job Details and Schedule of Values are sheets.
- **Visible commands, menu placement, shortcuts, focus and selection:** File menu: Import Schedule of Values (⌘I), Job Details (⌘J), Edit Schedule (⇧⌘L), Export PDF (⌘E), Export CSV (⌥⌘E). Application menu: New (⇧⌘N), Previous/Next (⌘[ ⌘]), Next/Previous Problem (⌘G / ⇧⌘G). Table selection with the arrow keys; Tab moves between amount cells.
- **Drag/drop alternatives, undo and cancellation:** the bar can be dragged or adjusted by VoiceOver (±5%); every edit is one undo step (a drag is one step). Nothing long-running, so no cancellation.

## States and trust
- **First launch / empty:** one headline, Import Schedule, Job Details, "Try the sample job" (an invented job with two clean applications and a third with two deliberate mistakes).
- **Ready:** sheet plus tape; verdict "No problems found by Draw's checks" (never "approved").
- **Review:** orange checks (for example contract sum not entered, a credit this period). The arithmetic is sound; export is allowed and the PDF lists them.
- **Blocked:** red problems (over-billed line, billed before change order approved, schedule does not add up to the contract, retainage out of range). Export is refused with the reason. The same text is in the tape, on the row, and in VoiceOver.
- **Read-only:** earlier applications cannot be edited, so what was sent cannot change under a carry-forward. The tape says "Sent: read-only".
- **Evidence:** the PDF is re-opened with PDFKit and every amount that matters (due, completed, retainage, contract to date, balance, each line's total) must be present and the page count must match, or nothing is offered for saving.
- **What is not checked:** the contract, the statute, the lender, the truth of any percentage. The PDF footer says it was prepared by software and is not an AIA document or a certification.
- **Source ownership:** the imported CSV is only read. Job files are saved only where the user says. Exports are new files.
- **Irreversible actions:** none inside Draw. Sending the PDF is outside the app.

## Accessibility and performance
- Every amount cell has a label and a spoken value ("minus 123 dollars 45 cents"); the tape lines are one element each; the bar is an adjustable element with a percent value; severity symbols have text labels; colour never carries meaning alone.
- Text uses system styles; amounts use monospaced digits.
- Workload: schedules of up to 5,000 lines are accepted by the importer; the sheet is designed for tens to low hundreds of lines. Calculation is linear in lines × applications. No measurements on real jobs yet.

## Acceptance and validation
- [x] Signature workflow demonstrated with synthetic inputs (unit tests and offscreen renders; see RELEASE-EVIDENCE.md).
- [ ] Primary and failure states tested in light/dark and at minimum window size on the running app (offscreen renders only so far).
- [ ] Keyboard, VoiceOver and accessibility inspection completed.
- [x] Actual export output verified by read-back (PDF text) and parsed CSV assertions.
- [ ] Real job histories compared with the sub's own numbers.
- [ ] Real screenshots from the running app, icon review, design scorecard.

## Decision log
- 2026-12-14: one document per job (not one window per application) so history and carry-forward live in one file and undo is whole-job. Alternative: a database; rejected for local simplicity and user-owned files.
- 2026-12-14: percent means complete **to date**, dollars mean **this period**, stated in the cell help. Alternative: one mode toggle; rejected because a hidden mode causes wrong numbers.
- 2026-12-14: retainage is summed per line so the continuation sheet total equals summary line 5 to the cent. Alternative: round the total; rejected because the two pages would then disagree by pennies.
- 2026-12-14: unapproved change-order lines count 0 toward the contract and any billing against them is a blocking error.
- 2026-12-14: Balance column dropped from the screen (it is in the PDF) so the bar, the carry-forward and the tape fit without horizontal scrolling at the minimum width.
