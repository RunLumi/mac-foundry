#!/usr/bin/env python3
"""Reproducibly render ArchiveFlow's original icon concepts with Pillow."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Callable

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / "brand"
ASSET_SET = ROOT / "Resources" / "Assets.xcassets" / "AppIcon.appiconset"
SCALE = 3
CANVAS = 512
SIZE = CANVAS * SCALE

INK = (32, 45, 48)
PAPER = (245, 240, 228)
PAPER_SHADE = (214, 210, 196)
ZIP_GOLD = (214, 168, 89)
ZIP_DARK = (91, 104, 99)


def rgb_gradient(top: tuple[int, int, int], bottom: tuple[int, int, int]) -> Image.Image:
    image = Image.new("RGB", (CANVAS, CANVAS))
    draw = ImageDraw.Draw(image)
    for y in range(CANVAS):
        t = y / (CANVAS - 1)
        color = tuple(round(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
        draw.line((0, y, CANVAS, y), fill=color)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS).convert("RGBA")


def box(values: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(v * SCALE for v in values)


def shadowed_round_rect(
    image: Image.Image,
    rect: tuple[int, int, int, int],
    radius: int,
    fill: tuple[int, int, int, int],
    shadow_offset: tuple[int, int] = (0, 13),
    shadow_blur: int = 18,
) -> None:
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shifted = (
        rect[0] + shadow_offset[0] * SCALE,
        rect[1] + shadow_offset[1] * SCALE,
        rect[2] + shadow_offset[0] * SCALE,
        rect[3] + shadow_offset[1] * SCALE,
    )
    shadow_draw.rounded_rectangle(
        shifted,
        radius=radius * SCALE,
        fill=(8, 20, 22, 96),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(shadow_blur * SCALE)))
    ImageDraw.Draw(image).rounded_rectangle(rect, radius=radius * SCALE, fill=fill)


def add_background() -> Image.Image:
    image = rgb_gradient((64, 91, 87), (27, 48, 50))
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(glow)
    draw.ellipse(box((72, 38, 440, 420)), fill=(168, 193, 155, 28))
    image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(74 * SCALE)))
    return image


def zipper(draw: ImageDraw.ImageDraw, x: int, top: int, bottom: int, slider_y: int) -> None:
    draw.rounded_rectangle(box((x - 8, top, x - 3, bottom)), radius=3 * SCALE, fill=ZIP_DARK)
    draw.rounded_rectangle(box((x + 3, top, x + 8, bottom)), radius=3 * SCALE, fill=ZIP_DARK)
    for y in range(top + 12, bottom - 4, 18):
        side = -1 if (y // 18) % 2 else 1
        left = x - 3 if side < 0 else x + 3
        draw.rounded_rectangle(box((left, y, left + 8, y + 4)), radius=2 * SCALE, fill=PAPER_SHADE)
    draw.rounded_rectangle(box((x - 17, slider_y - 13, x + 17, slider_y + 14)), radius=8 * SCALE, fill=ZIP_GOLD)
    draw.rounded_rectangle(box((x - 3, slider_y - 6, x + 3, slider_y + 8)), radius=2 * SCALE, fill=(118, 83, 43))


def concept_zip_pouch() -> Image.Image:
    image = add_background()
    body = box((111, 72, 401, 438))
    shadowed_round_rect(image, body, 38, (*PAPER, 255), (0, 13), 19)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((131, 93, 381, 175)), radius=23 * SCALE, fill=(231, 225, 211, 255))
    draw.line((148 * SCALE, 167 * SCALE, 365 * SCALE, 167 * SCALE), fill=(199, 194, 181, 255), width=3 * SCALE)
    zipper(draw, 256, 182, 381, 227)
    draw.line((149 * SCALE, 405 * SCALE, 363 * SCALE, 405 * SCALE), fill=(198, 194, 181, 220), width=3 * SCALE)
    draw.rounded_rectangle(box((164, 119, 213, 127)), radius=4 * SCALE, fill=(177, 174, 160, 230))
    return image


def concept_bundle_clasp() -> Image.Image:
    image = add_background()
    draw = ImageDraw.Draw(image)
    shadowed_round_rect(image, box((118, 133, 386, 406)), 30, (*PAPER, 255), (0, 11), 16)
    draw = ImageDraw.Draw(image)
    for y, xoff in ((106, 0), (88, 11)):
        draw.rounded_rectangle(box((142 + xoff, y, 368 + xoff, y + 38)), radius=12 * SCALE, fill=(232, 227, 215, 255))
        draw.line((158 * SCALE, (y + 22) * SCALE, (346 + xoff) * SCALE, (y + 22) * SCALE), fill=(190, 190, 176, 235), width=3 * SCALE)
    draw.rounded_rectangle(box((234, 168, 278, 375)), radius=17 * SCALE, fill=(70, 91, 86, 255))
    draw.rounded_rectangle(box((241, 193, 271, 232)), radius=11 * SCALE, fill=ZIP_GOLD)
    draw.rounded_rectangle(box((243, 203, 269, 212)), radius=4 * SCALE, fill=(123, 87, 46, 255))
    draw.line((156 * SCALE, 365 * SCALE, 351 * SCALE, 365 * SCALE), fill=(196, 192, 180, 255), width=4 * SCALE)
    return image


def concept_archive_case() -> Image.Image:
    image = add_background()
    body = box((101, 120, 411, 390))
    shadowed_round_rect(image, body, 50, (*PAPER, 255), (0, 13), 18)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(box((122, 141, 390, 188)), radius=22 * SCALE, fill=(229, 223, 209, 255))
    draw.rounded_rectangle(box((133, 200, 379, 339)), radius=29 * SCALE, fill=(237, 232, 220, 255))
    draw.rounded_rectangle(box((231, 177, 281, 334)), radius=22 * SCALE, fill=(65, 86, 82, 255))
    draw.rounded_rectangle(box((239, 208, 273, 236)), radius=10 * SCALE, fill=ZIP_GOLD)
    draw.rounded_rectangle(box((247, 214, 265, 220)), radius=3 * SCALE, fill=(122, 88, 47, 255))
    draw.line((152 * SCALE, 351 * SCALE, 360 * SCALE, 351 * SCALE), fill=(192, 189, 177, 255), width=4 * SCALE)
    return image


CONCEPTS: tuple[tuple[str, Callable[[], Image.Image]], ...] = (
    ("A — Sealed pouch", concept_zip_pouch),
    ("B — Bundled files", concept_bundle_clasp),
    ("C — Archive case", concept_archive_case),
)


def write_icon_assets(master: Image.Image) -> None:
    ASSET_SET.mkdir(parents=True, exist_ok=True)
    for stale in ASSET_SET.glob("ArchiveFlow-*.png"):
        stale.unlink()
    names = ((16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2), (256, 1), (256, 2), (512, 1), (512, 2))
    images = []
    for points, scale in names:
        pixels = points * scale
        filename = f"ArchiveFlow-{points}@{scale}x.png"
        master.resize((pixels, pixels), Image.Resampling.LANCZOS).convert("RGB").save(ASSET_SET / filename, optimize=True)
        images.append({"filename": filename, "idiom": "mac", "scale": f"{scale}x", "size": f"{points}x{points}"})
    catalog = {"images": images, "info": {"author": "xcode", "version": 1}}
    (ASSET_SET / "Contents.json").write_text(json.dumps(catalog, indent=2) + "\n")


def write_size_review(master: Image.Image) -> None:
    sizes = (16, 32, 64, 128, 512, 1024)
    board = Image.new("RGB", (1700, 260), (239, 237, 229))
    draw = ImageDraw.Draw(board)
    x = 28
    for pixels in sizes:
        icon = master.resize((pixels, pixels), Image.Resampling.LANCZOS).convert("RGB")
        y = 32 + (128 - min(128, pixels)) // 2
        if pixels > 128:
            icon = icon.resize((128, 128), Image.Resampling.LANCZOS)
            y = 32
        board.paste(icon, (x, y))
        label = f"{pixels}px" if pixels <= 128 else f"{pixels}px → 128px preview"
        draw.text((x, 176), label, fill=(48, 57, 54))
        x += 275 if pixels >= 512 else 205
    board.save(BRAND / "icon-size-review.png", optimize=True)


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    board = Image.new("RGB", (CANVAS * len(CONCEPTS), CANVAS), (231, 228, 217))
    for index, (label, renderer) in enumerate(CONCEPTS):
        tile = renderer().resize((CANVAS, CANVAS), Image.Resampling.LANCZOS).convert("RGB")
        board.paste(tile, (index * CANVAS, 0))
    board.save(BRAND / "icon-concepts.png", optimize=True)
    master = concept_zip_pouch().resize((1024, 1024), Image.Resampling.LANCZOS)
    master.convert("RGB").save(BRAND / "archiveflow-icon-master.png", optimize=True)
    write_size_review(master)
    write_icon_assets(master)


if __name__ == "__main__":
    main()
