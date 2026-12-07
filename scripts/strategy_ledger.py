"""Opportunity and evidence ledgers for the Mac Foundry strategy (sections 5 and 12).

The opportunity ledger holds desk research. The evidence ledger holds what
actually happened: paid commitments and experiments. The production gate reads
only the evidence ledger for paid demand, so research can never stand in for
a customer paying.
"""
import json
import math
import re
from pathlib import Path

WEIGHTS = {
    "wtp": 25,
    "pain": 20,
    "distribution": 20,
    "competitive_weakness": 15,
    "low_burden": 10,
    "adjacency": 10,
}
CRITERIA_LABELS = {
    "wtp": "Purchase intent / willingness to pay",
    "pain": "Economic pain, frequency, urgency",
    "distribution": "Reachable distribution and CAC",
    "competitive_weakness": "Competitive weakness / reason to switch",
    "low_burden": "Low maintenance, support, security burden",
    "adjacency": "Customer adjacency and native/local advantage",
}
STATUSES = ("candidate", "shortlisted", "validating", "building", "parked", "rejected")
CONFIDENCE = ("low", "medium", "high")
FAMILIES = ("document-operations", "agency-production", "finance-operations",
            "merchant-operations", "software-releases")
STOP_FLAGS = {
    "no_reason_to_pay": "Customers have no meaningful reason to pay",
    "free_equivalent": "Existing free tools deliver equivalent outcomes",
    "cac_above_contribution": "Acquisition cost above sustainable contribution",
    "ai_prompt_replaceable": "Replaceable by a generic AI prompt with comparable reliability",
    "founder_intervention": "Maintenance needs continuous founder intervention",
    "enterprise_procurement": "Enterprise procurement or heavy onboarding unavoidable",
    "unacceptable_risk": "Security, compliance or integration risk beyond our capability",
}
COMMITMENT_KINDS = ("paid_beta", "purchase", "deposit")
EXPERIMENT_KINDS = ("wtp", "acquisition", "pricing", "recurring", "cross_sell", "burden")
EXPERIMENT_RESULTS = ("planned", "running", "passed", "failed", "inconclusive")
GATE_SCORE = 70
GATE_COMMITMENTS = 3
GATE_DISTRIBUTION = 2
SHORTLIST_SIZE = 5
SLUG = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
DATE = re.compile(r"\d{4}-\d{2}-\d{2}")
PSEUDONYM = re.compile(r"[a-z]+-\d{3,}")  # e.g. lawyer-001; never a name, email or phone


class LedgerError(ValueError):
    pass


def load(path):
    path = Path(path)
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError as error:
        raise LedgerError(f"{path}: missing") from error
    except json.JSONDecodeError as error:
        raise LedgerError(f"{path}: invalid JSON: {error}") from error
    if not isinstance(data, dict):
        raise LedgerError(f"{path}: top level must be an object")
    return data


def score(niche):
    """Weighted rubric total out of 100: sum(score x weight / 5)."""
    return round(sum(niche["scores"][key]["score"] * weight / 5 for key, weight in WEIGHTS.items()), 1)


def _require(condition, errors, message):
    if not condition:
        errors.append(message)


def _is_int(value):
    return isinstance(value, int) and not isinstance(value, bool)


def _is_amount(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)


def _records(container, key, errors, where):
    """Return the list under key, reporting (not crashing on) wrong shapes."""
    items = container.get(key, [])
    if not isinstance(items, list):
        errors.append(f"{where}.{key}: must be a list")
        return []
    good = []
    for index, item in enumerate(items):
        if isinstance(item, dict):
            good.append((index, item))
        else:
            errors.append(f"{where}.{key}[{index}]: must be an object")
    return good


def _validate_url(value, errors, where):
    _require(isinstance(value, str) and value.startswith(("https://", "http://")), errors,
             f"{where}: source must be an http(s) URL")


def _validate_scores(niche, errors, where):
    scores = niche.get("scores")
    if not isinstance(scores, dict):
        errors.append(f"{where}: scores must be an object")
        return
    _require(set(scores) == set(WEIGHTS), errors, f"{where}: scores must cover exactly {sorted(WEIGHTS)}")
    for key, item in scores.items():
        item = item if isinstance(item, dict) else {}
        value = item.get("score")
        _require(_is_int(value) and 0 <= value <= 5, errors, f"{where}.{key}: score must be an integer 0-5")
        _require(bool(item.get("why")), errors, f"{where}.{key}: rationale required")


def _validate_evidence_lists(niche, errors, where):
    for index, item in _records(niche, "competitors", errors, where):
        _require(bool(item.get("name")), errors, f"{where}.competitors[{index}]: name required")
        _validate_url(item.get("url"), errors, f"{where}.competitors[{index}]")
    for field in ("demand_signals", "complaints"):
        for index, item in _records(niche, field, errors, where):
            _validate_url(item.get("url"), errors, f"{where}.{field}[{index}]")


def _validate_niche(niche, index, seen, errors):
    nid = niche.get("id")
    where = f"niche[{index}] {nid}"
    _require(isinstance(nid, str) and bool(SLUG.fullmatch(nid)), errors, f"{where}: id must be a kebab-case slug")
    if isinstance(nid, str):
        _require(nid not in seen, errors, f"{where}: duplicate id")
        seen.add(nid)
    for field in ("title", "job", "buyer"):
        _require(isinstance(niche.get(field), str) and bool(niche[field]), errors, f"{where}: {field} required")
    _require(niche.get("family") in FAMILIES, errors, f"{where}: unknown family")
    _require(niche.get("status") in STATUSES, errors, f"{where}: unknown status")
    _require(niche.get("confidence") in CONFIDENCE, errors, f"{where}: unknown confidence")
    flags = niche.get("stop_flags", [])
    if isinstance(flags, list) and all(isinstance(f, str) for f in flags):
        unknown = set(flags) - set(STOP_FLAGS)
        _require(not unknown, errors, f"{where}: unknown stop flags {sorted(unknown)}")
    else:
        errors.append(f"{where}: stop_flags must be a list of strings")
    _validate_scores(niche, errors, where)
    _validate_evidence_lists(niche, errors, where)


