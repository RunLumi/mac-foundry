#!/usr/bin/env python3
"""Render QuietWeb's original browser-feed control icon concepts."""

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

FRAME = (239, 238, 226, 255)
CHROME = (196, 212, 204, 255)
PANEL = (219, 228, 218, 255)
MINT = (139, 217, 190, 255)
MUTED = (153, 171, 164, 255)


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
    image = gradient((78, 105, 104), (32, 52, 62))
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box((60, 22, 450, 448)), fill=(158, 203, 181, 22))
    image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(75 * SCALE)))
    return image


def shadowed_window(image: Image.Image, rect: tuple[int, int, int, int]) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(shadow)
    shifted = (rect[0], rect[1] + 13 * SCALE, rect[2], rect[3] + 13 * SCALE)
    draw.rounded_rectangle(shifted, radius=31 * SCALE, fill=(8, 18, 22, 100))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(17 * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(rect, radius=31 * SCALE, fill=FRAME)


def base_window() -> Image.Image:
    image = background()
    shadowed_window(image, box((80, 72, 432, 440)))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((80, 72, 432, 139)), radius=31 * SCALE, fill=CHROME)
    draw.rectangle(box((80, 108, 432, 139)), fill=CHROME)
    for x, color in ((111, (118, 144, 141, 255)), (137, (146, 166, 155, 255)), (163, (174, 190, 174, 255))):
        draw.ellipse(box((x, 94, x + 11, 105)), fill=color)
    draw.rounded_rectangle(box((202, 91, 393, 111)), radius=10 * SCALE, fill=(229, 235, 224, 255))
    draw.rounded_rectangle(box((218, 97, 295, 105)), radius=4 * SCALE, fill=MINT)
    return image


def concept_quiet_shelf() -> Image.Image:
    image = base_window()
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((102, 159, 287, 346)), radius=23 * SCALE, fill=PANEL)
    draw.rounded_rectangle(box((125, 183, 264, 275)), radius=17 * SCALE, fill=(170, 195, 187, 255))
    draw.rounded_rectangle(box((125, 292, 222, 303)), radius=5 * SCALE, fill=MUTED)
    draw.rounded_rectangle(box((125, 316, 245, 327)), radius=5 * SCALE, fill=MUTED)
    # A feed shelf remains intentionally empty while the main page and search remain visible.
    draw.rounded_rectangle(box((308, 161, 407, 346)), radius=18 * SCALE, fill=(231, 231, 219, 255))
    draw.rounded_rectangle(box((329, 180, 385, 190)), radius=5 * SCALE, fill=MUTED)
    draw.rounded_rectangle(box((329, 205, 385, 215)), radius=5 * SCALE, fill=(212, 218, 207, 255))
    draw.rounded_rectangle(box((329, 304, 385, 314)), radius=5 * SCALE, fill=MUTED)
    draw.line((318 * SCALE, 250 * SCALE, 396 * SCALE, 250 * SCALE), fill=(178, 192, 182, 210), width=4 * SCALE)
    return image


def concept_rule_packs() -> Image.Image:
    image = base_window()
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((107, 168, 405, 239)), radius=20 * SCALE, fill=PANEL)
    draw.rounded_rectangle(box((107, 261, 405, 332)), radius=20 * SCALE, fill=(224, 230, 219, 255))
    draw.rounded_rectangle(box((128, 196, 245, 207)), radius=5 * SCALE, fill=MUTED)
    draw.rounded_rectangle(box((128, 289, 245, 300)), radius=5 * SCALE, fill=MUTED)
    for y in (186, 279):
        draw.rounded_rectangle(box((341, y, 385, y + 25)), radius=12 * SCALE, fill=MINT)
        draw.ellipse(box((361, y + 4, 381, y + 21)), fill=(51, 84, 79, 255))
    return image


def concept_deemphasized_feed() -> Image.Image:
    image = base_window()
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((105, 163, 407, 353)), radius=24 * SCALE, fill=PANEL)
    draw.rounded_rectangle(box((128, 187, 382, 207)), radius=9 * SCALE, fill=MUTED)
    draw.rounded_rectangle(box((128, 225, 382, 245)), radius=9 * SCALE, fill=(214, 222, 211, 255))
    draw.rounded_rectangle(box((128, 301, 382, 321)), radius=9 * SCALE, fill=MUTED)
    draw.rounded_rectangle(box((128, 262, 325, 283)), radius=9 * SCALE, fill=(227, 232, 220, 255))
    draw.line((332 * SCALE, 258 * SCALE, 372 * SCALE, 288 * SCALE), fill=MINT, width=8 * SCALE)
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A — Quiet shelf", concept_quiet_shelf),
    ("B — Separate rule packs", concept_rule_packs),
    ("C — Deemphasized feed", concept_deemphasized_feed),
)


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), CANVAS), (229, 233, 225))
    for index, (_, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
    board.save(BRAND / "icon-concepts.png", optimize=True)
    master = concept_quiet_shelf().resize((1024, 1024), Image.Resampling.LANCZOS)
    master.convert("RGB").save(BRAND / "quietweb-icon-master.png", optimize=True)
    export_macos_icon_assets(master, ROOT.name, ASSET_SET, BRAND / "icon-size-review.png")


if __name__ == "__main__":
    main()
