"""Opt-in telemetry wiring for a freshly staged app. Used by `foundry.py new --telemetry` only.

A default scaffold has no TelemetryKit dependency, no network entitlement and no telemetry code.
Each edit below is an exact-string replacement that fails loudly, so a changed template cannot be
half-patched. See docs/TELEMETRY.md.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OVERLAY = ROOT / "templates" / "Telemetry"

NETWORK_ENTITLEMENT = "com.apple.security.network.client"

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

EDITS = {
    "project.yml": [
        (
            "      - package: MacFoundry\n        product: FoundryDocuments\n",
            "      - package: MacFoundry\n        product: FoundryDocuments\n"
            "      - package: MacFoundry\n        product: TelemetryKit\n",
        ),
        (
            "    settings:\n      base:\n",
            "    configFiles:\n      Debug: Telemetry.xcconfig\n      Release: Telemetry.xcconfig\n"
            "    settings:\n      base:\n"
            # Xcode's generated Info.plist ignores custom INFOPLIST_KEY_ names. A partial plist is merged instead.
            "        INFOPLIST_FILE: Telemetry-Info.plist\n",
        ),
    ],
    "App.entitlements": [
        (
            "</dict></plist>",
            f"<key>{NETWORK_ENTITLEMENT}</key><true/>\n</dict></plist>",
        ),
    ],
    "Sources/App.swift": [
        (
            "import FoundryDocuments\n",
            "import FoundryDocuments\nimport TelemetryKit\n",
        ),
        (
            "            Workspace()\n                .frame(minWidth: 640, minHeight: 420)\n        }\n",
            "            Workspace()\n                .frame(minWidth: 640, minHeight: 420)\n                .startsTelemetry()\n        }\n"
            "        Settings {\n            TelemetryConsentSettings(controller: TelemetryRuntime.controller)\n        }\n",
        ),
    ],
    "Resources/PrivacyInfo.xcprivacy": [
        ("<key>NSPrivacyCollectedDataTypes</key><array/>", PRIVACY_COLLECTED),
    ],
}

OVERLAY_FILES = [
    "Sources/Telemetry.swift",
    "Telemetry.xcconfig",
    "Telemetry-Info.plist",
    "Telemetry.local.xcconfig.example",
]


def apply(stage: Path, name: str) -> None:
    """Patch the app staged at `stage` in place."""
    for relative, replacements in EDITS.items():
        target = stage / relative
        text = target.read_text()
        for old, new in replacements:
            if text.count(old) != 1:
                raise SystemExit(
                    f"Telemetry wiring: expected exactly one match in {relative}. "
                    "The app template changed; update scripts/foundry_telemetry.py."
                )
            text = text.replace(old, new)
        target.write_text(text)
    for relative in OVERLAY_FILES:
        destination = stage / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text((OVERLAY / relative).read_text().replace("__NAME__", name))
