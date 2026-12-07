import copy
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
import strategy  # noqa: E402
import strategy_economics as econ  # noqa: E402
import strategy_ledger as ledger  # noqa: E402


class FirstPurchaseTableTests(unittest.TestCase):
    """Reproduces the 'Illustrative economics' table in STRATEGY.md section 8."""

    TABLE = {9.99: (7.24, 5.07, 0.20), 19.99: (15.48, 10.84, 0.43), 29.99: (23.73, 16.61, 0.66),
             39.99: (31.97, 22.38, 0.90), 49.99: (40.22, 28.15, 1.13)}

    def test_table(self):
        for price, (m0, cac, cpc) in self.TABLE.items():
            unit = econ.first_purchase(price)
            self.assertAlmostEqual(unit.contribution, m0, delta=0.005, msg=price)
            self.assertAlmostEqual(unit.cac_target, cac, delta=0.005, msg=price)
            self.assertAlmostEqual(unit.cpc_target, cpc, delta=0.005, msg=price)
            self.assertEqual(unit.cac_break_even, unit.contribution)

    def test_cheap_app_cannot_buy_customers(self):
        cheap = econ.click_scenario(9.99, cpc=0.60, cvr=0.04, clicks=1)
        pro = econ.click_scenario(29.99, cpc=0.60, cvr=0.04, clicks=1)
        self.assertAlmostEqual(cheap.cac, 15.0)
        self.assertAlmostEqual(econ.first_purchase_contribution(9.99) - cheap.cac, -7.76, delta=0.005)
        self.assertAlmostEqual(econ.first_purchase_contribution(29.99) - pro.cac, 8.73, delta=0.005)

    def test_thirty_percent_fee(self):
        unit = econ.first_purchase(29.99, fee=0.30)
        self.assertAlmostEqual(unit.contribution, 19.36, delta=0.005)
        self.assertAlmostEqual(unit.cac_target, 13.55, delta=0.005)

    def test_rejects_invalid_inputs(self):
        for kwargs in ({"price": 0}, {"price": 10, "fee": 1}, {"price": 10, "refund": -0.1},
                       {"price": 10, "variable": -1}):
            with self.assertRaises(ValueError):
                econ.first_purchase_contribution(**kwargs)
        with self.assertRaises(ValueError):
            econ.click_scenario(29.99, cpc=0.6, cvr=0.04, incremental_share=0)


class SensitivityTableTests(unittest.TestCase):
    """Reproduces 'Sensitivity: 1,000 clicks at $29.99' in section 8."""

    def test_rows(self):
        for cpc, cvr, buyers, cac, contribution in ((0.90, 0.02, 20, 45.00, -425),
                                                    (0.60, 0.04, 40, 15.00, 349),
                                                    (0.40, 0.06, 60, 6.67, 1024)):
            s = econ.click_scenario(29.99, cpc, cvr, 1000)
            self.assertAlmostEqual(s.buyers, buyers)
            self.assertAlmostEqual(s.cac, cac, delta=0.005)
            self.assertAlmostEqual(s.contribution_after_ads, contribution, delta=1)

    def test_half_incremental_doubles_cac(self):
        s = econ.click_scenario(29.99, 0.60, 0.04, 1000, incremental_share=0.5)
        self.assertAlmostEqual(s.cac, 30.0)
        self.assertAlmostEqual(s.contribution_after_ads, -125, delta=1)

    def test_zero_buyers_is_infinite_cac(self):
        self.assertEqual(econ.click_scenario(29.99, 0.60, 0.0, 100).cac, float("inf"))

    def test_stop_loss_is_three_target_cac(self):
        self.assertAlmostEqual(econ.stop_loss(29.99), 3 * 16.61, delta=0.02)


class SubscriptionTests(unittest.TestCase):
    """Reproduces section 9 subscription and portfolio illustrations."""

    def test_margin(self):
        self.assertAlmostEqual(econ.subscription_margin(), 6.24, delta=0.005)

    def test_twelve_month_table(self):
        margin = econ.subscription_margin()
        for attach, churn, expected in ((0.0, 0.08, 0.0), (0.03, 0.15, 1.07), (0.10, 0.08, 4.93),
                                        (0.20, 0.04, 12.08)):
            self.assertAlmostEqual(econ.subscription_12_month(attach, churn, margin), expected, delta=0.005)
        self.assertAlmostEqual(econ.subscription_12_month(0.1, 0, margin), 12 * 0.1 * margin)

    def test_portfolio_month_12_and_steady_state(self):
        m12 = econ.portfolio_month(12)
        steady = econ.portfolio_month(None)
        self.assertAlmostEqual(m12.core_sales, 8997, delta=0.5)
        self.assertAlmostEqual(m12.subscribers, 237, delta=0.5)
        self.assertAlmostEqual(m12.plus_mrr, 2369, delta=1)
        self.assertAlmostEqual(m12.gross_revenue, 11366, delta=1)
        self.assertAlmostEqual(m12.contribution, 4097, delta=1.5)
        self.assertAlmostEqual(steady.subscribers, 375, delta=0.01)
        self.assertAlmostEqual(steady.plus_mrr, 3746, delta=1)
        self.assertAlmostEqual(steady.gross_revenue, 12743, delta=1)
        self.assertAlmostEqual(steady.contribution, 4957, delta=1.5)
        self.assertAlmostEqual(m12.contribution_without_plus, 2618, delta=1)


