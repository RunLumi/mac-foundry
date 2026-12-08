#!/usr/bin/env python3
"""Render Reclaim's original storage-measurement icon concepts."""

from __future__ import annotations

import math
from pathlib import Path
import sys
from typing import Callable

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
REPO = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "scripts"))
from mac_icon_assets import export_macos_icon_assets

BRAND = ROOT / "brand"
ASSET_SET = ROOT / "Resources" / "Assets.xcassets" / "AppIcon.appiconset"
SCALE = 3
CANVAS = 512
SIZE = CANVAS * SCALE

SLATE = (198, 210, 204, 255)
SAGE = (104, 141, 130, 255)
GREEN = (61, 96, 87, 255)
AMBER = (226, 173, 91, 255)


def box(values: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(v * SCALE for v in values)


def gradient(top: tuple[int, int, int], bottom: tuple[int, int, int]) -> Image.Image:
    image = Image.new("RGB", (CANVAS, CANVAS))
    draw = ImageDraw.Draw(image)
    for y in range(CANVAS):
        t = y / (CANVAS - 1)
        color = tuple(round(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
        draw.line((0, y, CANVAS, y), fill=color)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS).convert("RGBA")


def background() -> Image.Image:
    image = gradient((74, 99, 94), (31, 49, 54))
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box((58, 28, 454, 436)), fill=(170, 195, 153, 25))
    image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(72 * SCALE)))
    return image


def sector_points(cx: float, cy: float, radius: float, start: float, end: float, offset=(0.0, 0.0)):
    points = [(int((cx + offset[0]) * SCALE), int((cy + offset[1]) * SCALE))]
    for step in range(49):
        angle = start + (end - start) * step / 48
        x = cx + offset[0] + radius * math.cos(math.radians(angle))
        y = cy + offset[1] + radius * math.sin(math.radians(angle))
        points.append((int(x * SCALE), int(y * SCALE)))
    points.append((int((cx + offset[0]) * SCALE), int((cy + offset[1]) * SCALE)))
    return points


def disk_shadow(image: Image.Image) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse(box((105, 110, 407, 412)), fill=(7, 17, 20, 100))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(20 * SCALE)))


def concept_platter() -> Image.Image:
    image = background()
    disk_shadow(image)
    draw = ImageDraw.Draw(image)
    cx, cy, radius = 256, 252, 145
    slices = [
        (0, 88, AMBER, (0, 0)),
        (92, 178, SLATE, (0, 0)),
        (182, 268, SAGE, (0, 0)),
        (272, 358, GREEN, (0, 0)),
    ]
    for start, end, fill, offset in slices:
        draw.polygon(sector_points(cx, cy, radius, start, end, offset), fill=fill)
    draw.ellipse(box((cx - radius, cy - radius, cx + radius, cy + radius)), outline=(224, 228, 216, 235), width=5 * SCALE)
    draw.ellipse(box((213, 209, 299, 295)), fill=(37, 59, 62, 255), outline=(224, 228, 216, 225), width=4 * SCALE)
    draw.ellipse(box((243, 239, 269, 265)), fill=(121, 157, 142, 255))
    return image


def concept_storage_stack() -> Image.Image:
    image = background()
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(box((116, 131, 396, 381)), radius=36 * SCALE, fill=(7, 17, 20, 100))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(18 * SCALE)))
    draw = ImageDraw.Draw(image)
    for y, color, xoff in ((108, GREEN, 0), (94, SAGE, 9), (80, SLATE, 18)):
        draw.rounded_rectangle(box((123 + xoff, y, 389 + xoff, y + 72)), radius=24 * SCALE, fill=color)
        draw.line((151 * SCALE, (y + 48) * SCALE, (341 + xoff) * SCALE, (y + 48) * SCALE), fill=(39, 61, 63, 235), width=5 * SCALE)
    draw.rounded_rectangle(box((322, 168, 375, 236)), radius=20 * SCALE, fill=AMBER)
    return image


def concept_capacity_ring() -> Image.Image:
    image = background()
    disk_shadow(image)
    draw = ImageDraw.Draw(image)
    draw.ellipse(box((108, 108, 404, 404)), fill=(50, 83, 79, 255), outline=(225, 231, 218, 230), width=5 * SCALE)
    draw.arc(box((139, 139, 373, 373)), start=205, end=338, fill=AMBER, width=45 * SCALE)
    draw.arc(box((139, 139, 373, 373)), start=348, end=102, fill=SLATE, width=45 * SCALE)
    draw.arc(box((139, 139, 373, 373)), start=112, end=194, fill=SAGE, width=45 * SCALE)
    draw.ellipse(box((212, 212, 300, 300)), fill=(33, 52, 57, 255), outline=(225, 231, 218, 225), width=4 * SCALE)
    draw.ellipse(box((243, 243, 269, 269)), fill=(126, 158, 141, 255))
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A — Measured platter", concept_platter),
    ("B — Storage stack", concept_storage_stack),
    ("C — Capacity ring", concept_capacity_ring),
)


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), CANVAS), (230, 232, 222))
    for index, (_, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
    board.save(BRAND / "icon-concepts.png", optimize=True)
    master = concept_platter().resize((1024, 1024), Image.Resampling.LANCZOS)
    master.convert("RGB").save(BRAND / "reclaim-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")


if __name__ == "__main__":
    main()
