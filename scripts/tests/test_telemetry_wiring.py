"""Guards for mandatory telemetry (AGENTS.md, strategy/decisions/0004).

Every app ships TelemetryKit, starts it at launch, offers the Settings switch, declares it in its privacy
manifest and, when sandboxed, carries the network entitlement it needs. Safari extensions never get network
access. A build without configuration sends nothing, and configuration never lands in the repository.

Run: python3 -m unittest discover -s scripts/tests -v
"""
import contextlib
import io
import json
import os
import plistlib
import re
import stat
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import foundry  # noqa: E402
import foundry_telemetry  # noqa: E402
import telemetry_config  # noqa: E402

NETWORK = "com.apple.security.network.client"
INFO_KEYS = ("FoundryTelemetryEndpoint", "FoundryTelemetryKey", "FoundryTelemetryKeyID", "FoundryTelemetryEnvironment")
# A made-up 32-byte key. Never a real ingestion key.
TEST_KEY = "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8"


def scaffold() -> Path:
    """Scaffold an app into a temporary Apps directory and return its path."""
    apps = Path(tempfile.mkdtemp(prefix="foundry-apps-"))
    original = (foundry.APPS, foundry.ROOT)
    foundry.APPS, foundry.ROOT = apps, apps  # new() prints a path relative to ROOT
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            foundry.new("Sample", "com.runlumi.macfoundry.sample")
    finally:
        foundry.APPS, foundry.ROOT = original
    return apps / "Sample"


def apps() -> list[Path]:
    return sorted(p.parent for p in (ROOT / "Apps").glob("*/project.yml"))


def app_target(app: Path) -> str:
    """The app target's block in project.yml."""
    lines = (app / "project.yml").read_text().split("\n")
    start, end = foundry_telemetry.target_block(lines, app.name)
    return "\n".join(lines[start:end])


def sandboxed(app: Path) -> bool:
    return "ENABLE_APP_SANDBOX: NO" not in app_target(app)


def extension_entitlements(app: Path) -> list[Path]:
    """Entitlements of every non-app target, such as QuietWeb's Safari content blockers."""
    found = re.findall(r"CODE_SIGN_ENTITLEMENTS:\s*(\S+)", (app / "project.yml").read_text())
    return [app / path for path in found if path != "App.entitlements"]


def swift_sources(app: Path, folder: str = "Sources") -> str:
    return "\n".join(p.read_text() for p in sorted((app / folder).rglob("*.swift")))


def assert_wired(case: unittest.TestCase, app: Path) -> None:
    target = app_target(app)
    case.assertIn("product: TelemetryKit", target, app.name)
    case.assertIn("Release: Telemetry.xcconfig", target, app.name)
    xcconfig = (app / "Telemetry.xcconfig").read_text()
    case.assertIn('#include? "../../Telemetry.local.xcconfig"', xcconfig, app.name)
    for line in xcconfig.splitlines():
        case.assertFalse(re.match(r"\s*FOUNDRY_TELEMETRY_\w+\s*=", line), f"{app.name}: {line}")
    plist = re.search(r"^\s+INFOPLIST_FILE:\s*(\S+)", target, re.M).group(1)
    plist_text = (app / plist).read_text()
    for key in INFO_KEYS:
        case.assertIn(f"<key>{key}</key>", plist_text, f"{app.name} {plist}")
    sources = swift_sources(app)
    case.assertRegex(sources, r"init\(\) \{\n\s+TelemetryRuntime\.start\(\)", app.name)
    case.assertIn("TelemetrySettingsPane()", sources, app.name)
    case.assertIn("TelemetryController.live(policy: policy)", sources, app.name)
    if sandboxed(app):
        case.assertIn(NETWORK, (app / "App.entitlements").read_text(), app.name)
    manifest = (app / "Resources" / "PrivacyInfo.xcprivacy").read_text()
    case.assertIn("<key>NSPrivacyTracking</key><false/>", manifest, app.name)
    case.assertIn("NSPrivacyCollectedDataTypeProductInteraction", manifest, app.name)
    case.assertIn("NSPrivacyCollectedDataTypeDeviceID", manifest, app.name)
    case.assertEqual(manifest.count("NSPrivacyCollectedDataTypeLinked</key><false/>"), 2, app.name)
    case.assertEqual(manifest.count("NSPrivacyCollectedDataTypeTracking</key><false/>"), 2, app.name)
    case.assertNotIn("<true/>", manifest, app.name)


