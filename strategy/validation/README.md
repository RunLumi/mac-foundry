# Validation kit (Stage C)

The [next $29.99 Mac app](next-mac-app/README.md) has its own schedule and dated research record.

Use this kit to turn a shortlisted niche into behavioural evidence: real payment, real workflow files, or a real decision to replace a tool. It covers strategy §5.2 Stage C, §10 and §13 (days 1–30). Record every result in [evidence.json](../evidence.json), then run `python3 scripts/strategy.py ledger --write`.

What counts as evidence, strongest first:

1. Purchase or paid beta (money received or a signed order with a delivery date).
2. Refundable deposit against a dated delivery.
3. Representative workflow files shared under permission (synthetic or anonymised).
4. Evidence of current spend on the job: a tool, a contractor, or billable hours lost.
5. Compliments, waitlists and "I would buy it". These are recorded as notes and never counted.

Agents may draft, research and prepare. Only the founder sends offers, quotes prices to a named person, or takes payment.

## 1. Find 10–20 qualified prospects across the briefed niches

A prospect is qualified when all four hold: they use a Mac for paid work, they did this job in the last 30 days, they can approve a purchase themselves, and they are not a friend doing a favour.

Sources: the communities and directories named in the niche's ledger entry; competitors' public review pages (people already paying and complaining); and your own professional network, used sparingly. Never scrape personal data in bulk. Write only a pseudonym and channel into the repo.

## 2. Discovery conversation (20 minutes)

Ask about the past, not the future.

1. "Walk me through the last time you did *[job]*. What was it for, and who was waiting on it?"
2. "How long did it take? How often does it come up?"
3. "What do you use today? What did you pay for it, and what annoys you about it?"
4. "What goes wrong? What did the last mistake cost you?"
5. "Have you looked for something better? What did you try, and why did you stop?"
6. "Could you share a representative file, synthetic or with client details removed?"

Stop when you can state the job, the frequency and the cost of failure in their own words. Do not pitch before question 5.

## 3. Demonstration (5 minutes)

Show the outcome with synthetic files that look like theirs. Use the existing preview app if the ledger lists one, otherwise a clickable mock.

Checklist:

- [ ] Input → result in under 60 seconds, start to finish.
- [ ] The failure case is shown honestly (what it does not handle).
- [ ] Originals are untouched; the output is a new file.
- [ ] No upload, account or permission beyond what the job needs.
- [ ] No claim about compliance, legal sufficiency, print accuracy or transcription accuracy that has not been tested.

## 4. Paid founding offer

Ask for payment in the same conversation. Do not send a survey.

> We are building *[product]* to *[outcome]*. Founding customers pay **$[Core price] once** today, which is [x]% below the launch price. You get version 1.x for life on macOS [baseline]+, and direct input into the first release. We deliver a working build by **[date]**. If we miss that date, or it doesn't do *[acceptance criterion in their words]* on your files, you get a full refund, no questions.

Rules:

- Price comes from the [pricing architecture](../STRATEGY.md#7-pricing-architecture): Professional Core $29.99 by default, tests at $19.99 and $39.99, Specialist $49.99–99.99. Never offer a subscription for Core functionality.
- Delivery date and refund terms are fixed before you ask. The founder approves both.
- Use a compliant checkout the founder controls. Agents never handle payment details.
- An independent commitment means a different buyer and budget: not two people at one firm, and not a friend.

## 5. Landing page brief (one page per keyword cluster)

Each page answers six questions (§10), in this order. The first worked example is the [Bates binder draft](landing/bates/index.html).

1. What problem does this solve? (Use the buyer's words from step 2.)
2. Who is it for?
3. What does the result look like? (A real before/after on synthetic files.)
4. Why is it better than the alternative? (Name the specific complaint it fixes.)
5. What does it cost? (A transparent one-time price, plus the refund promise.)
6. Can I trust it? (Local processing, no account, what it does not do.)

Track by UTM per cluster. Measure purchases, not visits. Keep paid tests within the §10 experiment budget: at most $500 for the first cycle and $100–150 per candidate. Pause a cluster with zero purchases at `python3 scripts/strategy.py economics --price <P>` → "Pause a zero-sale cluster at" spend.

## 6. Record the result

Add each experiment to `evidence.json` → `experiments`: hypothesis, niche_id, kind (`wtp`, `acquisition`, `pricing`, …), spend limit and actual spend, purchases, supporting and contradicting evidence, result, decision and next action. Add each payment to `commitments` with a pseudonymous `customer_ref` (for example `lawyer-001`, one per buyer) and a `proof` pointer to the private record.

A `wtp` experiment marked `failed` removes the niche from the shortlist, whatever its score, unless a later `wtp` test passes. List experiments in the order they ran.

The score caps exist only because we have no evidence of our own yet. When a commitment or a keyword/CPC test exists, update that niche's `wtp` or `distribution` score in `opportunities.json`, cite the evidence id in the rationale, and regenerate. Never raise a score without evidence.
