#!/usr/bin/env python3
"""Render StageCue's original, editable App Store icon concepts with Pillow."""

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

NIGHT = (31, 32, 43)
VIOLET = (96, 77, 139)
VIOLET_LIGHT = (143, 119, 191)
PAPER = (242, 234, 218)
AMBER = (213, 163, 80)
RUST = (159, 84, 60)


def box(rect: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(value * SCALE for value in rect)


def background(color: tuple[int, int, int]) -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (*color, 255))


def shadowed_shape(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    radius: int,
    fill: tuple[int, int, int],
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted = (rect[0] * SCALE, (rect[1] + 9) * SCALE, rect[2] * SCALE, (rect[3] + 9) * SCALE)
    ImageDraw.Draw(shadow).rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(0, 0, 0, 84),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(15 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(
        box(rect),
        radius=radius * SCALE,
        fill=(*fill, 255),
    )


def concept_aperture_arc() -> Image.Image:
    image = background(NIGHT)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((115, 86, 397, 426)), radius=136 * SCALE, fill=(*VIOLET, 255))
    draw.rounded_rectangle(box((156, 143, 356, 426)), radius=94 * SCALE, fill=(*NIGHT, 255))
    draw.arc(
        box((185, 184, 327, 326)),
        start=205,
        end=335,
        fill=(*AMBER, 255),
        width=14 * SCALE,
    )
    draw.ellipse(box((303, 218, 327, 242)), fill=(*PAPER, 255))
    draw.rounded_rectangle(box((228, 283, 284, 317)), radius=15 * SCALE, fill=(*VIOLET_LIGHT, 255))
    return image


def concept_confidence_monitor() -> Image.Image:
    image = background((70, 60, 95))
    shadowed_shape(image, (102, 129, 410, 382), 42, PAPER)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((136, 163, 376, 347)), radius=25 * SCALE, fill=(*NIGHT, 255))
    draw.arc(box((178, 182, 334, 320)), 205, 335, fill=(*AMBER, 255), width=12 * SCALE)
    draw.ellipse(box((305, 210, 327, 232)), fill=(*PAPER, 255))
    draw.rounded_rectangle(box((212, 275, 300, 303)), radius=13 * SCALE, fill=(*VIOLET_LIGHT, 255))
    return image


def concept_cue_spotlight() -> Image.Image:
    image = background((146, 79, 58))
    draw = ImageDraw.Draw(image)
    draw.polygon(
        (
            (180 * SCALE, 143 * SCALE),
            (332 * SCALE, 143 * SCALE),
            (384 * SCALE, 380 * SCALE),
            (128 * SCALE, 380 * SCALE),
        ),
        fill=(*PAPER, 255),
    )
    draw.rounded_rectangle(box((174, 118, 338, 169)), radius=25 * SCALE, fill=(*NIGHT, 255))
    draw.rounded_rectangle(box((213, 243, 299, 326)), radius=25 * SCALE, fill=(*VIOLET, 255))
    draw.arc(box((194, 178, 318, 282)), 205, 335, fill=(*AMBER, 255), width=12 * SCALE)
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A - Aperture and time arc", concept_aperture_arc),
    ("B - Confidence monitor", concept_confidence_monitor),
    ("C - Cue spotlight", concept_cue_spotlight),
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
    master = concept_aperture_arc().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "stagecue-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")
    make_size_review(master)


if __name__ == "__main__":
    main()