class ScaffoldTests(unittest.TestCase):
    """`foundry.py new` wires telemetry into every new app. There is no flag to skip it."""

    @classmethod
    def setUpClass(cls):
        cls.app = scaffold()

    def test_a_new_app_is_wired_like_every_committed_app(self):
        assert_wired(self, self.app)
        self.assertIn(NETWORK, (self.app / "App.entitlements").read_text())
        self.assertIn("com.apple.security.app-sandbox", (self.app / "App.entitlements").read_text())
        self.assertIn("files.user-selected.read-write", (self.app / "App.entitlements").read_text())

    def test_the_scaffold_policy_starts_with_lifecycle_events_only(self):
        runtime = (self.app / "Sources" / "Telemetry.swift").read_text()
        self.assertNotIn("__NAME__", runtime)
        self.assertRegex(runtime, r"events: \[\s*// \"export_done\",\s*\]")

    def test_the_flag_is_gone(self):
        self.assertNotIn("--telemetry", (ROOT / "scripts" / "foundry.py").read_text())

    def test_wiring_twice_changes_nothing(self):
        before = {p: p.read_bytes() for p in self.app.rglob("*") if p.is_file()}
        foundry_telemetry.wire(self.app, "Sample")
        after = {p: p.read_bytes() for p in self.app.rglob("*") if p.is_file()}
        self.assertEqual(before, after)

    def test_a_changed_template_fails_loudly_instead_of_half_patching(self):
        stage = Path(tempfile.mkdtemp(prefix="foundry-stage-"))
        for source in foundry.TEMPLATE.rglob("*"):
            if source.is_file():
                target = stage / source.relative_to(foundry.TEMPLATE)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(source.read_text().replace("__NAME__", "Sample"))
        (stage / "App.entitlements").write_text("<plist/>")
        with self.assertRaises(SystemExit):
            foundry_telemetry.apply(stage, "Sample")


