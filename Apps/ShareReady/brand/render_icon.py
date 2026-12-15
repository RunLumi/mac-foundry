#!/usr/bin/env python3
"""Render ShareReady's original byte-budget compression icon concepts."""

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

PAPER = (245, 239, 228, 255)
PAPER_SHADE = (213, 208, 196, 255)
CORAL = (238, 142, 109, 255)
CORAL_DARK = (185, 91, 78, 255)
INK = (48, 64, 79, 255)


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
    image = gradient((72, 96, 111), (35, 49, 68))
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box((58, 24, 458, 453)), fill=(154, 191, 201, 24))
    image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(76 * SCALE)))
    return image


def shadowed_card(image: Image.Image, rect: tuple[int, int, int, int], radius: int) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(shadow)
    shifted = (rect[0], rect[1] + 14 * SCALE, rect[2], rect[3] + 14 * SCALE)
    draw.rounded_rectangle(shifted, radius=radius * SCALE, fill=(7, 16, 23, 104))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(18 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(rect, radius=radius * SCALE, fill=PAPER)


def arrow(draw: ImageDraw.ImageDraw, direction: str, color=CORAL) -> None:
    if direction == "right":
        points = ((46, 224), (100, 224), (100, 200), (152, 256), (100, 312), (100, 288), (46, 288))
    else:
        points = ((466, 224), (412, 224), (412, 200), (360, 256), (412, 312), (412, 288), (466, 288))
    draw.polygon([(x * SCALE, y * SCALE) for x, y in points], fill=color)


def document(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, line_color=INK) -> None:
    fold = 48
    draw.polygon(
        [(x * SCALE, y * SCALE), ((x + w - fold) * SCALE, y * SCALE), ((x + w) * SCALE, (y + fold) * SCALE), ((x + w) * SCALE, (y + h) * SCALE), (x * SCALE, (y + h) * SCALE)],
        fill=PAPER,
    )
    draw.polygon(
        [((x + w - fold) * SCALE, y * SCALE), ((x + w - fold) * SCALE, (y + fold) * SCALE), ((x + w) * SCALE, (y + fold) * SCALE)],
        fill=PAPER_SHADE,
    )
    for yoff, width in ((114, w - 78), (157, w - 62), (200, w - 92)):
        draw.rounded_rectangle(box((x + 34, y + yoff, x + 34 + width, y + yoff + 11)), radius=5 * SCALE, fill=(172, 173, 166, 230))


def concept_inward_arrows() -> Image.Image:
    image = background()
    shadowed_card(image, box((165, 79, 347, 433)), 27)
    draw = ImageDraw.Draw(image)
    document(draw, 165, 79, 182, 354)
    arrow(draw, "right")
    arrow(draw, "left")
    draw.rounded_rectangle(box((166, 419, 346, 430)), radius=5 * SCALE, fill=PAPER_SHADE)
    return image


def concept_paper_compression() -> Image.Image:
    image = background()
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((172, 103, 340, 420)), radius=24 * SCALE, fill=(174, 190, 196, 255))
    draw.rounded_rectangle(box((157, 115, 325, 432)), radius=24 * SCALE, fill=(224, 219, 206, 255))
    shadowed_card(image, box((143, 127, 311, 444)), 23)
    draw = ImageDraw.Draw(image)
    document(draw, 143, 127, 168, 317)
    arrow(draw, "right", CORAL_DARK)
    arrow(draw, "left", CORAL_DARK)
    return image


def concept_budget_window() -> Image.Image:
    image = background()
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((92, 95, 420, 420)), radius=72 * SCALE, outline=(198, 218, 215, 255), width=13 * SCALE)
    shadowed_card(image, box((173, 138, 339, 394)), 22)
    draw = ImageDraw.Draw(image)
    document(draw, 173, 138, 166, 256)
    draw.arc(box((84, 88, 428, 432)), start=220, end=322, fill=CORAL, width=28 * SCALE)
    draw.rounded_rectangle(box((378, 104, 405, 131)), radius=10 * SCALE, fill=CORAL)
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A — Inward arrows", concept_inward_arrows),
    ("B — Compressed pages", concept_paper_compression),
    ("C — Budget window", concept_budget_window),
)


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), CANVAS), (231, 232, 226))
    for index, (_, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
    board.save(BRAND / "icon-concepts.png", optimize=True)
    master = concept_inward_arrows().resize((1024, 1024), Image.Resampling.LANCZOS)
    master.convert("RGB").save(BRAND / "shareready-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")


if __name__ == "__main__":
    main()
