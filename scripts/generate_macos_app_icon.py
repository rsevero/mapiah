#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2023- Mapiah Ltda

"""Generates the macOS app icon set from the Mapiah "M".

Usage: python3 scripts/generate_macos_app_icon.py [SOURCE] [OUTPUT_DIR]

Default SOURCE: assets/icons/m-512x512.png (the "M" on a transparent
background).
Default OUTPUT_DIR: macos/Runner/Assets.xcassets/AppIcon.appiconset

Follows Apple's macOS app icon layout: a white rounded square (a
superellipse, close to Apple's continuous corners) of 824x824 centred on a
1024x1024 transparent canvas, without a shadow, with the "M" centred on it.

Writes m-1024x1024.png and scales m-512x512.png, m-256x256.png and
m-128x128.png down from it. m-64x64.png, m-32x32.png and m-16x16.png are
scaled down from a second 1024 image with a larger "M", so it stays legible
in small sizes. Contents.json is not changed.

Requires Pillow (`pip install Pillow`).
"""

import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

CANVAS = 1024
PLATE = 824
MARGIN = (CANVAS - PLATE) // 2
SUPERSAMPLING = 4
SUPERELLIPSE_EXPONENT = 5.0

# Height of the "M" on the 1024 canvas.
GLYPH_HEIGHT = 560  # about 68% of the plate
SMALL_GLYPH_HEIGHT = 720  # about 87% of the plate

SIZES = (512, 256, 128)
SMALL_SIZES = (64, 32, 16)


def plate_mask() -> Image.Image:
    big = PLATE * SUPERSAMPLING
    half = big / 2
    exponent = 2 / SUPERELLIPSE_EXPONENT
    steps = 2000
    points = []
    for i in range(steps):
        t = 2 * math.pi * i / steps
        c, s = math.cos(t), math.sin(t)
        points.append(
            (
                half + half * math.copysign(abs(c) ** exponent, c),
                half + half * math.copysign(abs(s) ** exponent, s),
            )
        )
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).polygon(points, fill=255)
    return mask.resize((PLATE, PLATE), Image.LANCZOS)


def render(glyph: Image.Image, mask: Image.Image, glyph_height: int) -> Image.Image:
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))

    plate = Image.new("RGBA", (PLATE, PLATE), (255, 255, 255, 255))
    plate.putalpha(mask)
    canvas.alpha_composite(plate, (MARGIN, MARGIN))

    scale = glyph_height / glyph.height
    scaled = glyph.resize(
        (round(glyph.width * scale), round(glyph.height * scale)), Image.LANCZOS
    )
    canvas.alpha_composite(
        scaled, ((CANVAS - scaled.width) // 2, (CANVAS - scaled.height) // 2)
    )
    return canvas


def save(image: Image.Image, output_dir: Path, size: int) -> None:
    if image.width != size:
        image = image.resize((size, size), Image.LANCZOS)
    path = output_dir / f"m-{size}x{size}.png"
    image.save(path, optimize=True)
    print(f"Wrote {path}")


def main() -> None:
    source = Path(sys.argv[1] if len(sys.argv) > 1 else "assets/icons/m-512x512.png")
    output_dir = Path(
        sys.argv[2]
        if len(sys.argv) > 2
        else "macos/Runner/Assets.xcassets/AppIcon.appiconset"
    )

    glyph = Image.open(source).convert("RGBA")
    bbox = glyph.getchannel("A").getbbox()
    if bbox is None:
        sys.exit(f"ERROR: {source} is fully transparent")
    glyph = glyph.crop(bbox)

    mask = plate_mask()

    master = render(glyph, mask, GLYPH_HEIGHT)
    save(master, output_dir, CANVAS)
    for size in SIZES:
        save(master, output_dir, size)

    small_master = render(glyph, mask, SMALL_GLYPH_HEIGHT)
    for size in SMALL_SIZES:
        save(small_master, output_dir, size)


if __name__ == "__main__":
    main()
