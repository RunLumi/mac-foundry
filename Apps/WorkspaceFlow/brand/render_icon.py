#!/usr/bin/env python3
"""Render WorkspaceFlow's original window-arrangement AppIcon concepts."""

from __future__ import annotations

from pathlib import Path
import sys
from typing import Callable

from PIL import Image, ImageDraw, ImageFilter, ImageFont

APP_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO_ROOT / "scripts"))
from mac_icon_assets import export_macos_icon_assets

BRAND = APP_ROOT / "brand"
ASSET_SET = APP_ROOT / "Resources" / "Assets.xcassets" / "AppIcon.appiconset"
SCALE = 3
CANVAS = 512
SIZE = CANVAS * SCALE

BG_TOP = (79, 114, 119, 255)
BG_BOTTOM = (29, 48, 62, 255)
BG_GLOW = (161, 190, 167, 22)
PAPER = (244, 240, 224, 255)
PAPER_COOL = (214, 226, 218, 255)
PAPER_MUTED = (188, 207, 201, 255)
HEADER = (51, 78, 88, 255)
HEADER_LIGHT = (71, 101, 105, 255)
LINE = (161, 178, 169, 255)
ACCENT = (218, 151, 76, 255)


def box(values: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(round(value * SCALE) for value in values)


def background() -> Image.Image:
    image = Image.new("RGB", (CANVAS, CANVAS))
    draw = ImageDraw.Draw(image)
    for y in range(CANVAS):
        t = y / (CANVAS - 1)
        color = tuple(round(BG_TOP[i] * (1 - t) + BG_BOTTOM[i] * t) for i in range(3))
        draw.line((0, y, CANVAS, y), fill=color)
    image = image.resize((SIZE, SIZE), Image.Resampling.LANCZOS).convert("RGBA")
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box((84, 42, 446, 404)), fill=BG_GLOW)
    image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(62 * SCALE)))
    return image


def window_panel(
    image: Image.Image,
    x: int,
    y: int,
    width: int,
    height: int,
    *,
    paper=PAPER,
    header=HEADER,
    density: int = 2,
    marker: bool = False,
) -> None:
    rect = box((x, y, x + width, y + height))
    radius = 19 * SCALE

    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    shadow_rect = (rect[0], rect[1] + 8 * SCALE, rect[2], rect[3] + 8 * SCALE)
    sd.rounded_rectangle(shadow_rect, radius=radius, fill=(7, 19, 25, 92))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(11 * SCALE)))

    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(rect, radius=radius, fill=paper, outline=(223, 226, 211, 255), width=2 * SCALE)
    header_height = min(43, max(34, height // 5))
    header_rect = box((x, y, x + width, y + header_height + 16))
    draw.rounded_rectangle(header_rect, radius=radius, fill=header)
    draw.rectangle(box((x, y + header_height, x + width, y + header_height + 18)), fill=header)

    # Neutral controls establish a window silhouette. A separate warm edge tab
    # denotes a saved arrangement without implying that restore always succeeds.
    dot_size = max(5, min(10, width // 22))
    dot_y = y + max(13, header_height // 2 - dot_size // 2)
    dot_gap = dot_size + max(5, dot_size // 2)
    for index in range(3):
        left = x + 15 + index * dot_gap
        draw.ellipse(box((left, dot_y, left + dot_size, dot_y + dot_size)), fill=(127, 151, 148, 255))
    if marker:
        tab_left = x + width - 30
        tab_top = y + header_height // 2 - 10
        draw.rounded_rectangle(
            box((tab_left, tab_top, tab_left + 17, tab_top + 20)),
            radius=5 * SCALE,
            fill=ACCENT,
        )

    body_top = y + header_height + 26
    body_bottom = y + height - 18
    if body_bottom <= body_top:
        return
    if width >= 220 and height >= 205:
        sidebar = max(22, width // 7)
        draw.rounded_rectangle(
            box((x + 16, body_top + 3, x + 16 + sidebar, body_bottom - 3)),
            radius=7 * SCALE,
            fill=(224, 228, 215, 255),
        )
        text_left = x + sidebar + 30
        text_width = x + width - 17 - text_left
        count = max(2, min(4, density + 1))
        for row in range(count):
            row_y = body_top + 12 + row * max(24, (body_bottom - body_top - 22) // count)
            bar_width = max(18, text_width * (0.92 if row % 2 == 0 else 0.66))
            draw.rounded_rectangle(
                box((text_left, row_y, text_left + bar_width, row_y + 8)),
                radius=4 * SCALE,
                fill=LINE if row else (120, 147, 142, 255),
            )
    else:
        left = x + 15
        content_width = width - 30
        count = max(1, min(3, density))
        for row in range(count):
            row_y = body_top + 8 + row * 25
            bar_width = max(18, content_width * (0.88 if row % 2 == 0 else 0.61))
            draw.rounded_rectangle(
                box((left, row_y, left + bar_width, row_y + 7)),
                radius=4 * SCALE,
                fill=LINE if row else (120, 147, 142, 255),
            )


def concept_arranged_windows() -> Image.Image:
    """Three differently sized windows share a clear, measured arrangement."""
    image = background()
    window_panel(image, 311, 104, 174, 170, paper=PAPER_COOL, header=HEADER_LIGHT, density=1)
    window_panel(image, 321, 296, 164, 188, paper=PAPER_MUTED, header=HEADER_LIGHT, density=1)
    window_panel(image, 54, 157, 281, 270, paper=PAPER, header=HEADER, density=3, marker=True)
    return image


def concept_window_cascade() -> Image.Image:
    """Three offset window frames suggest a saved multi-window session."""
    image = background()
    window_panel(image, 107, 97, 281, 270, paper=PAPER_MUTED, header=HEADER_LIGHT, density=2)
    window_panel(image, 165, 145, 281, 270, paper=PAPER_COOL, header=HEADER_LIGHT, density=2)
    window_panel(image, 224, 194, 245, 245, paper=PAPER, header=HEADER, density=2, marker=True)
    return image


def concept_display_map() -> Image.Image:
    """A broad display plane groups three windows around a quiet anchor."""
    image = background()
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((51, 89, 461, 444)), radius=30 * SCALE, outline=(143, 176, 169, 255), width=5 * SCALE)
    draw.rounded_rectangle(box((69, 108, 443, 425)), radius=19 * SCALE, fill=(34, 58, 70, 255))
    window_panel(image, 89, 130, 162, 131, paper=PAPER_COOL, header=HEADER_LIGHT, density=1)
    window_panel(image, 275, 130, 148, 131, paper=PAPER_MUTED, header=HEADER_LIGHT, density=1)
    window_panel(image, 134, 280, 243, 123, paper=PAPER, header=HEADER, density=1, marker=True)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((247, 421, 265, 444)), radius=6 * SCALE, fill=ACCENT)
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A. Arranged windows", concept_arranged_windows),
    ("B. Window cascade", concept_window_cascade),
    ("C. Display map", concept_display_map),
)


def concept_board() -> Image.Image:
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), 560), (235, 234, 224))
    draw = ImageDraw.Draw(board)
    font = ImageFont.load_default(size=20)
    for index, (label, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
        draw.text((index * CANVAS + 22, 522), label, fill=(42, 58, 66), font=font)
    return board


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    concept_board().save(BRAND / "icon-concepts.png", optimize=True)
    master = concept_arranged_windows().resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    master.save(BRAND / "workspaceflow-icon-master.png", optimize=True)
    export_macos_icon_assets(master, APP_ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")


if __name__ == "__main__":
    main()
