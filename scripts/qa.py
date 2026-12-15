#!/usr/bin/env python3
"""Fail-closed release evidence checks and local test runners. No release authority."""
import argparse
import datetime as dt
import functools
import hashlib
import html
import http.server
import json
import math
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import threading
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"Duplicate JSON key: {key}")
        result[key] = value
    return result

def read_json(path):
    return json.loads(Path(path).read_text(encoding="utf-8"), object_pairs_hook=unique_object,
                      parse_constant=lambda s: (_ for _ in ()).throw(ValueError(f"Invalid number: {s}")))

def rubric():
    return read_json(ROOT / "qa/rubric.json")

def checks(spec, app):
    return {**spec["hard_gates"], **spec["quality_gates"], **spec["apps"][app]["cases"]}

def is_text(value):
    return isinstance(value, str) and bool(value.strip())

def valid_date(value):
    if not is_text(value):
        return False
    try:
        parsed = dt.datetime.fromisoformat(value.replace("Z", "+00:00"))
        return parsed.tzinfo is not None
    except ValueError:
        return False

def valid_hex(value, length):
    return isinstance(value, str) and re.fullmatch(r"[0-9a-f]{" + str(length) + r"}", value) is not None

def digest(path):
    with Path(path).open("rb") as f:
        hasher = hashlib.sha256()
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            hasher.update(chunk)
        return hasher.hexdigest()

def candidate(spec, app, commit, fingerprint, version, build):
    if app not in spec["apps"] or not spec["apps"][app]["commercial"]:
        raise ValueError("Unknown or noncommercial app")
    if not valid_hex(commit, 40) or not valid_hex(fingerprint, 64):
        raise ValueError("Use full lowercase commit SHA and SHA-256 artifact fingerprint")
    if not is_text(version) or not is_text(build):
        raise ValueError("Version and build required")
    return {
        "schema_version": spec["schema_version"], "app": app,
        "source_commit": commit, "artifact_sha256": fingerprint, "version": version, "build": build,
        "first_release": None, "synthetic_demo": False,
        "checks": {key: {"status": "unknown", "source_commit": commit, "artifact_sha256": fingerprint,
                          "reviewer": "", "tested_at": "", "environment": "", "expected": rule["acceptance"],
                          "observed": "", "evidence": [], "rationale": ""}
                   for key, rule in checks(spec, app).items()},
        "scores": {key: {"rating": None, "evidence": [], "rationale": "", "reviewer": "",
                         "source_commit": commit, "artifact_sha256": fingerprint}
                   for key in spec["weights"]},
        "defects": [],
        "review": {"decision": "pending", "reviewer": "", "reviewed_at": "", "evidence": [],
                   "source_commit": commit, "artifact_sha256": fingerprint}
    }

def refs(value):
    return isinstance(value, list) and len(value) > 0 and all(is_text(v) for v in value)

def same_identity(item, commit, fingerprint):
    return item.get("source_commit") == commit and item.get("artifact_sha256") == fingerprint

