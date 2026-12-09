"""Shared, reproducible macOS AppIcon asset-catalog export helpers."""

from __future__ import annotations

import json
from pathlib import Path

from PIL import Image, ImageDraw

MAC_ICON_SIZES = (
    (16, 1),
    (16, 2),
    (32, 1),
    (32, 2),
    (128, 1),
    (128, 2),
    (256, 1),
    (256, 2),
    (512, 1),
    (512, 2),
)


def export_macos_icon_assets(
    master: Image.Image,
    app_name: str,
    asset_set: Path,
    size_review: Path,
) -> None:
    """Write all macOS AppIcon sizes and a labeled small/large review sheet."""
    master = master.convert("RGB").resize((1024, 1024), Image.Resampling.LANCZOS)
    asset_set.mkdir(parents=True, exist_ok=True)
    for stale in asset_set.glob(f"{app_name}-*.png"):
        stale.unlink()

    images = []
    for points, scale in MAC_ICON_SIZES:
        pixels = points * scale
        filename = f"{app_name}-{points}@{scale}x.png"
        master.resize((pixels, pixels), Image.Resampling.LANCZOS).save(
            asset_set / filename,
            optimize=True,
        )
        images.append({"filename": filename, "idiom": "mac", "scale": f"{scale}x", "size": f"{points}x{points}"})

    catalog = {"images": images, "info": {"author": "xcode", "version": 1}}
    (asset_set / "Contents.json").write_text(json.dumps(catalog, indent=2) + "\n")

    sizes = (16, 32, 64, 128, 512, 1024)
    board = Image.new("RGB", (1700, 260), (239, 237, 229))
    draw = ImageDraw.Draw(board)
    x = 28
    for pixels in sizes:
        icon = master.resize((pixels, pixels), Image.Resampling.LANCZOS)
        y = 32 + (128 - min(128, pixels)) // 2
        if pixels > 128:
            icon = icon.resize((128, 128), Image.Resampling.LANCZOS)
            y = 32
        board.paste(icon, (x, y))
        label = f"{pixels}px" if pixels <= 128 else f"{pixels}px → 128px preview"
        draw.text((x, 176), label, fill=(48, 57, 54))
        x += 275 if pixels >= 512 else 205
    size_review.parent.mkdir(parents=True, exist_ok=True)
    board.save(size_review, optimize=True)
