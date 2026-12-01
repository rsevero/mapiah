#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2023- Mapiah Ltda

"""Generates the Windows app icon from the Mapiah "M".

Usage: python3 scripts/generate_windows_app_icon.py [SOURCE] [OUTPUT]

Default SOURCE: assets/icons/m-512x512.png (the "M" on a transparent
background).
Default OUTPUT: windows/runner/resources/app_icon.ico

Windows icons are the shape itself on a transparent background, without a
plate, so the "M" is used as it is. The .ico holds the sizes Windows shows:
16, 20, 24, 32, 40 and 48 px in the title bar, taskbar, Explorer and Start
at 100% and 125% display scaling, 64 px, and 256 px for large Explorer
views. Each size is scaled down from SOURCE on its own, so Windows doesn't
have to shrink the 256 px image.

The Inno Setup installer (packaging/windows/mapiah.iss) uses the same file
as its own icon.

Requires Pillow (`pip install Pillow`).
"""

import sys
from pathlib import Path

from PIL import Image

SIZES = (256, 64, 48, 40, 32, 24, 20, 16)


def main() -> None:
    source = Path(sys.argv[1] if len(sys.argv) > 1 else "assets/icons/m-512x512.png")
    output = Path(
        sys.argv[2] if len(sys.argv) > 2 else "windows/runner/resources/app_icon.ico"
    )

    image = Image.open(source).convert("RGBA")
    if image.width != image.height:
        sys.exit(f"ERROR: {source} is {image.width}x{image.height}, not square")
    if image.width < SIZES[0]:
        sys.exit(f"ERROR: {source} is smaller than {SIZES[0]}x{SIZES[0]}")

    frames = [image.resize((size, size), Image.LANCZOS) for size in SIZES]
    frames[0].save(
        output,
        format="ICO",
        sizes=[(size, size) for size in SIZES],
        append_images=frames[1:],
    )
    print(f"Wrote {output} ({', '.join(str(size) for size in SIZES)} px)")


if __name__ == "__main__":
    main()