def evaluate(spec, record, commit, fingerprint):
    """Check structure and evidence declarations, not truth or signature of assertions."""
    errors = []
    rows = []
    result = {"ready": False, "score": None, "errors": errors, "rows": rows}
    if not isinstance(record, dict):
        errors.append("Evidence must be a JSON object")
        return result
    app = record.get("app")
    if not isinstance(app, str) or app not in spec["apps"] or not spec["apps"][app]["commercial"]:
        errors.append("Unknown or noncommercial app")
        return result
    if record.get("schema_version") != spec["schema_version"]:
        errors.append("Rubric schema version differs")
    if not valid_hex(commit, 40) or not valid_hex(fingerprint, 64) or not same_identity(record, commit, fingerprint):
        errors.append("Candidate identity mismatch")
    if not is_text(record.get("version")) or not is_text(record.get("build")):
        errors.append("Missing version or build")
    if record.get("synthetic_demo") is not False:
        errors.append("Synthetic/demo or unclassified evidence cannot authorize QA")
    if record.get("first_release") is not True and record.get("first_release") is not False:
        errors.append("First-release status must be explicitly established")
    required = checks(spec, app)
    records = record.get("checks")
    if not isinstance(records, dict):
        records = {}
        errors.append("Missing check records")
    if set(records) != set(required):
        errors.append("Checklist IDs differ from current rubric")
    for key, rule in required.items():
        item = records.get(key, {})
        if not isinstance(item, dict):
            item = {}
        status = item.get("status", "unknown")
        reason = ""
        if status not in ("pass", "na"):
            reason = "Failed, unknown or invalid status"
        elif not same_identity(item, commit, fingerprint):
            reason = "Stale check identity"
        elif not all(is_text(item.get(k)) for k in ("reviewer", "environment", "expected", "observed")) or not valid_date(item.get("tested_at")) or not refs(item.get("evidence")):
            reason = "Incomplete reviewer, timestamp, environment, expected/observed result or evidence"
        elif status == "na" and not (key == "G12" and rule.get("na_allowed") and record.get("first_release") is True and is_text(item.get("rationale"))):
            reason = "N/A not authorized or lacks first-release rationale"
        if reason:
            errors.append(f"{key}: {reason}")
        rows.append({"id": key, "title": rule.get("title", "Product acceptance"), "status": str(status),
                     "blocked": bool(reason), "detail": reason or "Recorded evidence; independently review"})
    defects = record.get("defects")
    if not isinstance(defects, list):
        errors.append("Defect ledger missing")
    else:
        ids = set()
        for item in defects:
            if not isinstance(item, dict) or not all(is_text(item.get(k)) for k in ("id", "description", "owner", "disposition")):
                errors.append("Malformed defect record")
                continue
            if item["id"] in ids:
                errors.append(f"Duplicate defect {item['id']}")
            ids.add(item["id"])
            if item.get("severity") not in ("critical", "high", "medium", "low") or item.get("state") not in ("open", "resolved", "accepted"):
                errors.append(f"Invalid defect classification: {item['id']}")
            elif item["severity"] in ("critical", "high") and item["state"] != "resolved":
                errors.append(f"Unresolved {item['severity']} defect: {item['id']}")
            if item.get("state") == "resolved" and (not refs(item.get("evidence")) or not same_identity(item, commit, fingerprint)):
                errors.append(f"Missing exact-candidate resolution evidence: {item['id']}")
    # Never publish a score before all prerequisite gates/cases/defect checks pass.
    if errors:
        return result
    scores = record.get("scores")
    if not isinstance(scores, dict) or set(scores) != set(spec["weights"]):
        errors.append("Missing or extra quality dimensions")
        return result
    total = 0.0
    ratings = []
    for key, weight in spec["weights"].items():
        item = scores[key]
        if not isinstance(item, dict):
            errors.append(f"{key}: invalid score record")
            continue
        rating = item.get("rating")
        if type(rating) not in (int, float) or not math.isfinite(rating) or not 0 <= rating <= 4 or rating * 2 != int(rating * 2):
            errors.append(f"{key}: rating must be 0–4 in half-point steps")
            continue
        if not same_identity(item, commit, fingerprint) or not refs(item.get("evidence")) or not is_text(item.get("rationale")) or not is_text(item.get("reviewer")):
            errors.append(f"{key}: missing exact-candidate rating evidence")
            continue
        ratings.append((key, rating))
        total += weight * rating / 4
    if errors:
        return result
    result["score"] = round(total, 3)
    for key, rating in ratings:
        if rating < spec["score_floor"]:
            errors.append(f"{key}: below dimension floor")
    if total < spec["apps"][app]["threshold"]:
        errors.append("Below portfolio quality target")
    review = record.get("review")
    if (not isinstance(review, dict) or review.get("decision") != "qa_verified"
        or not same_identity(review, commit, fingerprint) or not is_text(review.get("reviewer"))
        or not valid_date(review.get("reviewed_at")) or not refs(review.get("evidence"))):
        errors.append("Independent exact-candidate QA review missing")
    result["ready"] = not errors
    return result