def niche(nid="pdf-tool", **overrides):
    base = {
        "id": nid, "title": "PDF tool", "family": "document-operations", "job": "Do the job",
        "buyer": "Consultant", "status": "candidate", "confidence": "medium", "stop_flags": [],
        "competitors": [{"name": "Rival", "url": "https://example.com", "price": "$30", "model": "one-time"}],
        "complaints": [{"summary": "slow", "url": "https://example.com/r"}],
        "demand_signals": [{"signal": "paid tier", "url": "https://example.com/p"}],
        "scores": {key: {"score": 5, "why": "fixture"} for key in ledger.WEIGHTS},
    }
    base.update(overrides)
    return base


def commitment(cid, nid="pdf-tool", **overrides):
    base = {"id": cid, "niche_id": nid, "kind": "paid_beta", "date": "2026-12-07", "amount": 29.99,
            "currency": "USD", "customer_ref": f"prospect-{cid[1:]:0>3}", "proof": "private CRM", "independent": True,
            "refunded": False}
    base.update(overrides)
    return base


class LedgerTests(unittest.TestCase):
    def setUp(self):
        self.opps = {"schema_version": 1, "retrieved": "2026-12-07", "niches": [niche()]}
        self.evidence = {"schema_version": 1, "commitments": [], "experiments": []}

    def test_weighted_score(self):
        self.assertEqual(ledger.score(niche()), 100)
        n = niche(scores={k: {"score": 3, "why": "x"} for k in ledger.WEIGHTS})
        self.assertEqual(ledger.score(n), 60)

    def test_valid_fixture(self):
        self.assertEqual(ledger.validate_opportunities(self.opps), [])
        self.assertEqual(ledger.validate_evidence(self.evidence, {"pdf-tool"}), [])

    def test_rejects_bad_scores_and_sources(self):
        bad = niche(scores={k: {"score": 6, "why": ""} for k in ledger.WEIGHTS},
                    competitors=[{"name": "X", "url": "example.com"}], stop_flags=["made_up"])
        errors = ledger.validate_opportunities({**self.opps, "niches": [bad, niche()]})
        self.assertTrue(any("score must be an integer 0-5" in e for e in errors))
        self.assertTrue(any("rationale required" in e for e in errors))
        self.assertTrue(any("http(s) URL" in e for e in errors))
        self.assertTrue(any("unknown stop flags" in e for e in errors))
        self.assertTrue(any("duplicate id" in e for e in errors))

    def test_missing_criterion_rejected(self):
        n = niche()
        del n["scores"]["wtp"]
        self.assertTrue(ledger.validate_opportunities({**self.opps, "niches": [n]}))

    def test_research_alone_never_passes_gate(self):
        passed, reasons = ledger.gate(niche(), self.evidence)
        self.assertFalse(passed)
        self.assertIn("0/3 paid commitments", reasons)

    def test_three_independent_commitments_pass(self):
        self.evidence["commitments"] = [commitment(f"c{i}") for i in range(3)]
        self.assertEqual(ledger.gate(niche(), self.evidence), (True, []))

    def test_refunded_or_dependent_commitments_do_not_count(self):
        self.evidence["commitments"] = [commitment("c1"), commitment("c2", refunded=True),
                                        commitment("c3", independent=False), commitment("c4", nid="other")]
        self.assertEqual(len(ledger.paid_commitments(self.evidence, "pdf-tool")), 1)

    def test_failed_wtp_overrides_high_score(self):
        self.evidence["commitments"] = [commitment(f"c{i}") for i in range(3)]
        self.evidence["experiments"] = [{"id": "e1", "niche_id": "pdf-tool", "kind": "wtp", "result": "failed",
                                         "hypothesis": "h", "next_action": "n", "spend_limit_usd": 0}]
        passed, reasons = ledger.gate(niche(), self.evidence)
        self.assertFalse(passed)
        self.assertIn("failed willingness-to-pay test overrides score", reasons)
        self.assertEqual(ledger.shortlist(self.opps, self.evidence), [])

    def test_low_score_weak_channel_and_stop_flag_block_gate(self):
        n = niche(scores={k: {"score": 1, "why": "x"} for k in ledger.WEIGHTS}, stop_flags=["free_equivalent"])
        self.evidence["commitments"] = [commitment(f"c{i}") for i in range(3)]
        _, reasons = ledger.gate(n, self.evidence)
        self.assertEqual(len(reasons), 3)

    def test_customer_ref_must_be_pseudonym(self):
        for ref in ("jane@example.com", "+84 912 345 678", "", "Nguyen Van A", "cust 12345678", 7):
            errors = ledger.validate_evidence({**self.evidence, "commitments": [commitment("c1", customer_ref=ref)]},
                                              {"pdf-tool"})
            self.assertTrue(any("pseudonym" in e for e in errors), ref)

    def test_evidence_must_reference_known_niche_and_positive_amount(self):
        errors = ledger.validate_evidence({**self.evidence, "commitments": [commitment("c1", nid="nope", amount=0)]},
                                          {"pdf-tool"})
        self.assertTrue(any("unknown niche_id" in e for e in errors))
        self.assertTrue(any("positive" in e for e in errors))

    def test_same_buyer_counts_once(self):
        self.evidence["commitments"] = [commitment(f"c{i}", customer_ref="lawyer-001") for i in range(3)]
        self.assertEqual(len(ledger.paid_commitments(self.evidence, "pdf-tool")), 1)
        self.assertFalse(ledger.gate(niche(), self.evidence)[0])

    def test_flags_must_be_booleans(self):
        for field in ("independent", "refunded"):
            errors = ledger.validate_evidence(
                {**self.evidence, "commitments": [commitment("c1", **{field: "false"})]}, {"pdf-tool"})
            self.assertTrue(any(f"{field} must be true or false" in e for e in errors))

    def test_bool_and_infinite_numbers_rejected(self):
        n = niche()
        n["scores"]["wtp"]["score"] = True
        self.assertTrue(ledger.validate_opportunities({**self.opps, "niches": [n]}))
        for amount in (True, float("inf")):
            errors = ledger.validate_evidence({**self.evidence, "commitments": [commitment("c1", amount=amount)]},
                                              {"pdf-tool"})
            self.assertTrue(any("positive number" in e for e in errors), amount)

    def test_malformed_shapes_return_errors_not_crashes(self):
        broken = [{"schema_version": 1, "retrieved": "2026-12-07", "niches": ["not an object"]},
                  {"schema_version": 1, "retrieved": "2026-12-07", "niches": "nope"},
                  {**self.opps, "niches": [niche(scores=[1, 2]), niche("b", id=["x"])]},
                  {**self.opps, "niches": [niche(competitors=["x"], complaints="y", stop_flags="free_equivalent")]}]
        for data in broken:
            self.assertTrue(ledger.validate_opportunities(data))
        for evidence in ({"schema_version": 1, "commitments": ["x"], "experiments": {}},
                         {"schema_version": 1, "commitments": [commitment("c1", id=["x"], niche_id=["y"])]}):
            self.assertTrue(ledger.validate_evidence(evidence, {"pdf-tool"}))
        self.assertEqual(ledger.niche_ids({"niches": [{"id": ["x"]}, "y", niche()]}), {"pdf-tool"})

    def test_load_reports_missing_and_non_object_files(self):
        import tempfile
        with tempfile.TemporaryDirectory() as folder:
            with self.assertRaises(ledger.LedgerError):
                ledger.load(Path(folder) / "missing.json")
            path = Path(folder) / "list.json"
            path.write_text("[]")
            with self.assertRaises(ledger.LedgerError):
                ledger.load(path)

    def test_later_passed_wtp_supersedes_earlier_failure(self):
        base = {"niche_id": "pdf-tool", "kind": "wtp", "hypothesis": "h", "next_action": "n", "spend_limit_usd": 0}
        self.evidence["experiments"] = [{**base, "id": "e1", "result": "failed"},
                                        {**base, "id": "e2", "result": "passed"},
                                        {**base, "id": "e3", "result": "running"}]
        self.assertFalse(ledger.failed_wtp(self.evidence, "pdf-tool"))

    def test_shortlist_order_and_exclusions(self):
        low = niche("low", scores={k: {"score": 2, "why": "x"} for k in ledger.WEIGHTS})
        flagged = niche("flagged", stop_flags=["ai_prompt_replaceable"])
        parked = niche("parked", status="parked")
        tie_low_conf = niche("tie", confidence="low")
        self.opps["niches"] = [low, flagged, parked, tie_low_conf, niche()]
        ids = [n["id"] for n in ledger.shortlist(self.opps, self.evidence)]
        self.assertEqual(ids, ["pdf-tool", "tie", "low"])


class RepositoryLedgerTests(unittest.TestCase):
    """The committed ledgers must validate and the generated report must be current."""

    def test_committed_ledgers_valid_and_report_fresh(self):
        opportunities, evidence = strategy.load_all()
        self.assertGreaterEqual(len(opportunities["niches"]), 30)
        self.assertEqual(strategy.REPORT.read_text(), strategy.render(opportunities, evidence))

    def test_research_caps_hold_without_our_own_evidence(self):
        opportunities, evidence = strategy.load_all()
        for n in opportunities["niches"]:
            if not ledger.paid_commitments(evidence, n["id"]):
                self.assertLessEqual(n["scores"]["wtp"]["score"], 3, n["id"])
                self.assertLessEqual(n["scores"]["distribution"]["score"], 2, n["id"])
                self.assertFalse(ledger.gate(n, evidence)[0], n["id"])


if __name__ == "__main__":
    unittest.main()
