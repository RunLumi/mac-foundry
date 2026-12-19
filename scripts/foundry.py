#!/usr/bin/env python3
"""Create and build independently versioned native Mac apps."""
import argparse
import re
import shutil
import subprocess
from pathlib import Path

import foundry_telemetry
import telemetry_config

ROOT = Path(__file__).resolve().parents[1]
APPS = ROOT / "Apps"
TEMPLATE = ROOT / "templates" / "App"

def valid_name(value):
    if not re.fullmatch(r"[A-Z][A-Za-z0-9]{1,63}", value):
        raise argparse.ArgumentTypeError("Use PascalCase letters/digits (2–64 chars)")
    return value

def bundle_id(value):
    if not re.fullmatch(r"[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+){2,}", value):
        raise argparse.ArgumentTypeError("Use a reverse-DNS bundle ID")
    return value

def run(args, cwd):
    subprocess.run(args, cwd=cwd, check=True)

def generate(name):
    path = APPS / name
    if not (path / "project.yml").is_file():
        raise SystemExit(f"Unknown app: {name}")
    if shutil.which("xcodegen") is None:
        raise SystemExit("Install XcodeGen: brew install xcodegen")
    run(["xcodegen", "generate"], path)
    return path

def new(name, bundle):
    dest = APPS / name
    if any(p.name.casefold() == name.casefold() for p in APPS.iterdir()):
        raise SystemExit(f"App exists: {name}")
    for spec in APPS.glob("*/project.yml"):
        if re.search(r"PRODUCT_BUNDLE_IDENTIFIER:\s*" + re.escape(bundle) + r"\s*$",
                     spec.read_text(), re.M | re.I):
            raise SystemExit("Bundle ID already used")
    # Stage before publishing, never overwrite an existing app.
    import tempfile
    with tempfile.TemporaryDirectory(dir=APPS, prefix=".scaffold-") as temp:
        stage = Path(temp) / name
        for source in sorted(TEMPLATE.rglob("*")):
            if source.is_file():
                target = stage / source.relative_to(TEMPLATE)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(source.read_text().replace("__NAME__", name).replace("__BUNDLE__", bundle))
        # Mandatory (AGENTS.md): TelemetryKit, the Settings switch, network.client and the privacy manifest.
        foundry_telemetry.apply(stage, name)
        stage.rename(dest)
    print(f"Created {dest.relative_to(ROOT)}. Replace sample workflow and product/design docs.")
    print("TelemetryKit is wired in, on by default with a Settings switch. Declare the app's events in "
          "Sources/Telemetry.swift and keep its privacy text in step (docs/TELEMETRY.md).")

def team_id(value):
    if not re.fullmatch(r"[A-Z0-9]{10}", value):
        raise argparse.ArgumentTypeError("Use the 10-character Apple Developer Team ID")
    return value

def archive(name, team, without_telemetry=False):
    """Signed, sandboxed Release archive for App Store Connect. Debug-only hooks are compiled out."""
    if not without_telemetry and not telemetry_config.is_configured(ROOT / "Apps" / name):
        raise SystemExit("No telemetry configuration: this Release build would send no usage statistics. "
                         "Run `python3 scripts/telemetry_config.py write` with TELEMETRY_ENDPOINT, TELEMETRY_KEY and "
                         "TELEMETRY_KID set, or pass --without-telemetry on purpose (docs/TELEMETRY.md).")
    path = generate(name)
    dest = ROOT / "build" / "archives" / f"{name}.xcarchive"
    run(["xcodebuild", "-project", f"{name}.xcodeproj", "-scheme", name, "-configuration", "Release",
         "-destination", "generic/platform=macOS", "-derivedDataPath", str(ROOT / "DerivedData" / f"{name}-Release"),
         "-archivePath", str(dest), "-allowProvisioningUpdates", f"DEVELOPMENT_TEAM={team}", "archive"], path)
    print(f"Archived {dest.relative_to(ROOT)}")
    return dest

def export(name, team):
    """Exports the archive as an App Store package, locally. Uploading is a separate, human step."""
    source = ROOT / "build" / "archives" / f"{name}.xcarchive"
    if not source.is_dir():
        raise SystemExit(f"Archive {name} first: scripts/foundry.py archive {name} --team {team}")
    import plistlib, tempfile
    out = ROOT / "build" / "export" / name
    with tempfile.NamedTemporaryFile(suffix=".plist") as options:
        options.write(plistlib.dumps({"method": "app-store-connect", "destination": "export",
                                      "teamID": team, "signingStyle": "automatic"}))
        options.flush()
        run(["xcodebuild", "-exportArchive", "-archivePath", str(source), "-exportPath", str(out),
             "-exportOptionsPlist", options.name, "-allowProvisioningUpdates"], ROOT)
    print(f"Exported {out.relative_to(ROOT)}")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subs = parser.add_subparsers(dest="command", required=True)
    subs.add_parser("list")
    subs.add_parser("test")
    create = subs.add_parser("new")
    create.add_argument("name", type=valid_name)
    create.add_argument("--bundle-id", required=True, type=bundle_id)
    for command in ("generate", "build"):
        p = subs.add_parser(command)
        p.add_argument("name", type=valid_name)
    for command in ("archive", "export"):
        p = subs.add_parser(command)
        p.add_argument("name", type=valid_name)
        p.add_argument("--team", required=True, type=team_id)
        if command == "archive":
            p.add_argument("--without-telemetry", action="store_true",
                           help="archive without telemetry configuration; the build sends nothing")
    args = parser.parse_args()
    if args.command == "list":
        print("\n".join(sorted(p.parent.name for p in APPS.glob("*/project.yml"))))
    elif args.command == "test":
        run(["swift", "test"], ROOT)
    elif args.command == "new":
        new(args.name, args.bundle_id)
    elif args.command == "generate":
        generate(args.name)
    elif args.command == "archive":
        archive(args.name, args.team, args.without_telemetry)
    elif args.command == "export":
        export(args.name, args.team)
    elif args.command == "build":
        path = generate(args.name)
        run(["xcodebuild", "-project", f"{args.name}.xcodeproj", "-scheme", args.name,
             "-configuration", "Debug", "-destination", "platform=macOS",
             "-derivedDataPath", str(ROOT / "DerivedData" / args.name),
             "CODE_SIGNING_ALLOWED=NO", "build"], path)

if __name__ == "__main__":
    main()
