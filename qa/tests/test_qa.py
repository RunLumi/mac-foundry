import copy
import importlib.util
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("foundry_qa", ROOT / "scripts/qa.py")
qa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(qa)

class ReleaseEvidenceTests(unittest.TestCase):
    def setUp(self):
        self.spec = qa.rubric()
        self.commit = "a" * 40
        self.fingerprint = "b" * 64
        self.record = qa.candidate(self.spec, "ArchiveFlow", self.commit, self.fingerprint, "1.0", "1")

    def evaluate(self, record=None):
        return qa.evaluate(self.spec, self.record if record is None else record, self.commit, self.fingerprint)

    def complete_fixture(self):
        self.record["first_release"] = False
        for item in self.record["checks"].values():
            item.update(status="pass", reviewer="Fixture only", tested_at="2026-12-06T00:00:00Z",
                        environment="Synthetic", observed="Expected fixture outcome", evidence=["fixture reference"])
        for item in self.record["scores"].values():
            item.update(rating=4, rationale="Synthetic test only", reviewer="Fixture only", evidence=["fixture"])
        self.record["review"].update(decision="qa_verified", reviewer="Fixture reviewer",
            reviewed_at="2026-12-06T00:00:00Z", evidence=["fixture"])

    def test_catalog_coverage_and_weights(self):
        names = {p.parent.name for p in (ROOT / "Apps").glob("*/project.yml")}
        self.assertTrue(names <= set(self.spec["apps"]), "Every real app needs a rubric/smoke entry")
        self.assertEqual(sum(self.spec["weights"].values()), 100)
        self.assertEqual(len(self.spec["hard_gates"]), 15)
        self.assertEqual(len(self.spec["quality_gates"]), 8)
        self.assertEqual(len([x for x in self.spec["apps"].values() if x["commercial"]]), 14)
        self.assertEqual(len(qa.checks(self.spec, "ArchiveFlow")), 26)

    def test_unknown_never_scores(self):
        result = self.evaluate()
        self.assertFalse(result["ready"])
        self.assertIsNone(result["score"])
        self.assertIn("QA BLOCKED", qa.render(self.record, result))

    def test_complete_synthetic_structure(self):
        self.complete_fixture()
        self.assertTrue(self.evaluate()["ready"])
        self.assertEqual(self.evaluate()["score"], 100)

    def test_identity_and_stale_evidence(self):
        self.complete_fixture()
        self.record["checks"]["G01"]["source_commit"] = "c" * 40
        self.assertFalse(self.evaluate()["ready"])
        self.assertIsNone(self.evaluate()["score"])
        self.complete_fixture()
        self.record["source_commit"] = "d" * 40
        self.assertFalse(self.evaluate()["ready"])

    def test_na_first_release_only(self):
        self.complete_fixture()
        self.record["checks"]["G12"].update(status="na", rationale="No prior production release, synthetic fixture")
        self.assertFalse(self.evaluate()["ready"])
        self.record["first_release"] = True
        self.assertTrue(self.evaluate()["ready"])
        self.record["checks"]["Q03"].update(status="na", rationale="Do not bypass icon")
        self.assertFalse(self.evaluate()["ready"])

    def test_threshold_and_floor(self):
        self.complete_fixture()
        self.record["scores"]["correctness_recovery"]["rating"] = 3
        self.assertFalse(self.evaluate()["ready"])
        self.assertAlmostEqual(self.evaluate()["score"], 92.5)
        self.complete_fixture()
        self.record["scores"]["delight"]["rating"] = 2.5
        self.assertFalse(self.evaluate()["ready"])

    def test_open_defects_and_missing_review(self):
        self.complete_fixture()
        self.record["defects"] = [{"id":"D1", "description":"Fixture defect", "owner":"QA",
            "disposition":"Investigate", "severity":"high", "state":"accepted"}]
        self.assertFalse(self.evaluate()["ready"])
        self.assertIsNone(self.evaluate()["score"])
        self.record["defects"] = []
        self.record["review"]["decision"] = "pending"
        self.assertFalse(self.evaluate()["ready"])

    def test_demo_never_authorizes(self):
        self.complete_fixture()
        self.record["synthetic_demo"] = True
        self.assertFalse(self.evaluate()["ready"])
        self.assertIsNone(self.evaluate()["score"])

    def test_missing_check_and_unsafe_html(self):
        self.complete_fixture()
        del self.record["checks"]["G03"]
        self.assertFalse(self.evaluate()["ready"])
        self.record["app"] = "<script>alert(1)</script>"
        report = qa.render(self.record, self.evaluate())
        self.assertNotIn("<script>alert(1)</script>", report)
        self.assertIn("&lt;script&gt;", report)

    def test_duplicate_json_and_no_overwrite(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp, "file.json")
            qa.fresh_output(path, '{"x":1,"x":2}')
            with self.assertRaises(ValueError):
                qa.read_json(path)
            with self.assertRaises(FileExistsError):
                qa.fresh_output(path, "replace")

if __name__ == "__main__":
    unittest.main()
