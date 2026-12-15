#!/usr/bin/env python3
"""Provision only verified, redistributable model weights before XcodeGen."""
import hashlib
import json
import os
from pathlib import Path
import urllib.request

root = Path(__file__).resolve().parent
models = json.loads((root / "Resources" / "speech-models.json").read_text())
dest = root / "BundledModels"
dest.mkdir(exist_ok=True)
def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()
for model in models:
    if not model["bundled"]:
        continue
    target = dest / model["file"]
    if target.exists() and digest(target) == model["sha256"]:
        continue
    part = target.with_suffix(".part")
    try:
        count = 0
        with urllib.request.urlopen(model["url"], timeout=120) as response, part.open("wb") as output:
            while chunk := response.read(1024 * 1024):
                count += len(chunk)
                if count > model["mb"] * 1250000:
                    raise ValueError("Unexpected model size")
                output.write(chunk)
        if digest(part) != model["sha256"]:
            raise ValueError("Model checksum mismatch: " + model["id"])
        os.replace(part, target)
    finally:
        part.unlink(missing_ok=True)
