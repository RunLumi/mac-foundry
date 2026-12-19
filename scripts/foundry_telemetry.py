"""TelemetryKit wiring for Foundry apps. Every app ships it (AGENTS.md, strategy/decisions/0004).

`foundry.py new` calls `apply()` on every scaffold. `python3 scripts/foundry_telemetry.py wire <App>` wires
the project files of an existing app; its App.swift still needs `TelemetryRuntime.start()` in `init()` and a
`Settings` scene with `TelemetrySettingsPane()` (or the switch in its existing Settings view).

Every edit is idempotent, and an exact-string edit that no longer matches fails loudly, so a changed template
cannot be half-patched. Read docs/TELEMETRY.md before changing what is wired.
"""
import argparse
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OVERLAY = ROOT / "templates" / "Telemetry"

NETWORK_ENTITLEMENT = "com.apple.security.network.client"
INFO_KEYS = {
    "FoundryTelemetryEndpoint": "$(FOUNDRY_TELEMETRY_ENDPOINT)",
    "FoundryTelemetryKey": "$(FOUNDRY_TELEMETRY_KEY)",
    "FoundryTelemetryKeyID": "$(FOUNDRY_TELEMETRY_KEY_ID)",
    "FoundryTelemetryEnvironment": "$(FOUNDRY_TELEMETRY_ENVIRONMENT)",
}

PRIVACY_COLLECTED = (
    "<key>NSPrivacyCollectedDataTypes</key><array>\n"
    "<dict>\n"
    "<key>NSPrivacyCollectedDataType</key><string>NSPrivacyCollectedDataTypeProductInteraction</string>\n"
    "<key>NSPrivacyCollectedDataTypeLinked</key><false/>\n"
    "<key>NSPrivacyCollectedDataTypeTracking</key><false/>\n"
    "<key>NSPrivacyCollectedDataTypePurposes</key><array><string>NSPrivacyCollectedDataTypePurposeAnalytics</string></array>\n"
    "</dict>\n"
    "<dict>\n"
    "<key>NSPrivacyCollectedDataType</key><string>NSPrivacyCollectedDataTypeDeviceID</string>\n"
    "<key>NSPrivacyCollectedDataTypeLinked</key><false/>\n"
    "<key>NSPrivacyCollectedDataTypeTracking</key><false/>\n"
    "<key>NSPrivacyCollectedDataTypePurposes</key><array><string>NSPrivacyCollectedDataTypePurposeAnalytics</string></array>\n"
    "</dict>\n"
    "</array>"
)

# Scaffold-only edits to templates/App/Sources/App.swift. Existing apps are wired by hand.
SCAFFOLD_APP_EDITS = [
    ("import FoundryDocuments\n", "import FoundryDocuments\nimport TelemetryKit\n"),
    (
        "struct __NAME__App: App {\n    var body: some Scene {\n",
        "struct __NAME__App: App {\n    init() {\n        TelemetryRuntime.start()\n    }\n\n    var body: some Scene {\n",
    ),
    (
        "            Workspace()\n                .frame(minWidth: 640, minHeight: 420)\n        }\n",
        "            Workspace()\n                .frame(minWidth: 640, minHeight: 420)\n        }\n"
        "        Settings {\n            TelemetrySettingsPane()\n        }\n",
    ),
]


class WiringError(SystemExit):
    pass


def fail(message: str) -> None:
    raise WiringError(f"Telemetry wiring: {message}")


def replace_once(text: str, old: str, new: str, where: str) -> str:
    if text.count(old) != 1:
        fail(f"expected exactly one match in {where}. The template changed; update scripts/foundry_telemetry.py.")
    return text.replace(old, new)


def target_block(lines: list[str], name: str) -> tuple[int, int]:
    """Line range of the `targets:` entry for the app target `name` (exclusive end)."""
    try:
        targets = lines.index("targets:")
    except ValueError:
        fail("project.yml has no top-level targets:")
    start = next((i for i in range(targets + 1, len(lines)) if lines[i] == f"  {name}:"), None)
    if start is None:
        fail(f"project.yml has no target {name}")
    end = start + 1
    while end < len(lines) and (lines[end] == "" or lines[end].startswith("   ")):
        end += 1
    return start, end


def key_line(lines: list[str], start: int, end: int, key: str, indent: int = 4) -> int | None:
    prefix = " " * indent + key + ":"
    return next((i for i in range(start, end) if lines[i] == prefix or lines[i].startswith(prefix + " ")), None)


