"""Readability sheet for the portraits (asset task A6.1).

  blender --background --factory-startup --python tool/branding/readability_sheet.py \
      [-- --out build/readability_sheet.png --ids storage,nursery,barracks,queenChamber]

Downscales each portrait to the small HUD sizes and lays the copies out in
rows: colour at 24 px and 64 px, then greyscale at 24 px and 64 px, each
on a mid-tone panel. Small copies are shown 3x enlarged with nearest
neighbour pixels, so the sheet shows what the phone shows. A review aid,
not a game asset: it writes under build/ by default (not committed).
"""

import os
import sys

import bpy

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PORTRAITS = os.path.join(ROOT, "assets", "portraits")
SIZES = (24, 64)
ZOOM = 3
PAD = 8
# Mid-tone panel close to the HUD chips, the hardest case for dark props.
PANEL = (0.36, 0.3, 0.24)


def args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = os.path.join(ROOT, "build", "readability_sheet.png")
    ids = None
    if "--out" in argv:
        out = argv[argv.index("--out") + 1]
    if "--ids" in argv:
        ids = argv[argv.index("--ids") + 1].split(",")
    if ids is None:
        ids = sorted(f[:-4] for f in os.listdir(PORTRAITS) if f.endswith(".png"))
    return os.path.abspath(out), ids


def small(pid, size):
    """Portrait scaled to size px, as rows of (r, g, b, a)."""
    img = bpy.data.images.load(os.path.join(PORTRAITS, f"{pid}.png"))
    img.scale(size, size)
    px = list(img.pixels)
    bpy.data.images.remove(img)
    return [[tuple(px[(y * size + x) * 4:(y * size + x) * 4 + 4]) for x in range(size)]
            for y in range(size)]


def main():
    out, ids = args()
    cell = max(SIZES) * ZOOM + PAD
    width = PAD + len(ids) * cell
    height = PAD + 2 * len(SIZES) * cell
    canvas = [list(PANEL) + [1.0] for _ in range(width * height)]
    for col, pid in enumerate(ids):
        for s_index, size in enumerate(SIZES):
            grid = small(pid, size)
            for grey in (False, True):
                row = (2 if grey else 0) + s_index
                # Blender rows run bottom-up; count sheet rows from the top.
                ox, oy = PAD + col * cell, height - (row + 1) * cell
                for y in range(size * ZOOM):
                    for x in range(size * ZOOM):
                        r, g, b, a = grid[y // ZOOM][x // ZOOM]
                        if grey:
                            r = g = b = 0.2126 * r + 0.7152 * g + 0.0722 * b
                        i = (oy + y) * width + ox + x
                        bg = canvas[i]
                        canvas[i] = [bg[c] * (1 - a) + v * a for c, v in enumerate((r, g, b))] + [1.0]
    sheet = bpy.data.images.new("sheet", width, height)
    sheet.pixels = [v for p in canvas for v in p]
    os.makedirs(os.path.dirname(out), exist_ok=True)
    sheet.filepath_raw = out
    sheet.file_format = "PNG"
    sheet.save()
    print(f"[sheet] {out}: {', '.join(ids)}")


main()
