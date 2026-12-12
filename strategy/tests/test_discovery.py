import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("discovery", ROOT / "scripts/discovery.py")
discovery = importlib.util.module_from_spec(spec)
spec.loader.exec_module(discovery)


class DiscoveryTests(unittest.TestCase):
    def draft(self):
        return json.loads((ROOT / "strategy/discovery/template.json").read_text())

    def test_draft_not_release(self):
        d = self.draft()
        self.assertEqual(discovery.validate(d, d["app"]), [])
        self.assertTrue(any("demand not observed" in e for e in discovery.validate(d, d["app"], True)))
        self.assertTrue(any("missing actual distribution" in e for e in discovery.validate(d, d["app"], True)))

    def test_utf8_limit(self):
        l = {"name": "Example", "subtitle": "Private log", "description": "Local work.", "keywords": "界" * 34}
        self.assertTrue(any("100 UTF-8 bytes" in e for e in discovery.listing_errors(l)))
        l["keywords"] = "private,offline"
        self.assertEqual(discovery.listing_errors(l), [])

    def test_no_fake_demand(self):
        d = self.draft()
        d["intents"][0]["evidence"]["value"] = 42
        self.assertTrue(discovery.validate(d, d["app"]))

    def test_registry_and_duplicate(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            registry = root / discovery.REGISTRY
            registry.parent.mkdir(parents=True)
            registry.write_text(json.dumps({"schema_version": 1, "apps": [{"app": "One"}, {"app": "Two"}]}))
            for app in ("One", "Two"):
                path = root / "Apps" / app
                path.mkdir(parents=True)
                (path / "project.yml").touch()
                d = self.draft()
                d["app"] = app
                d["intents"][0]["query"] = "local PDF"
                (path / "DISCOVERY.json").write_text(json.dumps(d))
            self.assertTrue(any("Duplicate primary" in e for e in discovery.check(root)[0]))
            (root / "Apps/Two/DISCOVERY.json").unlink()
            self.assertEqual(discovery.check(root)[1], ["Two"])
            self.assertTrue(any("missing DISCOVERY" in e for e in discovery.check(root, "Two")[0]))

    def test_repo_registry(self):
        errors, _ = discovery.check(ROOT)
        self.assertEqual(errors, [])
