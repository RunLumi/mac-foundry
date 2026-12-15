#!/usr/bin/env python3
"""Render CutFast's original, editable App Store icon concepts with Pillow."""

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

INK = (31, 43, 49)
SLATE = (59, 76, 84)
FILM = (225, 223, 210)
FRAME = (76, 92, 97)
ORANGE = (221, 116, 67)
AMBER = (243, 173, 101)
LIGHT = (246, 242, 228)


def box(rect: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(value * SCALE for value in rect)


def background(color: tuple[int, int, int]) -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (*color, 255))


def panel(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    radius: int,
    fill: tuple[int, int, int],
    blur: int = 13,
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted = (rect[0] * SCALE, (rect[1] + 9) * SCALE, rect[2] * SCALE, (rect[3] + 9) * SCALE)
    ImageDraw.Draw(shadow).rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(0, 12, 18, 92),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(blur * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(
        box(rect),
        radius=radius * SCALE,
        fill=(*fill, 255),
    )


def filmstrip(
    draw: ImageDraw.ImageDraw,
    rect: tuple[int, int, int, int],
    body: tuple[int, int, int],
    window: tuple[int, int, int],
) -> None:
    x1, y1, x2, y2 = rect
    draw.rounded_rectangle(box(rect), radius=22 * SCALE, fill=(*body, 255))
    for x in (x1 + 22, x1 + 62, x2 - 62, x2 - 22):
        draw.rounded_rectangle(box((x - 7, y1 + 10, x + 7, y1 + 25)), radius=5 * SCALE, fill=(*INK, 255))
        draw.rounded_rectangle(box((x - 7, y2 - 25, x + 7, y2 - 10)), radius=5 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(
        box((x1 + 30, y1 + 37, x2 - 30, y2 - 37)),
        radius=15 * SCALE,
        fill=(*window, 255),
    )


def trim_brackets(
    draw: ImageDraw.ImageDraw,
    left: int,
    right: int,
    top: int,
    bottom: int,
    color: tuple[int, int, int],
) -> None:
    t, arm = 15 * SCALE, 48 * SCALE
    l, r, y1, y2 = left * SCALE, right * SCALE, top * SCALE, bottom * SCALE
    draw.rounded_rectangle((l, y1, l + t, y2), radius=t // 2, fill=(*color, 255))
    draw.rounded_rectangle((r - t, y1, r, y2), radius=t // 2, fill=(*color, 255))
    draw.rounded_rectangle((l, y1, l + arm, y1 + t), radius=t // 2, fill=(*color, 255))
    draw.rounded_rectangle((l, y2 - t, l + arm, y2), radius=t // 2, fill=(*color, 255))
    draw.rounded_rectangle((r - arm, y1, r, y1 + t), radius=t // 2, fill=(*color, 255))
    draw.rounded_rectangle((r - arm, y2 - t, r, y2), radius=t // 2, fill=(*color, 255))


def concept_bracketed_frame() -> Image.Image:
    image = background(INK)
    draw = ImageDraw.Draw(image)
    filmstrip(draw, (90, 193, 422, 319), FILM, FRAME)
    trim_brackets(draw, 144, 368, 158, 354, ORANGE)
    draw.rounded_rectangle(box((176, 244, 336, 268)), radius=12 * SCALE, fill=(*AMBER, 255))
    return image


def concept_selected_segment() -> Image.Image:
    image = background((44, 63, 72))
    draw = ImageDraw.Draw(image)
    filmstrip(draw, (77, 190, 435, 322), (190, 192, 181), (66, 83, 91))
    draw.rounded_rectangle(box((188, 227, 324, 285)), radius=12 * SCALE, fill=(*ORANGE, 255))
    draw.rounded_rectangle(box((209, 243, 303, 269)), radius=12 * SCALE, fill=(*INK, 255))
    return image


def concept_open_trim_gate() -> Image.Image:
    image = background((113, 74, 54))
    panel(image, (110, 125, 402, 389), 36, LIGHT, 12)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((154, 178, 358, 216)), radius=18 * SCALE, fill=(*FILM, 255))
    draw.rounded_rectangle(box((154, 258, 358, 296)), radius=18 * SCALE, fill=(*FILM, 255))
    draw.rounded_rectangle(box((194, 202, 318, 274)), radius=24 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((240, 216, 272, 259)), radius=13 * SCALE, fill=(*ORANGE, 255))
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A - Bracketed frame", concept_bracketed_frame),
    ("B - Selected segment", concept_selected_segment),
    ("C - Open trim gate", concept_open_trim_gate),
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
    master = concept_bracketed_frame().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "cutfast-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")
    make_size_review(master)


if __name__ == "__main__":
    main()
