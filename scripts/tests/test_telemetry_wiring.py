"""Guards for opt-in telemetry: a default scaffold and every committed app stay free of it.

Run: python3 -m unittest discover -s scripts/tests -v
"""
import re
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import foundry  # noqa: E402
import foundry_telemetry  # noqa: E402

NETWORK = "com.apple.security.network.client"
# Apps that already carry the entitlement for their own reasons (VoiceLocal: explicit model download).
ALREADY_HAS_NETWORK = {"VoiceLocal"}


def scaffold(telemetry: bool) -> Path:
    """Scaffold an app into a temporary Apps directory and return its path."""
    apps = Path(tempfile.mkdtemp(prefix="foundry-apps-"))
    original = (foundry.APPS, foundry.ROOT)
    foundry.APPS, foundry.ROOT = apps, apps  # new() prints a path relative to ROOT
    try:
        foundry.new("Sample", "com.runlumi.macfoundry.sample", telemetry)
    finally:
        foundry.APPS, foundry.ROOT = original
    return apps / "Sample"


def read(path: Path, relative: str) -> str:
    return (path / relative).read_text()


class DefaultScaffoldTests(unittest.TestCase):
    def test_default_scaffold_has_no_telemetry_and_no_network_entitlement(self):
        app = scaffold(telemetry=False)
        for file in app.rglob("*"):
            if file.is_file():
                text = file.read_text()
                self.assertNotIn("Telemetry", text, file.name)
                self.assertNotIn(NETWORK, text, file.name)
        self.assertFalse((app / "Telemetry.xcconfig").exists())
        self.assertFalse((app / "Sources" / "Telemetry.swift").exists())
        self.assertIn("<array/>", read(app, "Resources/PrivacyInfo.xcprivacy"))


class OptInScaffoldTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.app = scaffold(telemetry=True)

    def test_project_links_telemetry_kit_and_reads_build_settings(self):
        spec = read(self.app, "project.yml")
        self.assertIn("product: TelemetryKit", spec)
        self.assertIn("Debug: Telemetry.xcconfig", spec)
        self.assertIn("INFOPLIST_FILE: Telemetry-Info.plist", spec)
        plist = read(self.app, "Telemetry-Info.plist")
        for key, variable in (("Endpoint", "ENDPOINT"), ("Key", "KEY"), ("KeyID", "KEY_ID"), ("Environment", "ENVIRONMENT")):
            self.assertIn(f"<key>FoundryTelemetry{key}</key><string>$(FOUNDRY_TELEMETRY_{variable})</string>", plist)

    def test_network_entitlement_is_added_only_here(self):
        entitlements = read(self.app, "App.entitlements")
        self.assertIn(NETWORK, entitlements)
        self.assertIn("com.apple.security.app-sandbox", entitlements)
        self.assertIn("files.user-selected.read-write", entitlements)

    def test_app_mounts_consent_in_settings_and_starts_on_appear(self):
        source = read(self.app, "Sources/App.swift")
        self.assertIn("import TelemetryKit", source)
        self.assertIn(".startsTelemetry()", source)
        self.assertIn("TelemetryConsentSettings(controller: TelemetryRuntime.controller)", source)

    def test_overlay_files_are_present_and_policy_starts_empty(self):
        runtime = read(self.app, "Sources/Telemetry.swift")
        self.assertTrue((self.app / "Sources" / "Telemetry.swift").is_file())
        self.assertNotIn("__NAME__", runtime)
        self.assertRegex(runtime, r"events: \[\s*// \"export_done\",\s*\]")
        self.assertIn("#include? \"Telemetry.local.xcconfig\"", read(self.app, "Telemetry.xcconfig"))
        example = read(self.app, "Telemetry.local.xcconfig.example")
        self.assertIn("REPLACE_WITH_INGESTION_KEY", example)

    def test_committed_xcconfig_sets_no_values(self):
        for line in read(self.app, "Telemetry.xcconfig").splitlines():
            self.assertFalse(re.match(r"\s*FOUNDRY_TELEMETRY_\w+\s*=", line), line)

    def test_privacy_manifest_declares_what_is_collected(self):
        manifest = read(self.app, "Resources/PrivacyInfo.xcprivacy")
        self.assertIn("NSPrivacyCollectedDataTypeProductInteraction", manifest)
        self.assertIn("NSPrivacyCollectedDataTypeDeviceID", manifest)
        self.assertEqual(manifest.count("NSPrivacyCollectedDataTypeTracking</key><false/>"), 2)
        self.assertIn("<key>NSPrivacyTracking</key><false/>", manifest)

    def test_a_changed_template_fails_loudly_instead_of_half_patching(self):
        stage = Path(tempfile.mkdtemp(prefix="foundry-stage-"))
        for source in foundry.TEMPLATE.rglob("*"):
            if source.is_file():
                target = stage / source.relative_to(foundry.TEMPLATE)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(source.read_text())
        (stage / "App.entitlements").write_text("<plist/>")
        with self.assertRaises(SystemExit):
            foundry_telemetry.apply(stage, "Sample")


class PortfolioGuardTests(unittest.TestCase):
    """Telemetry stays opt-in per app. These fail if one is wired in, or gains the entitlement, unnoticed."""

    def apps(self):
        return sorted(p.parent for p in (ROOT / "Apps").glob("*/project.yml"))

    def test_no_committed_app_links_or_imports_telemetry(self):
        for app in self.apps():
            self.assertNotIn("TelemetryKit", (app / "project.yml").read_text(), app.name)
            for source in app.rglob("*.swift"):
                self.assertNotIn("TelemetryKit", source.read_text(), str(source))

    def test_only_known_apps_have_the_network_entitlement(self):
        having = {a.name for a in self.apps() if (a / "App.entitlements").exists()
                  and NETWORK in (a / "App.entitlements").read_text()}
        self.assertEqual(having, ALREADY_HAS_NETWORK)

    def test_no_shared_module_other_than_telemetry_kit_uses_the_network(self):
        for source in (ROOT / "Sources").rglob("*.swift"):
            if "TelemetryKit" in source.parts:
                continue
            self.assertNotIn("URLSession", source.read_text(), str(source))

    def test_docs_list_every_app_that_would_need_the_entitlement(self):
        text = (ROOT / "docs" / "TELEMETRY.md").read_text()
        block = re.search(r"<!-- needs-network-entitlement -->(.*?)<!-- /needs-network-entitlement -->", text, re.S)
        self.assertIsNotNone(block, "docs/TELEMETRY.md must list the apps between the markers")
        listed = set(re.findall(r"^- (\w+)", block.group(1), re.M))
        needing = set()
        for app in self.apps():
            spec = (app / "project.yml").read_text()
            entitlements = app / "App.entitlements"
            sandboxed = "ENABLE_APP_SANDBOX: NO" not in spec
            if sandboxed and entitlements.exists() and NETWORK not in entitlements.read_text():
                needing.add(app.name)
        self.assertEqual(listed, needing)


if __name__ == "__main__":
    unittest.main()
