#!/usr/bin/env python3
"""Writes the synthetic Issue Sheet demo: two issue folders of tiny one-page PDFs and a register
holding the first issue. Every name and drawing is invented. Run from anywhere; output is
deterministic so fingerprints in the register match the PDFs."""

import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent


def pdf(text: str) -> bytes:
    stream = f"BT /F1 18 Tf 72 720 Td ({text}) Tj ET".encode()
    objects = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 842 595] /Contents 4 0 R "
        b"/Resources << /Font << /F1 5 0 R >> >> >>",
        b"<< /Length " + str(len(stream)).encode() + b" >>\nstream\n" + stream + b"\nendstream",
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
    ]
    out = bytearray(b"%PDF-1.4\n")
    offsets = []
    for number, body in enumerate(objects, start=1):
        offsets.append(len(out))
        out += f"{number} 0 obj\n".encode() + body + b"\nendobj\n"
    xref = len(out)
    out += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n".encode()
    for offset in offsets:
        out += f"{offset:010d} 00000 n \n".encode()
    out += f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode()
    return bytes(out)


def write(folder: Path, name: str, text: str) -> dict:
    folder.mkdir(parents=True, exist_ok=True)
    data = pdf(text)
    (folder / name).write_bytes(data)
    return {"filename": name, "fingerprint": hashlib.sha256(data).hexdigest(), "byteCount": len(data)}


first = HERE / "Issue-01 For Comment"
second = HERE / "Issue-02 For Planning"
issue1 = [
    ("A-101", "A", "Ground Floor Plan", "A-101 rev A Ground Floor Plan (synthetic)"),
    ("A-102", "A", "First Floor Plan", "A-102 rev A First Floor Plan (synthetic)"),
    ("A-103", "A", "Roof Plan", "A-103 rev A Roof Plan (synthetic)"),
    ("A-201", "A", "Elevations", "A-201 rev A Elevations (synthetic)"),
]
entries = []
for number, rev, title, text in issue1:
    meta = write(first, f"{number}_{rev}_{title}.pdf", text)
    entries.append({"number": number, "revision": rev, **meta})

write(second, "A-101_B_Ground Floor Plan.pdf", "A-101 rev B Ground Floor Plan (synthetic)")
write(second, "A-102_A_First Floor Plan.pdf", "A-102 rev A First Floor Plan (synthetic)")
write(second, "A-103_A_Roof Plan.pdf", "A-103 rev A Roof Plan, rooflights moved (synthetic)")
write(second, "A-301_A_Sections.pdf", "A-301 rev A Sections (synthetic)")
write(second, "A-302 Stair Details.pdf", "A-302 Stair Details (synthetic)")
write(second, "Site photo.pdf", "Site photo (synthetic)")

register = {
    "formatVersion": 1,
    "project": "Harbour House",
    "sheets": [{"number": n, "title": t} for n, _, t, _ in issue1],
    "issues": [{
        "id": "6F2C4A5E-0B1D-4C3E-9A8F-1D2E3F4A5B6C",
        "date": "2026-11-18T10:00:00Z",
        "purpose": "For Comment",
        "recipients": "Client",
        "entries": entries,
    }],
}
(HERE / "Harbour House.issuesheet").write_text(json.dumps(register, indent=2, sort_keys=True) + "\n")
print("wrote fixtures in", HERE)