def validate_opportunities(data):
    errors = []
    _require(data.get("schema_version") == 1, errors, "opportunities: schema_version must be 1")
    _require(bool(DATE.fullmatch(str(data.get("retrieved", "")))), errors, "opportunities: retrieved date required")
    seen = set()
    for index, niche in _records(data, "niches", errors, "opportunities"):
        _validate_niche(niche, index, seen, errors)
    return errors


def niche_ids(data):
    niches = data.get("niches", [])
    return {n["id"] for n in niches if isinstance(n, dict) and isinstance(n.get("id"), str)} \
        if isinstance(niches, list) else set()


def _validate_commitment(item, where, niche_ids_, errors):
    nid = item.get("niche_id")
    _require(isinstance(nid, str) and nid in niche_ids_, errors, f"{where}: unknown niche_id")
    _require(item.get("kind") in COMMITMENT_KINDS, errors, f"{where}: unknown kind")
    _require(bool(DATE.fullmatch(str(item.get("date", "")))), errors, f"{where}: date required")
    amount = item.get("amount")
    _require(_is_amount(amount) and amount > 0, errors, f"{where}: paid amount must be a positive number")
    _require(isinstance(item.get("proof"), str) and bool(item["proof"]), errors,
             f"{where}: proof pointer required (private record location)")
    for flag in ("independent", "refunded"):
        _require(isinstance(item.get(flag), bool), errors, f"{where}: {flag} must be true or false")
    ref = item.get("customer_ref")
    _require(isinstance(ref, str) and bool(PSEUDONYM.fullmatch(ref)), errors,
             f"{where}: customer_ref must be a pseudonym like 'lawyer-001', never a name, email or phone")


def _validate_experiment(item, where, niche_ids_, errors):
    nid = item.get("niche_id")
    _require(isinstance(nid, str) and nid in niche_ids_, errors, f"{where}: unknown niche_id")
    _require(item.get("kind") in EXPERIMENT_KINDS, errors, f"{where}: unknown kind")
    _require(item.get("result") in EXPERIMENT_RESULTS, errors, f"{where}: unknown result")
    for field in ("hypothesis", "next_action"):
        _require(isinstance(item.get(field), str) and bool(item[field]), errors, f"{where}: {field} required")
    limit = item.get("spend_limit_usd")
    _require(_is_amount(limit) and limit >= 0, errors, f"{where}: spend_limit_usd required")


def validate_evidence(data, niche_ids_):
    errors = []
    _require(data.get("schema_version") == 1, errors, "evidence: schema_version must be 1")
    seen = set()
    for key, check in (("commitments", _validate_commitment), ("experiments", _validate_experiment)):
        for index, item in _records(data, key, errors, "evidence"):
            rid = item.get("id")
            where = f"{key}[{index}] {rid}"
            _require(isinstance(rid, str) and bool(rid), errors, f"{where}: id required")
            if isinstance(rid, str):
                _require(rid not in seen, errors, f"{where}: duplicate id")
                seen.add(rid)
            check(item, where, niche_ids_, errors)
    return errors


def paid_commitments(evidence, niche_id):
    """Independent, non-refunded paid commitments for one niche, one per buyer (customer_ref)."""
    by_buyer = {}
    for c in evidence.get("commitments", []):
        if c["niche_id"] == niche_id and c["independent"] is True and c["refunded"] is False:
            by_buyer.setdefault(c["customer_ref"], c)
    return list(by_buyer.values())


def failed_wtp(evidence, niche_id):
    """True when the most recent concluded willingness-to-pay test for the niche failed.

    Experiments are append-only, so list order is chronological.
    """
    concluded = [e["result"] for e in evidence.get("experiments", [])
                 if e["niche_id"] == niche_id and e["kind"] == "wtp" and e["result"] in ("passed", "failed")]
    return bool(concluded) and concluded[-1] == "failed"


def gate(niche, evidence):
    """Initial production gate (section 5.3). Returns (passed, reasons it fails)."""
    reasons = []
    total = score(niche)
    if total < GATE_SCORE:
        reasons.append(f"score {total} < {GATE_SCORE}")
    count = len(paid_commitments(evidence, niche["id"]))
    if count < GATE_COMMITMENTS:
        reasons.append(f"{count}/{GATE_COMMITMENTS} paid commitments")
    if niche["scores"]["distribution"]["score"] < GATE_DISTRIBUTION:
        reasons.append("no plausible distribution channel")
    if niche.get("stop_flags"):
        reasons.append("stop condition: " + ", ".join(niche["stop_flags"]))
    if failed_wtp(evidence, niche["id"]):
        reasons.append("failed willingness-to-pay test overrides score")
    return not reasons, reasons


def _rank_key(niche):
    return (-score(niche), -CONFIDENCE.index(niche["confidence"]), -niche["scores"]["wtp"]["score"], niche["id"])


def ranked(opportunities):
    return sorted(opportunities["niches"], key=_rank_key)


def shortlist(opportunities, evidence, size=SHORTLIST_SIZE):
    """Top niches still worth validating: not rejected/parked, no stop flags, no failed WTP."""
    eligible = [n for n in ranked(opportunities)
                if n["status"] not in ("rejected", "parked") and not n.get("stop_flags")
                and not failed_wtp(evidence, n["id"])]
    return eligible[:size]