def wire_project_yml(app: Path, name: str) -> str | None:
    """Links TelemetryKit, attaches Telemetry.xcconfig, and returns an existing INFOPLIST_FILE if the target has one."""
    spec = app / "project.yml"
    lines = spec.read_text().split("\n")

    if "packages:" not in lines:
        lines[lines.index("targets:"):lines.index("targets:")] = ["packages:", "  MacFoundry:", "    path: ../..", ""]
    start, end = target_block(lines, name)
    block = lines[start:end]

    if "        product: TelemetryKit" not in block:
        dependencies = key_line(lines, start, end, "dependencies")
        entry = ["      - package: MacFoundry", "        product: TelemetryKit"]
        if dependencies is None:
            settings = key_line(lines, start, end, "settings")
            if settings is None:
                fail(f"{name} target has neither dependencies: nor settings:")
            lines[settings:settings] = ["    dependencies:", *entry]
        else:
            last = dependencies + 1
            while last < len(lines) and lines[last].startswith("      "):
                last += 1
            lines[last:last] = entry
        start, end = target_block(lines, name)

    if key_line(lines, start, end, "configFiles") is None:
        settings = key_line(lines, start, end, "settings")
        if settings is None:
            fail(f"{name} target has no settings:")
        lines[settings:settings] = [
            "    configFiles:",
            "      Debug: Telemetry.xcconfig",
            "      Release: Telemetry.xcconfig",
        ]
        start, end = target_block(lines, name)

    existing = None
    for i in range(start, end):
        match = re.fullmatch(r"\s+INFOPLIST_FILE:\s*(\S+)\s*", lines[i])
        if match:
            existing = match.group(1)
    if existing is None:
        base = key_line(lines, start, end, "base", indent=6)
        if base is None:
            fail(f"{name} target has no settings: base:")
        # Xcode's generated Info.plist ignores custom INFOPLIST_KEY_ names. A partial plist is merged instead.
        lines[base + 1:base + 1] = ["        INFOPLIST_FILE: Telemetry-Info.plist"]
    elif existing != "Telemetry-Info.plist":
        wire_xcodegen_info_properties(lines, start, end, existing)

    spec.write_text("\n".join(lines))
    return None if existing in (None, "Telemetry-Info.plist") else existing


def wire_xcodegen_info_properties(lines: list[str], start: int, end: int, plist: str) -> None:
    """XcodeGen rewrites a plist it generates from `info: properties:`, so the keys must live there too."""
    info = key_line(lines, start, end, "info")
    if info is None:
        return
    path_line = next((i for i in range(info + 1, end) if lines[i].strip() == f"path: {plist}"), None)
    properties = next((i for i in range(info + 1, end) if lines[i] == "      properties:"), None)
    if path_line is None or properties is None:
        fail(f"info: block for {plist} has no properties:")
    if any("FoundryTelemetryEndpoint" in lines[i] for i in range(info, end)):
        return
    lines[properties + 1:properties + 1] = [f'        {key}: "{value}"' for key, value in INFO_KEYS.items()]


def wire_info_plist(app: Path, plist: str | None) -> None:
    if plist is None:
        target = app / "Telemetry-Info.plist"
        if not target.exists():
            target.write_text((OVERLAY / "Telemetry-Info.plist").read_text())
        return
    target = app / plist
    text = target.read_text()
    if "FoundryTelemetryEndpoint" in text:
        return
    closing = text.rstrip().rfind("</dict>")
    if closing < 0:
        fail(f"{plist} has no closing </dict>")
    indent = "\t" if "\n\t<key>" in text else ""
    entries = "".join(f"{indent}<key>{k}</key>\n{indent}<string>{v}</string>\n" for k, v in INFO_KEYS.items())
    target.write_text(text[:closing] + entries + text[closing:])


def wire_entitlements(app: Path) -> bool:
    """Adds network.client to a sandboxed app. Returns True when it was added. Unsandboxed apps need none."""
    entitlements = app / "App.entitlements"
    if not entitlements.exists():
        return False
    text = entitlements.read_text()
    if NETWORK_ENTITLEMENT in text:
        return False
    entitlements.write_text(replace_once(
        text, "</dict></plist>", f"<key>{NETWORK_ENTITLEMENT}</key><true/>\n</dict></plist>", entitlements.name
    ))
    return True


def wire_privacy_manifest(app: Path) -> None:
    manifest = app / "Resources" / "PrivacyInfo.xcprivacy"
    text = manifest.read_text()
    if "NSPrivacyCollectedDataTypeProductInteraction" in text:
        return
    manifest.write_text(replace_once(text, "<key>NSPrivacyCollectedDataTypes</key><array/>", PRIVACY_COLLECTED, manifest.name))


def wire_sources(app: Path, name: str) -> None:
    sources = app / "Sources"
    if any(p.name == "Telemetry.swift" for p in sources.rglob("Telemetry.swift")):
        return
    folder = sources / "UI" if (sources / "UI").is_dir() else sources
    (folder / "Telemetry.swift").write_text((OVERLAY / "Sources" / "Telemetry.swift").read_text().replace("__NAME__", name))


def wire_xcconfig(app: Path, name: str) -> None:
    target = app / "Telemetry.xcconfig"
    if not target.exists():
        target.write_text((OVERLAY / "Telemetry.xcconfig").read_text().replace("__NAME__", name))


def wire(app: Path, name: str) -> bool:
    """Wires everything except App.swift. Idempotent. Returns True if the network entitlement was added."""
    wire_info_plist(app, wire_project_yml(app, name))
    wire_xcconfig(app, name)
    wire_sources(app, name)
    wire_privacy_manifest(app)
    return wire_entitlements(app)


def apply(stage: Path, name: str) -> None:
    """Wires a freshly staged scaffold, including its App.swift."""
    source = stage / "Sources" / "App.swift"
    text = source.read_text()
    for old, new in SCAFFOLD_APP_EDITS:
        text = replace_once(text, old.replace("__NAME__", name), new.replace("__NAME__", name), "Sources/App.swift")
    wire(stage, name)
    source.write_text(text)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("command", choices=["wire"])
    parser.add_argument("apps", nargs="+")
    args = parser.parse_args()
    for name in args.apps:
        app = ROOT / "Apps" / name
        if not (app / "project.yml").is_file():
            raise SystemExit(f"Unknown app: {name}")
        added = wire(app, name)
        print(f"{name}: wired{' (added network.client)' if added else ''}")


if __name__ == "__main__":
    main()