class PortfolioTests(unittest.TestCase):
    """Fails when any app lacks the wiring, the Settings switch or the entitlement, or a Safari extension gains network."""

    def test_every_app_is_wired(self):
        self.assertGreaterEqual(len(apps()), 23)
        for app in apps():
            with self.subTest(app=app.name):
                assert_wired(self, app)

    def test_every_sandboxed_app_has_the_network_entitlement(self):
        lacking = [a.name for a in apps() if sandboxed(a) and NETWORK not in (a / "App.entitlements").read_text()]
        self.assertEqual(lacking, [])

    def test_safari_extensions_never_gain_network_or_telemetry(self):
        extensions = [path for app in apps() for path in extension_entitlements(app)]
        self.assertGreaterEqual(len(extensions), 2, "QuietWeb's two content blockers")
        for entitlements in extensions:
            self.assertNotIn(NETWORK, entitlements.read_text(), str(entitlements))
            folder = entitlements.parent
            for source in folder.rglob("*.swift"):
                self.assertNotIn("Telemetry", source.read_text(), str(source))
            manifest = folder / "Resources" / "PrivacyInfo.xcprivacy"
            self.assertIn("<key>NSPrivacyCollectedDataTypes</key><array/>", manifest.read_text(), str(manifest))
        spec = (ROOT / "Apps" / "QuietWeb" / "project.yml").read_text()
        for target in ("QuietWebBlocker", "QuietWebSocialBlocker"):
            lines = spec.split("\n")
            start, end = foundry_telemetry.target_block(lines, target)
            self.assertNotIn("TelemetryKit", "\n".join(lines[start:end]), target)

    def test_docs_list_exactly_the_apps_with_the_network_entitlement(self):
        text = (ROOT / "docs" / "TELEMETRY.md").read_text()
        block = re.search(r"<!-- network-entitlement -->(.*?)<!-- /network-entitlement -->", text, re.S)
        self.assertIsNotNone(block, "docs/TELEMETRY.md must list the apps between the markers")
        listed = set(re.findall(r"^- (\w+)", block.group(1), re.M))
        having = {a.name for a in apps() if (a / "App.entitlements").exists() and NETWORK in (a / "App.entitlements").read_text()}
        self.assertEqual(listed, having)

    def test_no_shared_module_other_than_telemetry_kit_uses_the_network(self):
        for source in (ROOT / "Sources").rglob("*.swift"):
            if "TelemetryKit" in source.parts:
                continue
            self.assertNotIn("URLSession", source.read_text(), str(source))

    def test_no_third_party_analytics_sdk(self):
        banned = re.compile(r"firebase|amplitude|mixpanel|segment|sentry|posthog|telemetrydeck|appcenter|flurry|aptabase|countly", re.I)
        for app in apps():
            spec = (app / "project.yml").read_text()
            for url in re.findall(r"url:\s*(\S+)", spec):
                self.assertNotRegex(url, banned, app.name)
        self.assertNotRegex((ROOT / "Package.swift").read_text(), banned)

    def test_the_disclosure_is_translated_for_every_locale_an_app_ships(self):
        shipped = set()
        for catalog in (ROOT / "Apps").glob("*/Resources/*.xcstrings"):
            data = json.loads(catalog.read_text())
            shipped.add(data.get("sourceLanguage", "en"))
            for entry in data["strings"].values():
                shipped.update(entry.get("localizations", {}))
        resources = ROOT / "Sources" / "TelemetryKit" / "Resources"
        translated = {p.name.removesuffix(".lproj") for p in resources.glob("*.lproj")}
        self.assertEqual(shipped - translated, set())
        for strings in resources.glob("*.lproj/Localizable.strings"):
            text = strings.read_text()
            for key in ("telemetry.title", "telemetry.summary", "telemetry.detail", "telemetry.unavailable", "telemetry.tab"):
                self.assertIn(f'"{key}" =', text, str(strings))

    def test_configuration_is_never_committed(self):
        self.assertIn("*.local.xcconfig", (ROOT / ".gitignore").read_text())
        committed = [p for p in ROOT.rglob("Telemetry.local.xcconfig") if ".git" not in p.parts]
        for path in committed:
            # A developer may have one locally; it must be ignored, which the pattern above guarantees.
            self.assertTrue(path.name.endswith(".local.xcconfig"))

    def test_only_the_release_workflow_reads_the_telemetry_secrets(self):
        workflows = ROOT / ".github" / "workflows"
        readers = {p.name for p in workflows.glob("*.yml") if "secrets.TELEMETRY_" in p.read_text()}
        self.assertEqual(readers, {"release-build.yml"})
        release = (workflows / "release-build.yml").read_text()
        for name in ("TELEMETRY_ENDPOINT", "TELEMETRY_KEY", "TELEMETRY_KID"):
            self.assertIn(f"${{{{ secrets.{name} }}}}", release)
        self.assertNotRegex(release, r"echo .*TELEMETRY_")
        self.assertNotIn("pull_request", release)


