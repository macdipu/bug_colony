"""Shared colour palette (asset task A0.5).

Every model samples one 256x256 texture laid out as a 16x16 grid of flat
swatches, so a whole model is one material and one draw call. Colours are
written to the PNG in *linear* space because flame_3d samples textures as
linear and applies gamma once at the end of its shader.
"""

import json
import os
import struct
import zlib

GRID = 16
SIZE = 256
CELL = SIZE // GRID

# name: sRGB hex. Order fixes the swatch index; append only, never reorder,
# or committed models point at the wrong colours.
SWATCHES = [
    ("ant_shell", "2B1D16"),
    ("ant_shell_light", "4A3427"),
    ("ant_leg", "1E1510"),
    ("ant_eye", "0B0B0D"),
    ("worker_accent", "C8843A"),
    ("soldier_accent", "B8402E"),
    ("queen_accent", "E2B23E"),
    ("brood_white", "F1EAD8"),
    ("grass", "7DB548"),
    ("grass_dark", "5E8F35"),
    ("soil", "9A6B43"),
    ("soil_dark", "6E4A2E"),
    ("tunnel", "4A3424"),
    ("room_floor", "C79A5E"),
    ("rock", "9C9A94"),
    ("rock_dark", "75736E"),
    ("food_crumb", "E6C27A"),
    ("seed", "B98A4E"),
    ("berry", "C2324A"),
    ("leaf", "4F9A3A"),
    ("wood", "8A5A34"),
    ("amber", "F2A516"),
    ("spider", "3A3340"),
    ("spider_mark", "D9C24A"),
    ("mushroom_cap", "D2553E"),
    ("mushroom_stem", "EFE3C8"),
    ("highlight", "FFE27A"),
    ("test_red", "D04040"),
    ("test_blue", "4060D0"),
    ("moss", "6E9A3A"),
    ("crystal", "8FD3E8"),
    ("crystal_light", "D8F3FA"),
    ("root", "7A5236"),
]

_INDEX = {name: i for i, (name, _) in enumerate(SWATCHES)}

# Baked ambient occlusion (kit.PartBuilder.bake_ao) moves a shaded face to
# a darker swatch of the same hue. flame_3d's material ignores vertex
# colours, and a new swatch would re-embed the palette in every GLB, so
# only pairs that already exist are used. Swatches without a partner
# (ant colours, brood white, amber, crystal) never darken, which keeps the
# worker model and the role colours unchanged.
DARKER = {
    "soil": "soil_dark",
    "soil_dark": "tunnel",
    "room_floor": "soil",
    "grass": "grass_dark",
    "rock": "rock_dark",
    "wood": "root",
    "seed": "wood",
    "food_crumb": "seed",
}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def rgb(name):
    hexv = SWATCHES[_INDEX[name]][1]
    return tuple(int(hexv[i : i + 2], 16) / 255 for i in (0, 2, 4))


def uv(name):
    """UV at the centre of a swatch (glTF/Blender: v up from bottom)."""
    i = _INDEX[name]
    col, row = i % GRID, i // GRID
    u = (col + 0.5) / GRID
    v = 1 - (row + 0.5) / GRID
    return (u, v)


def swatch_at(u, v):
    """Name of the swatch under a UV coordinate (inverse of uv())."""
    col = min(GRID - 1, max(0, int(u * GRID)))
    row = min(GRID - 1, max(0, int((1 - v) * GRID)))
    i = row * GRID + col
    return SWATCHES[i][0] if i < len(SWATCHES) else None


def _png(width, height, rows):
    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    raw = b"".join(b"\x00" + bytes(r) for r in rows)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )


def write(out_dir):
    """Writes palette.png (linear) and palette.json; returns the PNG path."""
    rows = []
    for y in range(SIZE):
        row = []
        for x in range(SIZE):
            i = (y // CELL) * GRID + (x // CELL)
            if i < len(SWATCHES):
                r, g, b = rgb(SWATCHES[i][0])
                row += [round(srgb_to_linear(c) * 255) for c in (r, g, b)]
            else:
                row += [255, 0, 255]
        rows.append(row)
    png_path = os.path.join(out_dir, "palette.png")
    with open(png_path, "wb") as f:
        f.write(_png(SIZE, SIZE, rows))
    meta = {
        name: {"srgb": "#" + hexv, "uv": list(uv(name))}
        for name, hexv in SWATCHES
    }
    with open(os.path.join(out_dir, "palette.json"), "w", newline="\n") as f:
        json.dump(meta, f, indent=2, sort_keys=True)
        f.write("\n")
    return png_path
