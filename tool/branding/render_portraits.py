"""Renders portraits for the HUD and the Colony Collection (A5.2, A5.3).

  blender --background --factory-startup --python tool/branding/render_portraits.py \
      [-- --only storage,nursery]

Writes assets/portraits/<id>.png (256 px, transparent) from the generated
models; ids match collection entries and resource names. Run through
scripts/gen_branding.sh after models change.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import render_lib  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MODELS = os.path.join(ROOT, "assets", "models")
OUT = os.path.join(ROOT, "assets", "portraits")
SIZE = 256

# id: (model, fill, elevation, floor). Rooms look down more and stand on
# their floor tile so the props read as a room; not too steep, so the
# tall identifying props show their silhouettes (A6.1).
PORTRAITS = {
    "worker": ("worker_ant", 0.9, 0.6, None),
    "soldier": ("soldier_ant", 0.9, 0.6, None),
    "queen": ("queen_ant", 0.9, 0.6, None),
    "brood": ("larva", 0.9, 0.8, None),
    "spider": ("spider", 0.9, 0.6, None),
    "storage": ("room_storage", 1.1, 0.7, (3, 3)),
    "nursery": ("room_nursery", 1.1, 0.7, (2, 2)),
    "barracks": ("room_barracks", 1.1, 0.7, (2, 2)),
    "queenChamber": ("room_queen_chamber", 1.1, 0.7, (3, 3)),
    "food": ("food_pile", 1.0, 0.8, None),
    "wood": ("wood_pile", 1.0, 0.8, None),
    "leaves": ("leaves_pile", 1.0, 1.0, None),
    "amber": ("amber_pile", 1.0, 0.8, None),
}

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
# EEVEE output differs by a few bits between runs, so re-render only the
# portraits whose models changed.
only = set(argv[argv.index("--only") + 1].split(",")) if "--only" in argv else None
# A6.1: dark shells vanish on the dark HUD panel at 24 px, so insects get a
# rim in a role colour (palette swatches): worker pale (brood_white),
# soldier red (soldier_accent), queen gold (queen_accent), spider its
# yellow mark (spider_mark). Each entry is a list of (radius px, colour)
# layers, inner first. The red soldier rim is close to the panel's grey
# value, so a thin pale edge outside it keeps the silhouette in greyscale;
# worker (bright halo) and soldier (dark band) then differ in greyscale.
# Thin spider legs get a thinner rim so the gaps between them stay open.
# The smaller fill above leaves the rims room inside the frame.
PALE = (0.945, 0.918, 0.847)
RIMS = {
    "worker": [(8, PALE)],
    "soldier": [(7, (0.722, 0.251, 0.180)), (3, PALE)],
    "queen": [(8, (0.886, 0.698, 0.243))],
    "spider": [(5, (0.851, 0.761, 0.290))],
}

os.makedirs(OUT, exist_ok=True)
for pid, (model, fill, elevation, floor) in PORTRAITS.items():
    if only and pid not in only:
        continue
    path = os.path.join(OUT, f"{pid}.png")
    render_lib.render(os.path.join(MODELS, f"{model}.glb"), path, SIZE, fill,
                      elevation=elevation, floor=floor)
    for radius, color in RIMS.get(pid, []):
        render_lib.outline(path, radius, color)
print("[portraits] done")
