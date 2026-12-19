#!/usr/bin/env python3
"""Inject the telemetry endpoint, ingestion key and key id into builds without committing or printing them.

    TELEMETRY_ENDPOINT=... TELEMETRY_KEY=... TELEMETRY_KID=... python3 scripts/telemetry_config.py write
    python3 scripts/telemetry_config.py check [App]
    python3 scripts/telemetry_config.py verify path/to/App.app

`write` validates the three variables and writes the repository-wide Telemetry.local.xcconfig (gitignored,
mode 0600). Every app's committed Telemetry.xcconfig includes it, and Telemetry-Info.plist (or the app's own
Info.plist) carries the values into the built app. Release CI runs this from GitHub Actions secrets.

Accepted formats:
- TELEMETRY_ENDPOINT: the service base URL, `https://telemetry.runlumi.app`. A bare host and the full ingest
  URL (`https://telemetry.runlumi.app/v1/ingest`) are accepted too. Only https; no port, credentials or query.
- TELEMETRY_KEY: the 32-byte AES-256 ingestion key as base64url (43 characters, padding optional). Standard
  base64 (+ and /) is converted. Never the admin token.
- TELEMETRY_KID: the key id the service maps to that key, 1-32 of A-Z a-z 0-9 _ -, for example `v1`.

The environment is never written: Release builds report `production` and Debug builds `development`.
Nothing here prints a value, only which fields are present. See docs/TELEMETRY.md.
"""
import argparse
import base64
import os
import plistlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCAL = ROOT / "Telemetry.local.xcconfig"
HOST = re.compile(r"[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+")
KID = re.compile(r"[A-Za-z0-9_-]{1,32}")


class ConfigError(ValueError):
    """A message that never contains the rejected value."""


def normalize_endpoint(value: str) -> str:
    """Returns a bare host. `.xcconfig` treats `//` as a comment, so a scheme cannot be written there."""
    text = value.strip()
    if not text:
        raise ConfigError("TELEMETRY_ENDPOINT is empty")
    if "://" in text:
        scheme, rest = text.split("://", 1)
        if scheme.lower() != "https":
            raise ConfigError("TELEMETRY_ENDPOINT must use https")
    else:
        rest = text
    host, _, path = rest.partition("/")
    if path.rstrip("/") not in ("", "v1/ingest"):
        raise ConfigError("TELEMETRY_ENDPOINT must be the base URL (https://host) or https://host/v1/ingest")
    if not HOST.fullmatch(host):
        raise ConfigError("TELEMETRY_ENDPOINT must be a plain host name: no port, credentials, query or fragment")
    return host.lower()


def normalize_key(value: str) -> str:
    text = value.strip().rstrip("=").replace("+", "-").replace("/", "_")
    if not re.fullmatch(r"[A-Za-z0-9_-]+", text):
        raise ConfigError("TELEMETRY_KEY must be base64url")
    try:
        raw = base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))
    except ValueError:
        raise ConfigError("TELEMETRY_KEY must be base64url") from None
    if len(raw) != 32:
        raise ConfigError("TELEMETRY_KEY must decode to exactly 32 bytes")
    return text


def normalize_kid(value: str) -> str:
    text = value.strip()
    if not KID.fullmatch(text):
        raise ConfigError("TELEMETRY_KID must be 1-32 characters of A-Z a-z 0-9 _ -")
    return text


def render(endpoint: str, key: str, kid: str) -> str:
    return (
        "// Written by scripts/telemetry_config.py. Gitignored; never commit. See docs/TELEMETRY.md.\n"
        f"FOUNDRY_TELEMETRY_ENDPOINT = {normalize_endpoint(endpoint)}\n"
        f"FOUNDRY_TELEMETRY_KEY = {normalize_key(key)}\n"
        f"FOUNDRY_TELEMETRY_KEY_ID = {normalize_kid(kid)}\n"
    )


def write(environ: dict[str, str], destination: Path = LOCAL) -> None:
    missing = [name for name in ("TELEMETRY_ENDPOINT", "TELEMETRY_KEY", "TELEMETRY_KID") if not environ.get(name, "").strip()]
    if missing:
        raise ConfigError("missing " + ", ".join(missing))
    text = render(environ["TELEMETRY_ENDPOINT"], environ["TELEMETRY_KEY"], environ["TELEMETRY_KID"])
    descriptor = os.open(destination, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(descriptor, "w") as handle:
        handle.write(text)
    os.chmod(destination, 0o600)


def settings(path: Path) -> dict[str, str]:
    values = {}
    if path.is_file():
        for line in path.read_text().splitlines():
            match = re.fullmatch(r"\s*(FOUNDRY_TELEMETRY_\w+)\s*=\s*(.*?)\s*", line)
            if match:
                values[match.group(1)] = match.group(2)
    return values


def is_configured(app: Path | None = None) -> bool:
    """True when the repository-wide or the app's own local xcconfig sets an endpoint and a key."""
    merged = settings(LOCAL)
    if app is not None:
        merged.update({k: v for k, v in settings(app / "Telemetry.local.xcconfig").items() if v})
    return bool(merged.get("FOUNDRY_TELEMETRY_ENDPOINT")) and bool(merged.get("FOUNDRY_TELEMETRY_KEY"))


def verify(app_bundle: Path, require_production: bool = True) -> list[str]:
    """Problems with a built app's telemetry keys, described without their values."""
    info = plistlib.loads((app_bundle / "Contents" / "Info.plist").read_bytes())
    problems = []
    for key in ("FoundryTelemetryEndpoint", "FoundryTelemetryKey", "FoundryTelemetryKeyID"):
        value = info.get(key, "")
        if not isinstance(value, str) or not value or value.startswith("$("):
            problems.append(f"{key} is missing or unexpanded")
    environment = info.get("FoundryTelemetryEnvironment", "")
    if require_production and environment not in ("", "production"):
        problems.append("FoundryTelemetryEnvironment overrides the release environment")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    subs = parser.add_subparsers(dest="command", required=True)
    subs.add_parser("write")
    check = subs.add_parser("check")
    check.add_argument("app", nargs="?")
    verify_parser = subs.add_parser("verify")
    verify_parser.add_argument("bundle", type=Path)
    args = parser.parse_args()
    try:
        if args.command == "write":
            write(dict(os.environ))
            print(f"Wrote {LOCAL.name}: endpoint, key and key id are set (values not shown).")
        elif args.command == "check":
            app = ROOT / "Apps" / args.app if args.app else None
            configured = is_configured(app)
            print("Telemetry configured." if configured else "No telemetry configuration: builds send nothing.")
            return 0 if configured else 1
        else:
            problems = verify(args.bundle)
            for problem in problems:
                print(f"{args.bundle.name}: {problem}", file=sys.stderr)
            if not problems:
                print(f"{args.bundle.name}: telemetry keys present (values not shown).")
            return 1 if problems else 0
    except ConfigError as error:
        print(f"telemetry_config: {error}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
