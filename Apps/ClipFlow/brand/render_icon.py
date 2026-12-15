#!/usr/bin/env python3
"""Render ClipFlow's original temporary clipboard-index icon concepts."""

from __future__ import annotations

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

PAPER = (245, 241, 229, 255)
PAPER_BACK = (181, 205, 198, 255)
INK = (46, 64, 72, 255)
LINE = (139, 157, 157, 255)
CLIP = (220, 162, 91, 255)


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
    image = gradient((73, 111, 111), (34, 58, 69))
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box((48, 27, 462, 444)), fill=(164, 205, 187, 22))
    image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(74 * SCALE)))
    return image


def slip(image: Image.Image, x: int, y: int, fill, line_color=LINE) -> None:
    rect = box((x, y, x + 236, y + 324))
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(shadow)
    shifted = (rect[0], rect[1] + 10 * SCALE, rect[2], rect[3] + 10 * SCALE)
    draw.rounded_rectangle(shifted, radius=24 * SCALE, fill=(8, 21, 26, 96))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(15 * SCALE)))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(rect, radius=24 * SCALE, fill=fill)
    for index, width in enumerate((148, 184, 130, 164)):
        yline = y + 94 + index * 43
        draw.rounded_rectangle(box((x + 36, yline, x + 36 + width, yline + 10)), radius=5 * SCALE, fill=line_color)


def binder_clip(draw: ImageDraw.ImageDraw, center_x: int, top: int) -> None:
    draw.polygon(
        [
            ((center_x - 39) * SCALE, top * SCALE),
            ((center_x + 39) * SCALE, top * SCALE),
            ((center_x + 28) * SCALE, (top + 48) * SCALE),
            ((center_x - 28) * SCALE, (top + 48) * SCALE),
        ],
        fill=CLIP,
    )
    draw.line(((center_x - 27) * SCALE, top * SCALE, (center_x - 18) * SCALE, (top - 35) * SCALE), fill=(205, 215, 208, 255), width=6 * SCALE)
    draw.line(((center_x + 27) * SCALE, top * SCALE, (center_x + 18) * SCALE, (top - 35) * SCALE), fill=(205, 215, 208, 255), width=6 * SCALE)
    draw.arc(box((center_x - 27, top - 58, center_x - 8, top - 23)), start=10, end=190, fill=(205, 215, 208, 255), width=6 * SCALE)
    draw.arc(box((center_x + 8, top - 58, center_x + 27, top - 23)), start=-10, end=170, fill=(205, 215, 208, 255), width=6 * SCALE)


def concept_clipped_slips() -> Image.Image:
    image = background()
    slip(image, 93, 90, PAPER_BACK, (111, 145, 142, 255))
    slip(image, 184, 139, PAPER)
    binder_clip(ImageDraw.Draw(image), 302, 150)
    return image


def concept_menu_index() -> Image.Image:
    image = background()
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((80, 114, 432, 398)), radius=34 * SCALE, fill=(41, 64, 73, 255), outline=(170, 201, 191, 255), width=5 * SCALE)
    slip(image, 137, 81, PAPER)
    binder_clip(ImageDraw.Draw(image), 255, 92)
    return image


def concept_copy_back() -> Image.Image:
    image = background()
    slip(image, 81, 111, PAPER_BACK, (111, 145, 142, 255))
    slip(image, 188, 111, PAPER)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((221, 354, 291, 424)), radius=18 * SCALE, fill=CLIP)
    draw.line((240 * SCALE, 389 * SCALE, 267 * SCALE, 389 * SCALE), fill=(74, 76, 64, 255), width=7 * SCALE)
    draw.polygon([(263 * SCALE, 376 * SCALE), (281 * SCALE, 389 * SCALE), (263 * SCALE, 402 * SCALE)], fill=(74, 76, 64, 255))
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A — Clipped slips", concept_clipped_slips),
    ("B — Menu index", concept_menu_index),
    ("C — Copy-back", concept_copy_back),
)


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), CANVAS), (229, 232, 224))
    for index, (_, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
    board.save(BRAND / "icon-concepts.png", optimize=True)
    master = concept_clipped_slips().resize((1024, 1024), Image.Resampling.LANCZOS)
    master.convert("RGB").save(BRAND / "clipflow-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")


if __name__ == "__main__":
    main()
