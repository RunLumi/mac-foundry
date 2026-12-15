#!/usr/bin/env python3
"""Validate discovery structure only; no network, sales or publishing authority."""
import argparse
import datetime as dt
import json
import math
import re
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = "strategy/discovery/portfolio.json"


def text(v):
    return isinstance(v, str) and bool(v.strip())


def valid_date(v):
    try:
        return dt.date.fromisoformat(v) <= dt.date.today()
    except (ValueError, TypeError):
        return False


def positive(v):
    return type(v) in (int, float) and math.isfinite(v) and v > 0


def https(v):
    try:
        parsed = urlparse(v)
        return parsed.scheme == "https" and bool(parsed.hostname) and parsed.hostname not in {"localhost", "example.com"}
    except (ValueError, TypeError, AttributeError):
        return False


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def listing_errors(listing):
    if not isinstance(listing, dict):
        return ["missing listing"]
    errors = []
    for key, limit in {"name": 30, "subtitle": 30, "description": 4000, "promotional_text": 170}.items():
        value = listing.get(key)
        if key != "promotional_text" and not text(value):
            errors.append("missing " + key)
        elif value is not None and (not isinstance(value, str) or len(value) > limit):
            errors.append(f"{key} exceeds {limit} characters")
    keywords = listing.get("keywords")
    if not text(keywords) or len(keywords.encode("utf-8")) > 100:
        errors.append("Apple keywords missing or exceed 100 UTF-8 bytes")
    else:
        terms = keywords.split(",")
        if any(t != t.strip() or len(t) < 3 for t in terms) or len(set(t.casefold() for t in terms)) != len(terms):
            errors.append("invalid or duplicate keyword terms")
    return errors


def validate(record, app, release=False):
    if not isinstance(record, dict):
        return ["missing or invalid DISCOVERY.json"]
    errors = []
    def need(ok, reason):
        if not ok:
            errors.append(reason)
    need(record.get("schema_version") == 1 and record.get("app") == app, "schema/app mismatch")
    need(record.get("stage") in {"draft", "reviewed"}, "invalid stage")
    intents = record.get("intents")
    if not isinstance(intents, list) or not intents:
        return errors + ["missing intents"]
    for row in intents:
        if not isinstance(row, dict):
            errors.append("invalid intent")
            continue
        label = "/".join(str(row.get(k, "")) for k in ("channel", "country", "locale"))
        need(row.get("channel") in {"mac_app_store", "web", "direct"} and bool(re.fullmatch(r"[A-Z]{2}", str(row.get("country", "")))) and text(row.get("locale")), label + " invalid channel/country/locale")
        e = row.get("evidence")
        if not isinstance(e, dict) or e.get("status") not in {"unknown", "outside_coverage", "observed", "measured"}:
            errors.append(label + " invalid evidence status")
            continue
        if e["status"] in {"unknown", "outside_coverage"}:
            need(e.get("value") is None, label + " unknown demand cannot have a numeric value")
        if not release:
            continue
        need(text(row.get("query")), label + " missing query")
        need(e["status"] in {"observed", "measured"}, label + " demand not observed")
        need(all(text(e.get(k)) for k in ("source", "method", "observation", "coverage", "competitors", "gap")) and valid_date(e.get("date")), label + " incomplete dated evidence")
        if e["status"] == "measured":
            need(positive(e.get("value")), label + " measured demand requires positive numeric value")
        if row.get("channel") == "mac_app_store":
            l = row.get("listing")
            need(isinstance(l, dict) and all(text(l.get(k)) for k in ("source", "reviewer", "evidence")) and valid_date(l.get("date")), label + " missing native listing review")
            errors.extend(label + " " + err for err in listing_errors(l))
    if release:
        need(record.get("stage") == "reviewed", "record not reviewed")
        need(all(text(record.get(k)) for k in ("buyer", "job", "alternative", "difference", "stop_test")), "missing buyer/job/alternative/difference/stop test")
        need(any(isinstance(i, dict) and i.get("channel") in {"mac_app_store", "direct"} for i in intents), "missing actual distribution channel (mac_app_store or direct)")
        claims = record.get("claims")
        need(isinstance(claims, list) and bool(claims) and all(isinstance(c, dict) and text(c.get("claim")) and text(c.get("test")) for c in claims), "missing claim-to-test evidence")
        o = record.get("offline")
        need(isinstance(o, dict) and all(text(o.get(k)) for k in ("core_task", "exceptions", "test")), "missing offline task, exceptions and test")
        w = record.get("web")
        need(isinstance(w, dict) and https(w.get("canonical_url")) and text(w.get("reviewer")) and valid_date(w.get("date")) and text(w.get("evidence")), "missing reviewed public canonical page")
        m = record.get("measurement")
        need(isinstance(m, dict) and all(text(m.get(k)) for k in ("metric", "source", "attribution_limits")) and positive(m.get("threshold")) and type(m.get("min_sample")) is int and m["min_sample"] > 0 and type(m.get("window_days")) is int and m["window_days"] > 0, "missing measurable decision gate")
    return errors


def check(root=ROOT, release=None):
    registry = read(root / REGISTRY)
    rows = registry["apps"]
    listed = [r["app"] for r in rows]
    dirs = sorted(p.name for p in (root / "Apps").iterdir() if p.is_dir() and (p / "project.yml").is_file())
    errors, missing, seen = [], [], {}
    if registry.get("schema_version") != 1 or sorted(listed) != dirs:
        errors.append("Registry coverage mismatch or duplicate app")
    if release and (release not in listed or release == "Reference"):
        errors.append("Unknown or internal release target")
    for app in dirs:
        path = root / "Apps" / app / "DISCOVERY.json"
        if not path.is_file():
            missing.append(app)
            if app == release:
                errors.append(app + ": missing DISCOVERY.json")
            continue
        try:
            rec = read(path)
            errors.extend(app + ": " + e for e in validate(rec, app, app == release))
            intents = rec.get("intents", []) if isinstance(rec, dict) else []
            if not isinstance(intents, list):
                continue
            for row in intents:
                if not isinstance(row, dict) or not text(row.get("query")):
                    continue
                key = tuple(" ".join(str(row.get(k, "")).casefold().split()) for k in ("channel", "country", "locale", "query"))
                if key in seen:
                    errors.append(f"Duplicate primary intent {key}: {seen[key]} / {app}")
                else:
                    seen[key] = app
        except (ValueError, TypeError, OSError) as exc:
            errors.append(f"{app}: invalid manifest: {exc}")
    return errors, missing


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--release", metavar="APP")
    args = parser.parse_args()
    errors, missing = check(release=args.release)
    print(f"Missing discovery manifests (unverified backlog): {len(missing)}")
    for app in missing:
        print("  " + app)
    for err in errors:
        print("ERROR: " + err)
    print("FAIL" if errors else "PASS (structure only, not release authorization)")
    return bool(errors)


if __name__ == "__main__":
    raise SystemExit(main())
