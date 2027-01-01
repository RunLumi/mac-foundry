import os
import tempfile
import unittest
from pathlib import Path
from review_check import ROOT, evidence, products


class ReviewTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.addCleanup(os.chdir, os.getcwd())
        os.chdir(temp.name)
        self.app = Path(ROOT, "sample")
        self.app.mkdir(parents=True)
        self.file = self.app / "App.swift"
        self.file.write_text("requestReview()")
        self.entry = dict.fromkeys("wiring native feedback whatsNew writeReview tests".split(), str(self.file))

        tests = self.app / "Tests.swift"
        tests.write_text("func testReviewCooldown() {}")
        self.entry["tests"] = str(tests)

    def test_channels(self):
        evidence(self.app, {"apple": self.entry})
        with self.assertRaises(ValueError):
            evidence(self.app, {"microsoft": self.entry})
        with self.assertRaises(ValueError):
            evidence(self.app, {"direct": self.entry})
        evidence(self.app, {"direct": dict(self.entry, reason="No store")})

    def test_missing(self):
        for field in self.entry:
            entry = self.entry.copy()
            del entry[field]
            with self.assertRaises(ValueError):
                evidence(self.app, {"apple": entry})

    def test_inventory(self):
        self.assertEqual(list(products([str(self.file), "README.md"])), [self.app])
        if ROOT == "apps":
            self.assertEqual(list(products(["apps/ideas/demo/file"])), [Path("apps/ideas/demo")])
