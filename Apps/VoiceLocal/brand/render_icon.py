#!/usr/bin/env python3
"""Render VoiceLocal's original, editable App Store icon concepts with Pillow."""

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

FOREST = (32, 61, 55)
FOREST_LIGHT = (54, 91, 78)
PAPER = (240, 231, 210)
PAPER_SHADE = (220, 210, 186)
INK = (38, 52, 51)
MOSS = (132, 151, 93)
GOLD = (205, 164, 89)


def box(rect: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(value * SCALE for value in rect)


def background(color: tuple[int, int, int]) -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (*color, 255))


def sheet(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    fill: tuple[int, int, int],
    radius: int = 38,
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted = (rect[0] * SCALE, (rect[1] + 10) * SCALE, rect[2] * SCALE, (rect[3] + 10) * SCALE)
    ImageDraw.Draw(shadow).rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(4, 17, 15, 88),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(15 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(
        box(rect),
        radius=radius * SCALE,
        fill=(*fill, 255),
    )


def waveform(
    draw: ImageDraw.ImageDraw,
    bars: tuple[tuple[int, int], ...],
    center_y: int,
    color: tuple[int, int, int],
    width: int = 22,
) -> None:
    for x, height in bars:
        y1 = center_y - height // 2
        y2 = center_y + height // 2
        draw.rounded_rectangle(
            box((x - width // 2, y1, x + width // 2, y2)),
            radius=(width // 2) * SCALE,
            fill=(*color, 255),
        )


def concept_wave_to_lines() -> Image.Image:
    image = background(FOREST)
    sheet(image, (91, 77, 421, 435), PAPER)
    draw = ImageDraw.Draw(image)
    waveform(
        draw,
        ((165, 48), (205, 78), (245, 112), (285, 82), (325, 50)),
        190,
        FOREST,
        width=22,
    )
    draw.rounded_rectangle(box((145, 282, 363, 307)), radius=12 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((145, 333, 291, 357)), radius=12 * SCALE, fill=(*MOSS, 255))
    return image


def concept_listening_mark() -> Image.Image:
    image = background((73, 102, 83))
    sheet(image, (111, 104, 401, 417), PAPER)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((219, 153, 293, 238)), radius=34 * SCALE, fill=(*FOREST, 255))
    draw.arc(box((174, 133, 338, 255)), 210, 330, fill=(*GOLD, 255), width=11 * SCALE)
    draw.arc(box((145, 110, 367, 278)), 210, 330, fill=(*MOSS, 255), width=9 * SCALE)
    draw.rounded_rectangle(box((158, 301, 354, 325)), radius=12 * SCALE, fill=(*INK, 255))
    draw.rounded_rectangle(box((158, 348, 290, 371)), radius=11 * SCALE, fill=(*MOSS, 255))
    return image


def concept_transcription_ribbon() -> Image.Image:
    image = background((132, 95, 61))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((81, 176, 431, 337)), radius=40 * SCALE, fill=(*FOREST, 255))
    waveform(draw, ((127, 255, ), (159, 190), (191, 112), (223, 62)), 256, GOLD, width=17)
    draw.rounded_rectangle(box((257, 226, 373, 249)), radius=11 * SCALE, fill=(*PAPER, 255))
    draw.rounded_rectangle(box((257, 278, 344, 301)), radius=11 * SCALE, fill=(*MOSS, 255))
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A - Wave to lines", concept_wave_to_lines),
    ("B - Listening mark", concept_listening_mark),
    ("C - Transcription ribbon", concept_transcription_ribbon),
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


CONCEPTS_RENDER = concept_wave_to_lines


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    make_concept_board()
    master = CONCEPTS_RENDER().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "voicelocal-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")
    make_size_review(master)


if __name__ == "__main__":
    main()
