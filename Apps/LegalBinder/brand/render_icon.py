#!/usr/bin/env python3
"""Render LegalBinder's original, editable App Store icon concepts with Pillow."""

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

INK = (44, 62, 83)
BLUE = (64, 91, 134)
PAPER = (240, 234, 220)
PAPER_SHADE = (219, 211, 194)
RULE = (169, 164, 152)
WHITE = (248, 245, 236)


def box(rect: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(value * SCALE for value in rect)


def background(color: tuple[int, int, int]) -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (*color, 255))


def paper_panel(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    fill: tuple[int, int, int],
    radius: int = 30,
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted = (rect[0] * SCALE, (rect[1] + 9) * SCALE, rect[2] * SCALE, (rect[3] + 9) * SCALE)
    ImageDraw.Draw(shadow).rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(7, 20, 32, 78),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(13 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(
        box(rect),
        radius=radius * SCALE,
        fill=(*fill, 255),
    )


def concept_indexed_stack() -> Image.Image:
    image = background(INK)
    paper_panel(image, (125, 105, 395, 404), PAPER_SHADE, 32)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((130, 95, 385, 398)), radius=31 * SCALE, fill=(*PAPER, 255))
    draw.rounded_rectangle(box((360, 158, 405, 230)), radius=12 * SCALE, fill=(*BLUE, 255))
    draw.rounded_rectangle(box((169, 151, 329, 166)), radius=7 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((169, 198, 328, 211)), radius=6 * SCALE, fill=(*RULE, 255))
    draw.rounded_rectangle(box((169, 241, 311, 254)), radius=6 * SCALE, fill=(*RULE, 255))
    draw.rounded_rectangle(box((169, 319, 329, 333)), radius=7 * SCALE, fill=(*PAPER_SHADE, 255))
    return image


def concept_single_tab() -> Image.Image:
    image = background((78, 91, 105))
    paper_panel(image, (115, 95, 397, 421), PAPER, 36)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((332, 136, 399, 207)), radius=19 * SCALE, fill=(*BLUE, 255))
    draw.rounded_rectangle(box((158, 173, 343, 191)), radius=8 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((158, 228, 351, 242)), radius=6 * SCALE, fill=(*RULE, 255))
    draw.rounded_rectangle(box((158, 272, 316, 286)), radius=6 * SCALE, fill=(*RULE, 255))
    draw.rounded_rectangle(box((158, 346, 351, 361)), radius=7 * SCALE, fill=(*PAPER_SHADE, 255))
    return image


def concept_corner_folio() -> Image.Image:
    image = background((112, 95, 72))
    paper_panel(image, (105, 89, 406, 424), PAPER, 37)
    draw = ImageDraw.Draw(image)
    draw.polygon(
        ((320 * SCALE, 89 * SCALE), (406 * SCALE, 174 * SCALE), (320 * SCALE, 174 * SCALE)),
        fill=(*PAPER_SHADE, 255),
    )
    draw.rounded_rectangle(box((142, 174, 217, 232)), radius=17 * SCALE, fill=(*BLUE, 255))
    draw.rounded_rectangle(box((241, 186, 354, 199)), radius=6 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((142, 280, 354, 295)), radius=7 * SCALE, fill=(*RULE, 255))
    draw.rounded_rectangle(box((142, 324, 318, 339)), radius=7 * SCALE, fill=(*RULE, 255))
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A - Indexed exhibit stack", concept_indexed_stack),
    ("B - Single folio tab", concept_single_tab),
    ("C - Corner folio", concept_corner_folio),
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
    master = concept_indexed_stack().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "legalbinder-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")
    make_size_review(master)


if __name__ == "__main__":
    main()