def render(record, result):
    e = lambda s: html.escape(str(s), quote=True)
    app = record.get("app", "Unknown app") if isinstance(record, dict) else "Unknown app"
    score = "Score withheld" if result["score"] is None else f"Quality score: {result['score']:.2f}/100"
    status = "QA EVIDENCE COMPLETE — HUMAN RELEASE REVIEW REQUIRED" if result["ready"] else "QA BLOCKED"
    errors = "".join(f"<li>{e(x)}</li>" for x in result["errors"])
    rows = "".join(f'<tr data-blocked="{str(r["blocked"]).lower()}"><th scope="row">{e(r["id"])} {e(r["title"])}</th><td>{e(r["status"])}</td><td>{e(r["detail"])}</td></tr>' for r in result["rows"])
    demo = "<p><strong>Synthetic demo — not release evidence</strong></p>" if isinstance(record, dict) and record.get("synthetic_demo") else ""
    return f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Foundry QA report</title>
<style>body{{font:16px system-ui,sans-serif;max-width:1000px;margin:32px auto;padding:0 20px;color:#172332}}h1{{font-size:28px}}table{{width:100%;border-collapse:collapse}}th,td{{text-align:left;border-bottom:1px solid #aaa;padding:8px}}button{{font:inherit;padding:8px 12px}}button:focus-visible{{outline:3px solid #245C69}}[hidden]{{display:none!important}}</style></head>
<body><main><h1>Foundry QA report</h1><h2>{e(app)}</h2>{demo}<h3>{status}</h3><p>{score}</p>
<p>Checks evaluate recorded declarations, not the truth of evidence. No release is authorized by this report.</p>
<button id="filter" type="button" aria-pressed="false">Show blockers only</button>
<table><thead><tr><th>Check</th><th>Status</th><th>Review</th></tr></thead><tbody>{rows}</tbody></table>
<h3>Release blockers</h3><ul>{errors or "<li>No structural blockers; verify original evidence.</li>"}</ul></main>
<script>document.getElementById('filter').addEventListener('click',function(){{const active=this.getAttribute('aria-pressed')!=='true';this.setAttribute('aria-pressed',String(active));this.textContent=active?'Show all checks':'Show blockers only';document.querySelectorAll('tbody tr').forEach(r=>r.hidden=active&&r.dataset.blocked==='false');}});</script></body></html>"""

def fresh_output(path, content):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("x", encoding="utf-8") as f:
        f.write(content)

def output_dir(requested, prefix):
    if requested:
        directory = Path(requested).resolve()
        directory.mkdir(parents=True, exist_ok=False)
        return directory
    base = ROOT / "QAResults"
    base.mkdir(exist_ok=True)
    return Path(tempfile.mkdtemp(prefix=prefix + "-", dir=base))

def run_logged(command, directory, name, cwd=ROOT):
    print("+", " ".join(str(x) for x in command), flush=True)
    log = directory / name
    with log.open("x", encoding="utf-8") as stream:
        p = subprocess.Popen([str(x) for x in command], cwd=cwd, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, errors="replace")
        try:
            for line in p.stdout:
                stream.write(line)
                print(line, end="", flush=True)
            return p.wait()
        finally:
            if p.poll() is None:
                p.terminate()
                p.wait()

def native(spec, app, action, requested):
    if platform.system() != "Darwin":
        raise ValueError("Native UI tests require macOS and Xcode")
    for tool in ("xcodegen", "xcodebuild"):
        if not shutil.which(tool):
            raise ValueError(f"Missing {tool}; install the required toolchain")
    names = list(spec["apps"]) if app == "all" else [app]
    if any(n not in spec["apps"] for n in names):
        raise ValueError("Unknown native target")
    out = output_dir(requested, "native")
    print("Evidence directory:", out)
    failed = []
    for name in names:
        path = ROOT / "Apps" / name
        if not (path / "project.yml").is_file():
            failed.append(name)
            print(f"Missing target spec: {name}")
            continue
        dest = out / name
        dest.mkdir()
        project_name = name + "FoundryQA"
        project = path / (project_name + ".xcodeproj")
        if project.exists():
            raise ValueError(f"Refusing to replace existing project: {project}")
        smoke = spec["apps"][name]["smoke"]
        # Use a test-only overlay rather than modifying the production app's XcodeGen specification.
        with tempfile.TemporaryDirectory(prefix=".foundry-qa-", dir=path) as tmp:
            work = Path(tmp)
            relative = work.relative_to(path).as_posix()
            config = work / "QAConfig.swift"
            def string(s):
                # JSON quoting of these simple static ASCII English selectors is also valid Swift.
                return json.dumps(s, ensure_ascii=False)
            config.write_text("enum QAConfig {\n"
                + f"    static let appName = {string(name)}\n"
                + f"    static let control = {string(smoke['control'])}\n"
                + "    static let disabled: [String] = [" + ", ".join(map(string, smoke["disabled"])) + "]\n"
                + f"    static let picker = {str(smoke['picker']).lower()}\n"
                + "}\n", encoding="utf-8")
            test_target = name + "FoundryUITests"
            overlay = {
                "include": [{"path": "project.yml", "relativePaths": False}],
                "name": project_name,
                "targets": {test_target: {
                    "type": "bundle.ui-testing", "platform": "macOS",
                    "sources": [{"path": "../../qa/native/FoundryUITests.swift"}, {"path": relative + "/QAConfig.swift"}],
                    "dependencies": [{"target": name}],
                    "settings": {"base": {"TEST_TARGET_NAME": name, "GENERATE_INFOPLIST_FILE": "YES",
                                          "PRODUCT_BUNDLE_IDENTIFIER": "com.runlumi.qa." + name.lower(),
                                          "SWIFT_VERSION": "6.0"}}
                }},
                "schemes": {project_name: {
                    "build": {"targets": {name: "all", test_target: ["test"]}},
                    "test": {"config": "Debug", "targets": [test_target],
                             "language": "en", "region": "US", "captureScreenshotsAutomatically": True,
                             "deleteScreenshotsWhenEachTestSucceeds": False}
                }}
            }
            # Place overlay in the app root so paths in the base spec retain their meaning.
            with tempfile.NamedTemporaryFile(mode="w", suffix=".json", prefix=".foundry-qa-", dir=path, delete=False) as f:
                spec_path = Path(f.name)
                json.dump(overlay, f)
            try:
                code = run_logged(["xcodegen", "generate", "--spec", spec_path], dest, "generate.log", path)
                if code == 0:
                    cmd = ["xcodebuild", "-project", project, "-scheme", project_name, "-configuration", "Debug",
                           "-destination", "platform=macOS", "-derivedDataPath", dest / "DerivedData",
                           "-resultBundlePath", dest / "Tests.xcresult", "-parallel-testing-enabled", "NO",
                           "CODE_SIGN_IDENTITY=-", "CODE_SIGNING_ALLOWED=YES", action]
                    code = run_logged(cmd, dest, "xcodebuild.log", path)
                if code != 0:
                    failed.append(name)
            finally:
                spec_path.unlink(missing_ok=True)
                if project.exists():
                    shutil.rmtree(project)
    if failed:
        print("FAILED targets:", ", ".join(failed))
        return 1
    print("Completed", action, "for", len(names), "targets. Build-for-testing is not runtime validation.")
    return 0

def maestro_smoke(spec, requested):
    if not shutil.which("maestro"):
        raise ValueError("Install official Maestro CLI and Java first; see qa/README.md")
    out = output_dir(requested, "maestro")
    print("Evidence directory:", out)
    if run_logged(["maestro", "--version"], out, "version.log"):
        return 1
    commit, fingerprint = "0" * 40, "0" * 64
    demo = candidate(spec, "ArchiveFlow", commit, fingerprint, "synthetic", "0")
    demo["synthetic_demo"] = True
    demo["first_release"] = True
    demo["checks"]["G01"].update(status="pass", reviewer="Synthetic fixture only",
        tested_at="2026-12-06T00:00:00Z", environment="report smoke fixture",
        observed="synthetic pass", evidence=["not a real release artifact"])
    result = evaluate(spec, demo, commit, fingerprint)
    with tempfile.TemporaryDirectory(prefix="foundry-qa-report-") as tmp:
        Path(tmp, "index.html").write_text(render(demo, result), encoding="utf-8")
        handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=tmp)
        # Fixed loopback port matches the committed flow. If busy, fail rather than test an unrelated server.
        with http.server.ThreadingHTTPServer(("127.0.0.1", 8765), handler) as server:
            thread = threading.Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                return run_logged(["maestro", "test", "--headless", "--format", "junit",
                    "--output", out / "report.xml", "--test-output-dir", out / "artifacts",
                    ROOT / "qa/maestro/report-smoke.yaml"], out, "maestro.log")
            finally:
                server.shutdown()
                thread.join()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subs = parser.add_subparsers(dest="command", required=True)
    subs.add_parser("catalog")
    create = subs.add_parser("template")
    create.add_argument("app")
    create.add_argument("--version", required=True)
    create.add_argument("--build", required=True)
    create.add_argument("--out", required=True)
    for name in ("check", "report"):
        p = subs.add_parser(name)
        p.add_argument("evidence")
        if name == "report":
            p.add_argument("--out", required=True)
    for name in ("template", "check", "report"):
        p = {"template": create}.get(name)
        if p is None:
            # The parser registry contains exactly the subcommands created above.
            p = subs.choices[name]
        p.add_argument("--commit", required=True)
        p.add_argument("--artifact", required=True)
    p = subs.add_parser("native")
    p.add_argument("app")
    p.add_argument("--action", choices=["build-for-testing", "test"], default="test")
    p.add_argument("--out")
    p = subs.add_parser("maestro-smoke")
    p.add_argument("--out")
    args = parser.parse_args()
    try:
        spec = rubric()
        if args.command == "catalog":
            for app, entry in spec["apps"].items():
                print(app, "commercial" if entry["commercial"] else "smoke-only",
                      len(checks(spec, app)) if entry["commercial"] else 0)
            return 0
        if args.command == "native":
            return native(spec, args.app, args.action, args.out)
        if args.command == "maestro-smoke":
            return maestro_smoke(spec, args.out)
        fingerprint = digest(args.artifact)
        if args.command == "template":
            record = candidate(spec, args.app, args.commit, fingerprint, args.version, args.build)
            fresh_output(args.out, json.dumps(record, indent=2, ensure_ascii=False) + "\n")
            print("Created UNKNOWN evidence template; not a QA pass")
            return 0
        record = read_json(args.evidence)
        result = evaluate(spec, record, args.commit, fingerprint)
        # Existing QA engine remains separate; commercial CLI checks discovery as well.
        if isinstance(record, dict) and record.get("synthetic_demo") is False and record.get("app") in spec["apps"] and spec["apps"][record["app"]]["commercial"]:
            from discovery import check as check_discovery
            discovery_errors, _ = check_discovery(ROOT, release=record["app"])
            if discovery_errors:
                result["errors"].extend("Discovery: " + e for e in discovery_errors)
                result["ready"] = False
        if args.command == "report":
            fresh_output(args.out, render(record, result))
        print(json.dumps(result, indent=2, ensure_ascii=False))
        # A blocked report is intentionally useful, but cannot return a success exit code.
        return 0 if result["ready"] else 1
    except (ValueError, OSError, KeyError, TypeError) as error:
        print(f"QA ERROR: {error}", file=sys.stderr)
        return 2

if __name__ == "__main__":
    sys.exit(main())
