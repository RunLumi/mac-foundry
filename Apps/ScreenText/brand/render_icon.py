#!/usr/bin/env python3
"""Render ScreenText's original, editable App Store icon concepts with Pillow."""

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

INK = (28, 47, 60)
BLUE = (47, 82, 103)
PAPER = (241, 232, 212)
PAPER_SHADE = (222, 211, 188)
COPPER = (195, 112, 73)
WHITE = (251, 247, 237)


def box(rect: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(value * SCALE for value in rect)


def solid_background(color: tuple[int, int, int]) -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (*color, 255))


def soft_panel(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    radius: int,
    fill: tuple[int, int, int],
    shadow_offset: tuple[int, int] = (0, 10),
    blur: int = 14,
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted = (
        (rect[0] + shadow_offset[0]) * SCALE,
        (rect[1] + shadow_offset[1]) * SCALE,
        (rect[2] + shadow_offset[0]) * SCALE,
        (rect[3] + shadow_offset[1]) * SCALE,
    )
    ImageDraw.Draw(shadow).rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(5, 20, 28, 85),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(blur * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(
        box(rect),
        radius=radius * SCALE,
        fill=(*fill, 255),
    )


def crop_bracket(
    draw: ImageDraw.ImageDraw,
    x: int,
    y: int,
    horizontal: int,
    vertical: int,
    color: tuple[int, int, int],
    thickness: int = 13,
    arm: int = 52,
) -> None:
    """Draw an L-shaped crop mark from its outer corner."""
    x0, y0 = x * SCALE, y * SCALE
    t, a = thickness * SCALE, arm * SCALE
    if horizontal > 0:
        hrect = (x0, y0, x0 + a, y0 + t)
    else:
        hrect = (x0 - a, y0, x0, y0 + t)
    if vertical > 0:
        vrect = (x0, y0, x0 + t, y0 + a)
    else:
        vrect = (x0, y0 - a, x0 + t, y0)
    draw.rounded_rectangle(hrect, radius=t // 2, fill=(*color, 255))
    draw.rounded_rectangle(vrect, radius=t // 2, fill=(*color, 255))


def concept_paper_crop() -> Image.Image:
    image = solid_background(BLUE)
    soft_panel(image, (92, 79, 420, 433), 42, PAPER, blur=17)
    draw = ImageDraw.Draw(image)
    marks = ((145, 132, 1, 1), (367, 132, -1, 1), (145, 380, 1, -1), (367, 380, -1, -1))
    for x, y, h, v in marks:
        crop_bracket(draw, x, y, h, v, INK, thickness=14, arm=48)
    draw.rounded_rectangle(box((175, 246, 335, 278)), radius=15 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((309, 246, 335, 278)), radius=15 * SCALE, fill=(*COPPER, 255))
    return image


def concept_open_aperture() -> Image.Image:
    image = solid_background((232, 222, 200))
    draw = ImageDraw.Draw(image)
    draw.ellipse(box((82, 82, 430, 430)), fill=(*INK, 255))
    draw.ellipse(box((134, 134, 378, 378)), fill=(*BLUE, 255))
    draw.rounded_rectangle(box((174, 242, 339, 270)), radius=14 * SCALE, fill=(*WHITE, 255))
    draw.rounded_rectangle(box((317, 242, 339, 270)), radius=13 * SCALE, fill=(*COPPER, 255))
    return image


def concept_lifted_line() -> Image.Image:
    image = solid_background((156, 91, 69))
    soft_panel(image, (111, 91, 401, 421), 34, PAPER, shadow_offset=(0, 8), blur=13)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((148, 155, 364, 178)), radius=11 * SCALE, fill=(*PAPER_SHADE, 255))
    draw.rounded_rectangle(box((148, 211, 364, 234)), radius=11 * SCALE, fill=(*PAPER_SHADE, 255))
    draw.rounded_rectangle(box((160, 286, 352, 322)), radius=18 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((324, 286, 352, 322)), radius=15 * SCALE, fill=(*COPPER, 255))
    draw.line(
        (148 * SCALE, 355 * SCALE, 364 * SCALE, 355 * SCALE),
        fill=(*PAPER_SHADE, 255),
        width=7 * SCALE,
    )
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A - Paper crop", concept_paper_crop),
    ("B - Open aperture", concept_open_aperture),
    ("C - Lifted text line", concept_lifted_line),
)


def make_concept_board() -> None:
    width = CANVAS * len(CONCEPTS)
    board = Image.new("RGB", (width, CANVAS + 58), (240, 236, 226))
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
        preview = master.resize((pixels, pixels), Image.Resampling.LANCZOS)
        shown = preview
        if pixels > 128:
            shown = preview.resize((128, 128), Image.Resampling.LANCZOS)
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
    master = concept_paper_crop().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "screentext-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")
    make_size_review(master)


if __name__ == "__main__":
    main()
