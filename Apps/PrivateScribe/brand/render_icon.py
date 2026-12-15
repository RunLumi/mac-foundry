#!/usr/bin/env python3
"""Render PrivateScribe's original, editable App Store icon concepts with Pillow."""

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

STONE = (202, 210, 197)
PAPER = (239, 234, 219)
PAPER_SHADE = (218, 216, 198)
SAGE = (69, 101, 86)
SAGE_LIGHT = (135, 157, 125)
SLATE = (53, 66, 67)


def box(rect: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(value * SCALE for value in rect)


def background(color: tuple[int, int, int]) -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (*color, 255))


def note_sheet(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    radius: int = 34,
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted = (rect[0] * SCALE, (rect[1] + 8) * SCALE, rect[2] * SCALE, (rect[3] + 8) * SCALE)
    ImageDraw.Draw(shadow).rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(24, 38, 32, 62),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(13 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(
        box(rect),
        radius=radius * SCALE,
        fill=(*PAPER, 255),
    )


def continuous_trace(
    draw: ImageDraw.ImageDraw,
    points: tuple[tuple[int, int], ...],
    color: tuple[int, int, int],
    width: int = 13,
) -> None:
    scaled = [(x * SCALE, y * SCALE) for x, y in points]
    draw.line(scaled, fill=(*color, 255), width=width * SCALE, joint="curve")
    radius = width * SCALE // 2
    for x, y in (scaled[0], scaled[-1]):
        draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=(*color, 255))


def concept_trace_to_notes() -> Image.Image:
    image = background(STONE)
    note_sheet(image, (82, 92, 430, 420))
    draw = ImageDraw.Draw(image)
    continuous_trace(
        draw,
        ((120, 253), (145, 253), (158, 237), (173, 270), (188, 238), (203, 266), (221, 251), (239, 251)),
        SAGE,
        12,
    )
    draw.rounded_rectangle(box((243, 183, 257, 326)), radius=7 * SCALE, fill=(*SAGE_LIGHT, 255))
    draw.rounded_rectangle(box((278, 188, 374, 208)), radius=10 * SCALE, fill=(*SLATE, 255))
    draw.rounded_rectangle(box((278, 244, 354, 264)), radius=10 * SCALE, fill=(*SAGE, 255))
    draw.rounded_rectangle(box((278, 300, 368, 320)), radius=10 * SCALE, fill=(*PAPER_SHADE, 255))
    return image


def concept_passage_anchor() -> Image.Image:
    image = background((89, 112, 94))
    note_sheet(image, (102, 88, 410, 424))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((145, 155, 345, 176)), radius=10 * SCALE, fill=(*SLATE, 255))
    draw.rounded_rectangle(box((145, 211, 325, 231)), radius=10 * SCALE, fill=(*PAPER_SHADE, 255))
    draw.ellipse(box((168, 254, 204, 290)), fill=(*SAGE, 255))
    draw.line((204 * SCALE, 272 * SCALE, 250 * SCALE, 272 * SCALE), fill=(*SAGE, 255), width=10 * SCALE)
    draw.rounded_rectangle(box((248, 253, 356, 291)), radius=18 * SCALE, fill=(*SAGE_LIGHT, 255))
    draw.rounded_rectangle(box((145, 336, 345, 355)), radius=9 * SCALE, fill=(*PAPER_SHADE, 255))
    return image


def concept_review_sheet() -> Image.Image:
    image = background((129, 110, 83))
    note_sheet(image, (102, 88, 410, 424))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((144, 145, 367, 178)), radius=14 * SCALE, fill=(*SAGE, 255))
    draw.line((162 * SCALE, 161 * SCALE, 213 * SCALE, 161 * SCALE), fill=(*PAPER, 255), width=7 * SCALE)
    draw.rounded_rectangle(box((144, 216, 367, 236)), radius=10 * SCALE, fill=(*PAPER_SHADE, 255))
    draw.rounded_rectangle(box((144, 261, 330, 281)), radius=10 * SCALE, fill=(*PAPER_SHADE, 255))
    draw.rounded_rectangle(box((144, 326, 367, 348)), radius=11 * SCALE, fill=(*SLATE, 255))
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A - Trace to note marks", concept_trace_to_notes),
    ("B - Passage anchor", concept_passage_anchor),
    ("C - Reviewed sheet", concept_review_sheet),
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
    board = Image.new("RGB", (cell_w * len(sizes), cell_h), (239, 236, 226))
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
    master = concept_trace_to_notes().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "privatescribe-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")
    make_size_review(master)


if __name__ == "__main__":
    main()
