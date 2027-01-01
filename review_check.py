"""Static release evidence audit. Run from repository root."""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = "Apps"
APIS = {
    "apple": r"requestReview|RequestReviewAction|RequestReview|FoundryReview|request_review",
    "play": r"launchReviewFlow|requestReviewFlow|StoreReview.requestReview|ReviewManager",
    "microsoft": r"RequestRateAndReviewAppAsync",
}
SOURCE = {".ts", ".tsx", ".js", ".jsx", ".swift", ".m", ".mm", ".cs", ".kt",
          ".java", ".gd", ".cpp", ".dart", ".xaml", ".rs", ".vue", ".mjs", ".py"}


def evidence(product, data):
    if not isinstance(data, dict) or not data:
        raise ValueError("expected channel map")
    for channel, entry in data.items():
        if channel not in {*APIS, "child", "direct"} or not isinstance(entry, dict):
            raise ValueError(f"invalid channel {channel}")
        fields = {"wiring", "whatsNew", "feedback", "tests"}
        if channel in APIS:
            fields.update(("native", "writeReview"))
        elif not isinstance(entry.get("reason"), str) or not entry["reason"].strip():
            raise ValueError("missing exception reason")
        for key in sorted(fields):
            name = entry.get(key)
            if not isinstance(name, str) or Path(name).is_absolute():
                raise ValueError(f"{channel}: missing relative path for {key}")
            path = Path(name).resolve()
            if not path.is_relative_to(Path.cwd()) or path.suffix not in SOURCE or not path.is_file():
                raise ValueError(f"{key}: invalid source {name}")
            if key == "wiring" and not path.is_relative_to(product.resolve()):
                raise ValueError("wiring must belong to product")
            body = path.read_text(encoding="utf-8")
            if not body.strip():
                raise ValueError(f"empty {name}")
            if key == "wiring" and not re.search("review|rating|whats_?new", body, re.I):
                raise ValueError(f"no integration in {name}")
            if key == "native" and not re.search(APIS[channel], body):
                raise ValueError(f"missing {channel} API in {name}")
            if key == "tests" and (path == Path(str(entry.get("wiring", ""))).resolve()
                                   or not re.search("review|rating", body, re.I)
                                   or not re.search("assert|expect|test|#require", body, re.I)):
                raise ValueError(f"no review coverage in {name}")


def products(paths):
    for path in paths:
        parts = Path(path).parts
        if not parts or parts[0] != ROOT:
            continue
        depth = 3 if parts[:2] == ("apps", "ideas") else 2
        if len(parts) > depth:
            yield Path(*parts[:depth])


def audit(args):
    if args == ["--all"]:
        command = ["ls-files", "-z"]
    elif len(args) == 2 and args[0] == "--changed":
        command = ["diff", "--name-only", "-z", args[1] + "...HEAD"]
    elif len(args) == 1 and Path(args[0]).is_dir():
        command = None
    else:
        raise SystemExit("expected --all, --changed BASE or product directory")
    if command:
        paths = subprocess.check_output(["git", *command]).decode().split("\0")
        targets = sorted(p for p in set(products(paths)) if p.is_dir())
        if not targets and args == ["--all"]:
            raise SystemExit("empty portfolio")
    else:
        targets = [Path(args[0])]
    failed = 0
    for product in targets:
        try:
            evidence(product, json.loads((product / "review.json").read_text(encoding="utf-8")))
        except (ValueError, OSError) as error:
            print(f"{product}: {error}")
            failed += 1
    print(f"{len(targets)} products checked, {failed} missing or invalid review records")
    return int(bool(failed))


if __name__ == "__main__":
    sys.exit(audit(sys.argv[1:]))
