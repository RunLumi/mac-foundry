#!/usr/bin/env python3
"""Render PhotoTidy's original comparison-focused icon concepts."""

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

FRAME = (245, 239, 228, 255)
FRAME_BACK = (186, 199, 215, 255)
PHOTO_SKY = (161, 195, 205, 255)
PHOTO_SKY_BACK = (137, 167, 191, 255)
HILL = (82, 118, 108, 255)
HILL_DARK = (61, 86, 93, 255)
MATCH = (135, 226, 194, 255)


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
    image = gradient((81, 80, 115), (35, 40, 62))
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box((52, 25, 462, 465)), fill=(164, 171, 224, 24))
    image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(78 * SCALE)))
    return image


def shadowed_card(image: Image.Image, rect: tuple[int, int, int, int], radius: int, fill) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(shadow)
    shifted = (rect[0], rect[1] + 12 * SCALE, rect[2], rect[3] + 12 * SCALE)
    draw.rounded_rectangle(shifted, radius=radius * SCALE, fill=(10, 15, 29, 92))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(17 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(rect, radius=radius * SCALE, fill=fill)


def photo_card(
    image: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    frame_color,
    sky_color,
    foreground_hill,
    background_hill,
) -> tuple[int, int, int, int]:
    outer = box((x, y, x + w, y + h))
    shadowed_card(image, outer, 30, frame_color)
    inset = 18
    photo = box((x + inset, y + inset, x + w - inset, y + h - inset))
    photo_layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    photo_draw = ImageDraw.Draw(photo_layer)
    photo_draw.rounded_rectangle(photo, radius=18 * SCALE, fill=sky_color)
    px, py, pr, pb = (v / SCALE for v in photo)
    photo_draw.ellipse(box((int(px + (pr - px) * 0.64), int(py + (pb - py) * 0.16), int(px + (pr - px) * 0.79), int(py + (pb - py) * 0.31))), fill=(249, 225, 166, 255))
    photo_draw.polygon(
        [
            (int(px * SCALE), int((py + (pb - py) * 0.72) * SCALE)),
            (int((px + (pr - px) * 0.35) * SCALE), int((py + (pb - py) * 0.34) * SCALE)),
            (int((px + (pr - px) * 0.62) * SCALE), int((py + (pb - py) * 0.72) * SCALE)),
            (int(pr * SCALE), int((py + (pb - py) * 0.48) * SCALE)),
            (int(pr * SCALE), int(pb * SCALE)),
            (int(px * SCALE), int(pb * SCALE)),
        ],
        fill=background_hill,
    )
    photo_draw.polygon(
        [
            (int(px * SCALE), int((py + (pb - py) * 0.79) * SCALE)),
            (int((px + (pr - px) * 0.30) * SCALE), int((py + (pb - py) * 0.58) * SCALE)),
            (int((px + (pr - px) * 0.55) * SCALE), int((py + (pb - py) * 0.80) * SCALE)),
            (int((px + (pr - px) * 0.78) * SCALE), int((py + (pb - py) * 0.62) * SCALE)),
            (int(pr * SCALE), int((py + (pb - py) * 0.76) * SCALE)),
            (int(pr * SCALE), int(pb * SCALE)),
            (int(px * SCALE), int(pb * SCALE)),
        ],
        fill=foreground_hill,
    )
    mask = Image.new("L", (SIZE, SIZE), 0)
    ImageDraw.Draw(mask).rounded_rectangle(photo, radius=18 * SCALE, fill=255)
    photo_layer.putalpha(mask)
    image.alpha_composite(photo_layer)
    # Matching corner bracket marks the same local region in each candidate image.
    left = int((pr - 43) * SCALE)
    top = int((py + 10) * SCALE)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((left, top, left + 8 * SCALE, top + 34 * SCALE), radius=4 * SCALE, fill=MATCH)
    draw.rounded_rectangle((left - 26 * SCALE, top, left + 8 * SCALE, top + 8 * SCALE), radius=4 * SCALE, fill=MATCH)
    return outer


def concept_matching_frames() -> Image.Image:
    image = background()
    photo_card(image, 74, 93, 275, 326, FRAME_BACK, PHOTO_SKY_BACK, (74, 106, 117, 255), (91, 132, 123, 255))
    photo_card(image, 164, 139, 274, 326, FRAME, PHOTO_SKY, HILL, HILL_DARK)
    return image


def concept_side_by_side() -> Image.Image:
    image = background()
    photo_card(image, 60, 126, 188, 260, FRAME_BACK, PHOTO_SKY_BACK, (74, 106, 117, 255), (91, 132, 123, 255))
    photo_card(image, 264, 126, 188, 260, FRAME, PHOTO_SKY, HILL, HILL_DARK)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((239, 231, 273, 282)), radius=14 * SCALE, fill=MATCH)
    draw.ellipse(box((249, 241, 263, 255)), fill=(43, 69, 78, 255))
    return image


def concept_corner_stack() -> Image.Image:
    image = background()
    photo_card(image, 112, 75, 260, 300, FRAME_BACK, PHOTO_SKY_BACK, (74, 106, 117, 255), (91, 132, 123, 255))
    photo_card(image, 148, 138, 260, 300, FRAME, PHOTO_SKY, HILL, HILL_DARK)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((363, 317, 390, 373)), radius=12 * SCALE, fill=MATCH)
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A — Offset frames", concept_matching_frames),
    ("B — Side-by-side", concept_side_by_side),
    ("C — Shared corner", concept_corner_stack),
)


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), CANVAS), (228, 228, 236))
    for index, (_, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
    board.save(BRAND / "icon-concepts.png", optimize=True)
    master = concept_matching_frames().resize((1024, 1024), Image.Resampling.LANCZOS)
    master.convert("RGB").save(BRAND / "phototidy-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")


if __name__ == "__main__":
    main()
