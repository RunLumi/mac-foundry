#!/usr/bin/env python3
"""Render PrintPreflight's original, editable App Store icon concepts with Pillow."""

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
CANVAS = 512
SCALE = 3
SIZE = CANVAS * SCALE

GRAPHITE = (39, 54, 62)
GRAPHITE_LIGHT = (66, 83, 90)
PAPER = (232, 231, 222)
PAPER_SHADE = (210, 210, 201)
TEAL = (51, 119, 130)
MINT = (133, 174, 171)
WHITE = (247, 245, 235)


def box(rect: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(value * SCALE for value in rect)


def background(color: tuple[int, int, int]) -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (*color, 255))


def page(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    radius: int = 34,
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted = (rect[0] * SCALE, (rect[1] + 8) * SCALE, rect[2] * SCALE, (rect[3] + 8) * SCALE)
    ImageDraw.Draw(shadow).rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(2, 12, 17, 85),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(13 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(
        box(rect),
        radius=radius * SCALE,
        fill=(*PAPER, 255),
    )


def registration_cross(
    draw: ImageDraw.ImageDraw,
    center: tuple[int, int],
    size: int,
    color: tuple[int, int, int],
) -> None:
    x, y = center
    r = 10 * SCALE
    width = 5 * SCALE
    draw.line(((x - size) * SCALE, y * SCALE, (x + size) * SCALE, y * SCALE), fill=(*color, 255), width=width)
    draw.line((x * SCALE, (y - size) * SCALE, x * SCALE, (y + size) * SCALE), fill=(*color, 255), width=width)
    draw.ellipse((x * SCALE - r, y * SCALE - r, x * SCALE + r, y * SCALE + r), outline=(*color, 255), width=width)


def corner_ticks(
    draw: ImageDraw.ImageDraw,
    rect: tuple[int, int, int, int],
    arm: int,
    thickness: int,
    color: tuple[int, int, int],
) -> None:
    x1, y1, x2, y2 = rect
    t = thickness * SCALE
    a = arm * SCALE
    for x, y, hx, vy in (
        (x1, y1, 1, 1),
        (x2, y1, -1, 1),
        (x1, y2, 1, -1),
        (x2, y2, -1, -1),
    ):
        px, py = x * SCALE, y * SCALE
        draw.rounded_rectangle((px if hx > 0 else px - a, py - t // 2, px + a if hx > 0 else px, py + t // 2), radius=t // 2, fill=(*color, 255))
        draw.rounded_rectangle((px - t // 2, py if vy > 0 else py - a, px + t // 2, py + a if vy > 0 else py), radius=t // 2, fill=(*color, 255))


def concept_registration_page() -> Image.Image:
    image = background(GRAPHITE)
    page(image, (102, 88, 410, 424))
    draw = ImageDraw.Draw(image)
    registration_cross(draw, (143, 129), 24, TEAL)
    registration_cross(draw, (369, 129), 24, TEAL)
    registration_cross(draw, (143, 383), 24, TEAL)
    registration_cross(draw, (369, 383), 24, TEAL)
    corner_ticks(draw, (184, 166, 328, 346), 30, 7, GRAPHITE)
    draw.rounded_rectangle(box((220, 243, 292, 266)), radius=11 * SCALE, fill=(*MINT, 255))
    return image


def concept_ruler_sheet() -> Image.Image:
    image = background((63, 87, 92))
    page(image, (111, 83, 401, 430), 36)
    draw = ImageDraw.Draw(image)
    for y in range(153, 366, 32):
        draw.line((146 * SCALE, y * SCALE, 366 * SCALE, y * SCALE), fill=(*PAPER_SHADE, 255), width=5 * SCALE)
    draw.rounded_rectangle(box((145, 151, 167, 364)), radius=11 * SCALE, fill=(*TEAL, 255))
    draw.rounded_rectangle(box((205, 207, 359, 229)), radius=10 * SCALE, fill=(*GRAPHITE, 255))
    draw.rounded_rectangle(box((205, 270, 330, 292)), radius=10 * SCALE, fill=(*MINT, 255))
    return image


def concept_offset_crop() -> Image.Image:
    image = background((117, 87, 68))
    page(image, (105, 96, 407, 416), 34)
    draw = ImageDraw.Draw(image)
    corner_ticks(draw, (137, 129, 375, 381), 42, 10, TEAL)
    draw.rounded_rectangle(box((176, 201, 336, 225)), radius=12 * SCALE, fill=(*GRAPHITE, 255))
    draw.rounded_rectangle(box((176, 250, 300, 273)), radius=11 * SCALE, fill=(*GRAPHITE_LIGHT, 255))
    draw.rounded_rectangle(box((176, 328, 336, 347)), radius=9 * SCALE, fill=(*PAPER_SHADE, 255))
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A - Registration page", concept_registration_page),
    ("B - Measurement ruler", concept_ruler_sheet),
    ("C - Offset crop marks", concept_offset_crop),
)


def make_concept_board() -> None:
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), CANVAS + 58), (239, 236, 226))
    draw = ImageDraw.Draw(board)
    for index, (label, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
        draw.text((index * CANVAS + 20, CANVAS + 19), label, fill=(36, 52, 59))
    board.save(BRAND / "icon-concepts.png", optimize=True)


def make_size_review(master: Image.Image) -> None:
    sizes = (16, 32, 64, 128, 256, 512, 1024)
    cell_w, cell_h = 210, 210
    board = Image.new("RGB", (cell_w * len(sizes), cell_h), (239, 236, 227))
    draw = ImageDraw.Draw(board)
    for index, pixels in enumerate(sizes):
        shown = master.resize((pixels, pixels), Image.Resampling.LANCZOS)
        if pixels > 128:
            shown = shown.resize((128, 128), Image.Resampling.LANCZOS)
        x = index * cell_w + (cell_w - shown.width) // 2
        y = 22 + (128 - min(128, shown.height)) // 2
        board.paste(shown, (x, y))
        caption = f"{pixels}px"
        if pixels > 128:
            caption += " -> 128px view"
        draw.text((index * cell_w + 18, 170), caption, fill=(36, 52, 59))
    board.save(BRAND / "icon-size-review.png", optimize=True)


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    make_concept_board()
    master = concept_registration_page().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "printpreflight-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")
    make_size_review(master)


if __name__ == "__main__":
    main()