class ConfigTests(unittest.TestCase):
    """The release secrets are validated and written without ever being printed."""

    def test_endpoint_accepts_base_url_bare_host_and_ingest_url(self):
        for value in ("https://telemetry.runlumi.app", "https://telemetry.runlumi.app/", "telemetry.runlumi.app",
                      "https://telemetry.runlumi.app/v1/ingest", " HTTPS://Telemetry.RunLumi.app "):
            self.assertEqual(telemetry_config.normalize_endpoint(value), "telemetry.runlumi.app", value)

    def test_endpoint_rejects_anything_but_an_https_host(self):
        for value in ("http://telemetry.runlumi.app", "https://user:pw@host.app", "https://host.app:8443",
                      "https://host.app/other", "https://host.app?x=1", "localhost", ""):
            with self.assertRaises(telemetry_config.ConfigError, msg=value):
                telemetry_config.normalize_endpoint(value)

    def test_key_must_be_32_bytes_of_base64url(self):
        self.assertEqual(telemetry_config.normalize_key(TEST_KEY + "="), TEST_KEY)
        standard = TEST_KEY.replace("-", "+").replace("_", "/")
        self.assertEqual(telemetry_config.normalize_key(standard), TEST_KEY)
        for value in ("short", TEST_KEY + "AAAA", "not base64!" * 4):
            with self.assertRaises(telemetry_config.ConfigError):
                telemetry_config.normalize_key(value)

    def test_kid_is_a_safe_identifier(self):
        self.assertEqual(telemetry_config.normalize_kid("v1"), "v1")
        for value in ("", "v 1", "x" * 33, "v1;rm"):
            with self.assertRaises(telemetry_config.ConfigError):
                telemetry_config.normalize_kid(value)

    def test_write_creates_a_private_file_and_never_echoes_values(self):
        destination = Path(tempfile.mkdtemp()) / "Telemetry.local.xcconfig"
        environ = {"TELEMETRY_ENDPOINT": "https://telemetry.example.com", "TELEMETRY_KEY": TEST_KEY, "TELEMETRY_KID": "v7"}
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            telemetry_config.write(environ, destination)
        text = destination.read_text()
        self.assertIn("FOUNDRY_TELEMETRY_ENDPOINT = telemetry.example.com\n", text)
        self.assertIn(f"FOUNDRY_TELEMETRY_KEY = {TEST_KEY}\n", text)
        self.assertIn("FOUNDRY_TELEMETRY_KEY_ID = v7\n", text)
        self.assertNotIn("ENVIRONMENT", text)
        self.assertNotIn("//telemetry", text)
        self.assertEqual(stat.S_IMODE(os.stat(destination).st_mode), 0o600)
        self.assertEqual(out.getvalue() + err.getvalue(), "")

    def test_errors_never_contain_the_rejected_value(self):
        rejected = "NOTAKEY-sentinel-value"
        with self.assertRaises(telemetry_config.ConfigError) as caught:
            telemetry_config.write({"TELEMETRY_ENDPOINT": "telemetry.example.com", "TELEMETRY_KEY": rejected, "TELEMETRY_KID": "v1"},
                                   Path(tempfile.mkdtemp()) / "x.xcconfig")
        self.assertNotIn(rejected, str(caught.exception))
        with self.assertRaises(telemetry_config.ConfigError) as missing:
            telemetry_config.write({}, Path(tempfile.mkdtemp()) / "x.xcconfig")
        self.assertIn("TELEMETRY_ENDPOINT", str(missing.exception))

    def test_verify_reports_unexpanded_or_non_production_values(self):
        bundle = Path(tempfile.mkdtemp()) / "Sample.app"
        (bundle / "Contents").mkdir(parents=True)
        def info(**values):
            (bundle / "Contents" / "Info.plist").write_bytes(plistlib.dumps(values))
        info(FoundryTelemetryEndpoint="telemetry.example.com", FoundryTelemetryKey=TEST_KEY,
             FoundryTelemetryKeyID="v1", FoundryTelemetryEnvironment="")
        self.assertEqual(telemetry_config.verify(bundle), [])
        info(FoundryTelemetryEndpoint="", FoundryTelemetryKey="$(FOUNDRY_TELEMETRY_KEY)",
             FoundryTelemetryKeyID="v1", FoundryTelemetryEnvironment="staging")
        problems = telemetry_config.verify(bundle)
        self.assertEqual(len(problems), 3)
        self.assertFalse(any(TEST_KEY in p for p in problems))

    def test_archive_refuses_a_release_without_configuration(self):
        original = telemetry_config.LOCAL
        telemetry_config.LOCAL = Path(tempfile.mkdtemp()) / "missing.xcconfig"
        try:
            self.assertFalse(telemetry_config.is_configured(Path(tempfile.mkdtemp())))
            with self.assertRaises(SystemExit) as caught:
                foundry.archive("Sample", "ABCDE12345")
            self.assertIn("--without-telemetry", str(caught.exception))
        finally:
            telemetry_config.LOCAL = original


if __name__ == "__main__":
    unittest.main()
